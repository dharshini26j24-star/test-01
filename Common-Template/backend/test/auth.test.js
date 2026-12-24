import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, it } from 'node:test';

import jwt from 'jsonwebtoken';

import {
  STRONG_PASSWORD,
  authHeader,
  registerUser,
  startTestContext,
} from './helpers.js';

describe('Authentication, password hashing and JWT sessions', () => {
  let context;

  before(async () => {
    context = await startTestContext();
  });

  after(async () => {
    await context.close();
  });

  beforeEach(async () => {
    await context.reset();
  });

  it('registers the first account as admin and stores only a bcrypt hash', async () => {
    const response = await registerUser(context.api, 'First@Example.com');

    assert.equal(response.status, 201);
    const { user, accessToken, refreshToken, recoveryCode } = response.body.data;
    assert.equal(user.email, 'first@example.com');
    assert.equal(user.role, 'admin');
    assert.equal(user.id.length, 24);
    assert.equal(typeof accessToken, 'string');
    assert.equal(typeof refreshToken, 'string');
    assert.match(recoveryCode, /^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$/);

    const stored = await context.db.collection('users').findOne({ email: 'first@example.com' });
    assert.match(stored.passwordHash, /^\$2[aby]\$/);
    assert.equal(stored.passwordHash.includes(STRONG_PASSWORD), false);
    assert.notEqual(stored.passwordHash, STRONG_PASSWORD);
    assert.equal(typeof stored.recoveryHash, 'string');
    assert.notEqual(stored.recoveryHash, recoveryCode);

    const refreshDoc = await context.db.collection('refresh_tokens').findOne({ userId: stored._id });
    assert.ok(refreshDoc);
    assert.notEqual(refreshDoc.tokenHash, refreshToken);
    assert.equal(refreshDoc.tokenHash.length, 64);

    const payload = jwt.verify(accessToken, context.config.jwt.accessSecret, {
      issuer: context.config.jwt.issuer,
      audience: context.config.jwt.audience,
    });
    assert.equal(payload.sub, user.id);
    assert.equal(payload.role, 'admin');
    assert.equal(payload.type, 'access');
    assert.ok(payload.exp > payload.iat);
  });

  it('registers later accounts as learners and rejects invalid input', async () => {
    await registerUser(context.api, 'admin@example.com');
    const second = await registerUser(context.api, 'learner@example.com');
    assert.equal(second.status, 201);
    assert.equal(second.body.data.user.role, 'learner');

    const cases = [
      [{ email: '', password: STRONG_PASSWORD, confirmPassword: STRONG_PASSWORD }, 'EMAIL_REQUIRED'],
      [{ email: 'not-an-email', password: STRONG_PASSWORD, confirmPassword: STRONG_PASSWORD }, 'INVALID_EMAIL'],
      [{ email: 'weak@example.com', password: 'weakpass', confirmPassword: 'weakpass' }, 'WEAK_PASSWORD'],
      [{ email: 'mismatch@example.com', password: STRONG_PASSWORD, confirmPassword: 'Other!Passw0rd' }, 'PASSWORDS_DO_NOT_MATCH'],
      [{ email: 'LEARNER@example.com', password: STRONG_PASSWORD, confirmPassword: STRONG_PASSWORD }, 'EMAIL_IN_USE'],
    ];
    for (const [body, code] of cases) {
      const response = await context.api.post('/api/v1/auth/register').send(body);
      assert.ok(response.status >= 400, `expected failure for ${code}`);
      assert.equal(response.body.error.code, code);
    }

    const weak = await context.api.post('/api/v1/auth/register').send({
      email: 'details@example.com',
      password: 'abc',
      confirmPassword: 'abc',
    });
    assert.deepEqual(weak.body.error.details, {
      issues: ['minLength', 'uppercase', 'number', 'symbol'],
    });

    const unknownField = await context.api.post('/api/v1/auth/register').send({
      email: 'extra@example.com',
      password: STRONG_PASSWORD,
      confirmPassword: STRONG_PASSWORD,
      role: 'admin',
    });
    assert.equal(unknownField.status, 400);
    assert.equal(unknownField.body.error.code, 'VALIDATION_ERROR');
  });

  it('logs in, rejects bad credentials and exposes the profile', async () => {
    await registerUser(context.api, 'user@example.com');

    const missing = await context.api.post('/api/v1/auth/login').send({ email: 'user@example.com', password: '' });
    assert.equal(missing.status, 400);
    assert.equal(missing.body.error.code, 'MISSING_CREDENTIALS');

    const wrong = await context.api.post('/api/v1/auth/login').send({ email: 'user@example.com', password: 'Wrong!Passw0rd' });
    assert.equal(wrong.status, 401);
    assert.equal(wrong.body.error.code, 'INVALID_CREDENTIALS');

    const unknown = await context.api.post('/api/v1/auth/login').send({ email: 'nobody@example.com', password: STRONG_PASSWORD });
    assert.equal(unknown.status, 401);
    assert.equal(unknown.body.error.code, 'INVALID_CREDENTIALS');

    const login = await context.api.post('/api/v1/auth/login').send({ email: 'USER@example.com', password: STRONG_PASSWORD });
    assert.equal(login.status, 200);
    assert.equal(login.body.data.user.email, 'user@example.com');
    assert.equal(login.body.data.recoveryCode, undefined);

    const me = await context.api.get('/api/v1/auth/me').set(authHeader(login.body.data.accessToken));
    assert.equal(me.status, 200);
    assert.equal(me.body.data.user.email, 'user@example.com');
    assert.equal(me.body.data.user.role, 'admin');

    const noToken = await context.api.get('/api/v1/auth/me');
    assert.equal(noToken.status, 401);
    assert.equal(noToken.body.error.code, 'UNAUTHORIZED');

    const badToken = await context.api.get('/api/v1/auth/me').set(authHeader('not.a.jwt'));
    assert.equal(badToken.status, 401);
    assert.equal(badToken.body.error.code, 'INVALID_TOKEN');
  });

  it('rejects expired access tokens with a distinct code', async () => {
    const registered = await registerUser(context.api, 'expired@example.com');
    const user = registered.body.data.user;
    const expired = jwt.sign(
      { type: 'access', role: 'admin', email: user.email, tv: 0 },
      context.config.jwt.accessSecret,
      {
        algorithm: 'HS256',
        expiresIn: -10,
        issuer: context.config.jwt.issuer,
        audience: context.config.jwt.audience,
        subject: user.id,
      },
    );
    const response = await context.api.get('/api/v1/auth/me').set(authHeader(expired));
    assert.equal(response.status, 401);
    assert.equal(response.body.error.code, 'TOKEN_EXPIRED');
  });

  it('rotates refresh tokens and detects replayed tokens', async () => {
    const registered = await registerUser(context.api, 'refresh@example.com');
    const firstRefresh = registered.body.data.refreshToken;

    const refreshed = await context.api.post('/api/v1/auth/refresh').send({ refreshToken: firstRefresh });
    assert.equal(refreshed.status, 200);
    assert.notEqual(refreshed.body.data.refreshToken, firstRefresh);
    assert.notEqual(refreshed.body.data.accessToken, registered.body.data.accessToken);

    const me = await context.api.get('/api/v1/auth/me').set(authHeader(refreshed.body.data.accessToken));
    assert.equal(me.status, 200);

    // Replaying the rotated token is treated as theft and revokes all sessions.
    const replay = await context.api.post('/api/v1/auth/refresh').send({ refreshToken: firstRefresh });
    assert.equal(replay.status, 401);
    assert.equal(replay.body.error.code, 'INVALID_REFRESH_TOKEN');

    const afterReplay = await context.api.post('/api/v1/auth/refresh').send({
      refreshToken: refreshed.body.data.refreshToken,
    });
    assert.equal(afterReplay.status, 401);

    const invalid = await context.api.post('/api/v1/auth/refresh').send({ refreshToken: 'x'.repeat(64) });
    assert.equal(invalid.status, 401);
  });

  it('logout revokes the refresh token', async () => {
    const registered = await registerUser(context.api, 'logout@example.com');
    const { refreshToken } = registered.body.data;

    const logout = await context.api.post('/api/v1/auth/logout').send({ refreshToken });
    assert.equal(logout.status, 204);

    const refresh = await context.api.post('/api/v1/auth/refresh').send({ refreshToken });
    assert.equal(refresh.status, 401);
  });

  it('changing password verifies the current password and revokes old sessions', async () => {
    const registered = await registerUser(context.api, 'change@example.com');
    const { accessToken, refreshToken } = registered.body.data;

    const wrongCurrent = await context.api
      .post('/api/v1/auth/change-password')
      .set(authHeader(accessToken))
      .send({
        currentPassword: 'Wrong!Passw0rd',
        newPassword: 'NewStr0ng!Pass1',
        confirmNewPassword: 'NewStr0ng!Pass1',
      });
    assert.equal(wrongCurrent.status, 400);
    assert.equal(wrongCurrent.body.error.code, 'CURRENT_PASSWORD_INCORRECT');

    const weak = await context.api
      .post('/api/v1/auth/change-password')
      .set(authHeader(accessToken))
      .send({
        currentPassword: STRONG_PASSWORD,
        newPassword: 'weak',
        confirmNewPassword: 'weak',
      });
    assert.equal(weak.status, 400);
    assert.equal(weak.body.error.code, 'NEW_PASSWORD_WEAK');

    const same = await context.api
      .post('/api/v1/auth/change-password')
      .set(authHeader(accessToken))
      .send({
        currentPassword: STRONG_PASSWORD,
        newPassword: STRONG_PASSWORD,
        confirmNewPassword: STRONG_PASSWORD,
      });
    assert.equal(same.status, 400);
    assert.equal(same.body.error.code, 'NEW_PASSWORD_SAME');

    const mismatch = await context.api
      .post('/api/v1/auth/change-password')
      .set(authHeader(accessToken))
      .send({
        currentPassword: STRONG_PASSWORD,
        newPassword: 'NewStr0ng!Pass1',
        confirmNewPassword: 'NewStr0ng!Pass2',
      });
    assert.equal(mismatch.status, 400);
    assert.equal(mismatch.body.error.code, 'PASSWORDS_DO_NOT_MATCH');

    const changed = await context.api
      .post('/api/v1/auth/change-password')
      .set(authHeader(accessToken))
      .send({
        currentPassword: STRONG_PASSWORD,
        newPassword: 'NewStr0ng!Pass1',
        confirmNewPassword: 'NewStr0ng!Pass1',
      });
    assert.equal(changed.status, 200);
    assert.equal(typeof changed.body.data.accessToken, 'string');

    // The old access token is invalidated by the token version bump.
    const staleAccess = await context.api.get('/api/v1/auth/me').set(authHeader(accessToken));
    assert.equal(staleAccess.status, 401);
    assert.equal(staleAccess.body.error.code, 'TOKEN_REVOKED');

    // The old refresh token can no longer mint sessions.
    const staleRefresh = await context.api.post('/api/v1/auth/refresh').send({ refreshToken });
    assert.equal(staleRefresh.status, 401);

    // The newly issued session works.
    const freshMe = await context.api.get('/api/v1/auth/me').set(authHeader(changed.body.data.accessToken));
    assert.equal(freshMe.status, 200);

    const oldLogin = await context.api.post('/api/v1/auth/login').send({ email: 'change@example.com', password: STRONG_PASSWORD });
    assert.equal(oldLogin.status, 401);
    const newLogin = await context.api.post('/api/v1/auth/login').send({ email: 'change@example.com', password: 'NewStr0ng!Pass1' });
    assert.equal(newLogin.status, 200);
  });

  it('password reset requires the recovery code and rotates it', async () => {
    const registered = await registerUser(context.api, 'reset@example.com');
    const firstCode = registered.body.data.recoveryCode;

    const wrong = await context.api.post('/api/v1/auth/reset-password').send({
      email: 'reset@example.com',
      recoveryCode: 'AAAA-AAAA-AAAA',
      newPassword: 'Reset!Passw0rd1',
      confirmNewPassword: 'Reset!Passw0rd1',
    });
    assert.equal(wrong.status, 400);
    assert.equal(wrong.body.error.code, 'INVALID_RECOVERY');

    const invalidEmail = await context.api.post('/api/v1/auth/reset-password').send({
      email: 'missing@example.com',
      recoveryCode: firstCode,
      newPassword: 'Reset!Passw0rd1',
      confirmNewPassword: 'Reset!Passw0rd1',
    });
    assert.equal(invalidEmail.status, 400);
    assert.equal(invalidEmail.body.error.code, 'INVALID_RECOVERY');

    const weak = await context.api.post('/api/v1/auth/reset-password').send({
      email: 'reset@example.com',
      recoveryCode: firstCode,
      newPassword: 'weak',
      confirmNewPassword: 'weak',
    });
    assert.equal(weak.status, 400);
    assert.equal(weak.body.error.code, 'NEW_PASSWORD_WEAK');

    // Codes are normalized (case and separators ignored).
    const normalizedCode = firstCode.toLowerCase().replaceAll('-', ' ');
    const reset = await context.api.post('/api/v1/auth/reset-password').send({
      email: 'reset@example.com',
      recoveryCode: normalizedCode,
      newPassword: 'Reset!Passw0rd1',
      confirmNewPassword: 'Reset!Passw0rd1',
    });
    assert.equal(reset.status, 200);
    const secondCode = reset.body.data.recoveryCode;
    assert.notEqual(secondCode, firstCode);
    assert.match(secondCode, /^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$/);

    const reuse = await context.api.post('/api/v1/auth/reset-password').send({
      email: 'reset@example.com',
      recoveryCode: firstCode,
      newPassword: 'Another!Passw0rd2',
      confirmNewPassword: 'Another!Passw0rd2',
    });
    assert.equal(reuse.status, 400);
    assert.equal(reuse.body.error.code, 'INVALID_RECOVERY');

    const oldLogin = await context.api.post('/api/v1/auth/login').send({ email: 'reset@example.com', password: STRONG_PASSWORD });
    assert.equal(oldLogin.status, 401);
    const newLogin = await context.api.post('/api/v1/auth/login').send({ email: 'reset@example.com', password: 'Reset!Passw0rd1' });
    assert.equal(newLogin.status, 200);
  });

  it('does not allow NoSQL operator injection through login fields', async () => {
    await registerUser(context.api, 'inject@example.com');
    const response = await context.api.post('/api/v1/auth/login').send({
      email: { $ne: null },
      password: { $ne: null },
    });
    assert.equal(response.status, 400);
    assert.equal(response.body.error.code, 'VALIDATION_ERROR');
  });
});
