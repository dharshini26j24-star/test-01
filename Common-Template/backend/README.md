# LICENSIA backend

REST API for the LICENSIA Flutter app: Node.js, Express 5, the official
MongoDB driver, JWT access/refresh sessions, bcrypt password hashing and
role-based access control.

All API routes are prefixed with `/api/v1`. Successful responses use
`{ "data": ... }`; failures use `{ "error": { "code", "message", "details?" } }`.

## Requirements

- Node.js 20 or newer (developed on Node 26)
- MongoDB 7+ (Atlas or a local `mongod`)
- npm

For the test suite a running MongoDB is **not** required: tests start a
temporary instance with `mongodb-memory-server` (the first run downloads a
MongoDB binary).

## Setup

```powershell
cd Common-Template\backend
npm install
Copy-Item .env.example .env
```

Generate two different random secrets and put them in `.env`:

```powershell
node -e "console.log(require('node:crypto').randomBytes(48).toString('hex'))"
```

```dotenv
NODE_ENV=development
PORT=4000
MONGODB_URI=mongodb://127.0.0.1:27017/licensia
CORS_ORIGINS=http://localhost:8080,http://127.0.0.1:8080
JWT_ACCESS_SECRET=<64+ random characters>
JWT_REFRESH_SECRET=<different 64+ random characters>
JWT_ACCESS_EXPIRES_IN=15m
JWT_REFRESH_EXPIRES_IN=7d
JWT_ISSUER=licensia-api
JWT_AUDIENCE=licensia-app
BCRYPT_ROUNDS=12
AUTH_RATE_LIMIT_WINDOW_MINUTES=15
AUTH_RATE_LIMIT_MAX=30
TRUST_PROXY=false
```

`NODE_ENV=production` refuses to start without `MONGODB_URI` and strong,
non-placeholder JWT secrets. In development, missing secrets are derived
deterministically so the API can be tried locally; never use that mode in
production. Add every web origin that hosts the Flutter app to
`CORS_ORIGINS` (the Flutter web dev server is expected on port `8080`).

### Create an administrator

The first account registered through `POST /auth/register` automatically
becomes an administrator; every later registration is a learner until an
administrator promotes it. To create an administrator directly:

```powershell
$env:ADMIN_EMAIL = 'admin@example.com'
npm run seed
```

If `ADMIN_PASSWORD` is not set a strong password is generated and printed once
together with the one-time recovery code. The seed script never overwrites an
existing account.

### Run

```powershell
npm run dev     # node --watch src/server.js
npm start       # production-style start
npm test        # integration tests (in-memory MongoDB, no live backend needed)
```

Health check: `GET http://localhost:4000/api/v1/health`.

## Security model

- **Passwords** are pre-hashed with SHA-256 and then bcrypt (`BCRYPT_ROUNDS`,
  default 12, clamped to 4–15). The SHA-256 step avoids bcrypt's 72-byte
  truncation and lets long passphrases count fully. Password policy requires at
  least 8 characters with upper-case, lower-case, number and symbol characters,
  and the password is never stored or logged in plaintext.
- **Access tokens** are short-lived HS256 JWTs (`JWT_ACCESS_EXPIRES_IN`,
  default 15 minutes) with `iss`, `aud`, `sub`, `jti` and a `tokenVersion`
  (`tv`) claim. The auth middleware reloads the user from MongoDB on every
  request, so a deleted account or a role change takes effect immediately and a
  stale token version is rejected. The role is taken from the database, never
  trusted from the token body.
- **Refresh tokens** are opaque 48-byte random strings. Only their SHA-256 hash
  is stored in `refresh_tokens`, together with the user id and expiry. Every
  refresh rotates the token; replaying a rotated token is treated as theft and
  revokes all active refresh tokens for that user.
- **Password change/reset** increments `tokenVersion` and revokes all refresh
  tokens, so every existing session ends. Recovery codes are `XXXX-XXXX-XXXX`,
  stored only as a bcrypt hash, compared without revealing whether the email
  exists, and rotated on every successful reset (the new code is returned once).
- **Authorization** is enforced server-side: `requireAdmin` protects user
  management, content publishing and feedback triage. Learners can only read
  their own feedback and their own library/progress documents, which are always
  scoped by the authenticated user id.
- **The last administrator** cannot be demoted or deleted, and nobody can
  delete their own account.
- **Input validation** uses strict Zod schemas (unknown fields such as `role`
  in a registration body or `userId` in a library body are rejected), which also
  prevents NoSQL operator injection. Payloads are capped at 1 MB. Helmet adds
  standard security headers. Authentication endpoints and the rest of the API
  are rate limited (skipped when `NODE_ENV=test`).
- If a token is stored client-side in browser preferences (as the Flutter app
  does for offline-first use), protect the web origin with HTTPS and a strict
  Content Security Policy in production.
- Rate limiting relies on the client IP; set `TRUST_PROXY=true` only when the
  API runs behind a single trusted reverse proxy.

## Endpoints

| Method | Path | Access | Purpose |
|---|---|---|---|
| `GET` | `/health` | Public | Database connectivity check |
| `POST` | `/auth/register` | Public | Create the first admin or a learner account; returns user, tokens and recovery code |
| `POST` | `/auth/login` | Public | Email/password sign-in; returns user and tokens |
| `POST` | `/auth/refresh` | Public | Rotate refresh token and issue a new access token |
| `POST` | `/auth/logout` | Public | Revoke a refresh token |
| `GET` | `/auth/me` | Signed in | Current account |
| `POST` | `/auth/change-password` | Signed in | Change password; revokes old sessions and returns new tokens |
| `POST` | `/auth/reset-password` | Public | Reset with a recovery code; returns the new recovery code |
| `GET` | `/users` | Admin | List accounts without secrets |
| `PATCH` | `/users/:id/role` | Admin | Promote/demote (`learner` or `admin`) |
| `DELETE` | `/users/:id` | Admin | Delete account and cascade tokens/library/progress |
| `GET` | `/content` | Public | Published curriculum snapshot (`customized: false` means use bundled content) |
| `PUT` | `/content` | Admin | Publish/replace the full curriculum snapshot |
| `DELETE` | `/content` | Admin | Reset to bundled content |
| `POST` | `/feedback` | Signed in | Submit feedback (`category`: `general`, `content`, `bug`, `feature`) |
| `GET` | `/feedback` | Signed in | Admins see all entries; learners see only their own. Optional `status` and `category` filters |
| `PATCH` | `/feedback/:id` | Admin | Update `status` (`newFeedback`, `reviewing`, `resolved`) and/or `adminNote` |
| `DELETE` | `/feedback/:id` | Admin | Delete feedback |
| `GET` | `/library` | Signed in | Bookmarks, offline lessons, reading progress, recently opened lessons |
| `PUT` | `/library` | Signed in | Replace the signed-in user's library document |
| `GET` | `/progress` | Signed in | Completed topics/lessons, completion dates and active days |
| `PUT` | `/progress` | Signed in | Replace the signed-in user's progress document |

### Collections

`users`, `refresh_tokens`, `content`, `feedback`, `libraries`, `progress`.
Unique indexes exist on `users.email` and `refresh_tokens.tokenHash`;
`libraries` and `progress` are unique per `userId`; `refresh_tokens` has a TTL
index so expired sessions are cleaned up automatically.

### Content validation

`PUT /content` requires all six module ids (`copyrightBasics`, `fairUse`,
`creativeCommons`, `attribution`, `publicDomain`, `sharingYourWork`) with
unique lesson ids, valid section/example shapes and quizzes whose
`moduleId` refers to an existing module, with unique question ids and a valid
`correctIndex`.

## Tests

```powershell
npm test
```

The suite starts one in-memory MongoDB instance, creates the Express app
through `createApp`, and uses `supertest` to cover registration/login, JWT
expiry and replay detection, refresh rotation, password change/reset,
RBAC and last-admin safeguards, content publishing/validation, feedback
ownership, per-user library/progress isolation and malformed/oversized
payloads. It never needs a live backend or external database.
