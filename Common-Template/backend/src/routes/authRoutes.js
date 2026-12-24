import { Router } from 'express';

import { COLLECTIONS, ROLES } from '../constants.js';
import { createAuthenticate } from '../middleware/auth.js';
import { ApiError, asyncHandler } from '../middleware/errors.js';
import { createRateLimiters } from '../middleware/security.js';
import { validate } from '../middleware/validate.js';
import {
  generateRecoveryCode,
  hashPassword,
  hashRecoveryCode,
  passwordIssues,
  verifyPassword,
  verifyRecoveryCode,
} from '../utils/password.js';
import { publicUser } from '../utils/serializers.js';
import {
  createRefreshToken,
  hashRefreshToken,
  signAccessToken,
} from '../utils/tokens.js';
import {
  changePasswordBody,
  loginBody,
  logoutBody,
  refreshBody,
  registerBody,
  resetPasswordBody,
} from '../validators/schemas.js';

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

let dummyHashPromise = null;
function getDummyHash(rounds) {
  dummyHashPromise ??= hashPassword('licensia-timing-equalizer-password', rounds);
  return dummyHashPromise;
}

/**
 * Creates a refresh-token record and an access token for [user].
 * Only the SHA-256 hash of the refresh token is persisted.
 */
async function issueSession(db, config, user) {
  const refresh = createRefreshToken(config);
  const now = new Date();
  await db.collection(COLLECTIONS.refreshTokens).insertOne({
    userId: user._id,
    tokenHash: refresh.tokenHash,
    createdAt: now,
    expiresAt: refresh.expiresAt,
    revokedAt: null,
    replacedBy: null,
  });
  return {
    accessToken: signAccessToken(user, config),
    refreshToken: refresh.token,
    expiresIn: config.jwt.accessExpiresInSeconds,
  };
}

/**
 * @param {{ db: import('mongodb').Db, config: ReturnType<typeof import('../config.js').loadConfig> }} deps
 */
export function createAuthRouter({ db, config }) {
  const router = Router();
  const authenticate = createAuthenticate({ db, config });
  const { authLimiter } = createRateLimiters(config);
  const users = () => db.collection(COLLECTIONS.users);
  const refreshTokens = () => db.collection(COLLECTIONS.refreshTokens);

  router.post(
    '/register',
    authLimiter,
    validate({ body: registerBody }),
    asyncHandler(async (req, res) => {
      const { email: rawEmail, password, confirmPassword } = req.validated.body;
      if (rawEmail.trim() === '') {
        throw new ApiError(400, 'EMAIL_REQUIRED', 'Email is required.');
      }
      const email = rawEmail.trim().toLowerCase();
      if (!EMAIL_REGEX.test(email) || email.length > 254) {
        throw new ApiError(400, 'INVALID_EMAIL', 'Email address is invalid.');
      }
      const issues = passwordIssues(password);
      if (issues.length > 0) {
        throw new ApiError(
          400,
          'WEAK_PASSWORD',
          'Password does not meet the requirements.',
          { issues },
        );
      }
      if (confirmPassword !== undefined && password !== confirmPassword) {
        throw new ApiError(
          400,
          'PASSWORDS_DO_NOT_MATCH',
          'Passwords do not match.',
        );
      }

      const collection = users();
      const existing = await collection.findOne(
        { email },
        { projection: { _id: 1 } },
      );
      if (existing) {
        throw new ApiError(
          409,
          'EMAIL_IN_USE',
          'An account with this email already exists.',
        );
      }

      // The very first account bootstraps the installation as administrator;
      // every later registration is a learner until an admin promotes it.
      const anyUser = await collection.findOne({}, { projection: { _id: 1 } });
      const role = anyUser ? ROLES.learner : ROLES.admin;
      const recoveryCode = generateRecoveryCode();
      const now = new Date();
      const document = {
        email,
        passwordHash: await hashPassword(password, config.bcryptRounds),
        recoveryHash: await hashRecoveryCode(recoveryCode, config.bcryptRounds),
        role,
        tokenVersion: 0,
        createdAt: now,
        updatedAt: now,
      };

      let inserted;
      try {
        const result = await collection.insertOne(document);
        inserted = { ...document, _id: result.insertedId };
      } catch (error) {
        if (error?.code === 11000) {
          throw new ApiError(
            409,
            'EMAIL_IN_USE',
            'An account with this email already exists.',
          );
        }
        throw error;
      }

      const session = await issueSession(db, config, inserted);
      res.status(201).json({
        data: {
          user: publicUser(inserted),
          recoveryCode,
          ...session,
        },
      });
    }),
  );

  router.post(
    '/login',
    authLimiter,
    validate({ body: loginBody }),
    asyncHandler(async (req, res) => {
      const { email: rawEmail, password } = req.validated.body;
      const email = rawEmail.trim().toLowerCase();
      if (email === '' || password === '') {
        throw new ApiError(
          400,
          'MISSING_CREDENTIALS',
          'Enter your email and password.',
        );
      }

      const user = await users().findOne({ email });
      if (!user) {
        // Equalize timing so attackers cannot tell whether the email exists.
        await verifyPassword(password, await getDummyHash(config.bcryptRounds));
        throw new ApiError(
          401,
          'INVALID_CREDENTIALS',
          'Invalid email or password.',
        );
      }
      const valid = await verifyPassword(password, user.passwordHash);
      if (!valid) {
        throw new ApiError(
          401,
          'INVALID_CREDENTIALS',
          'Invalid email or password.',
        );
      }

      const session = await issueSession(db, config, user);
      res.json({ data: { user: publicUser(user), ...session } });
    }),
  );

  router.post(
    '/refresh',
    authLimiter,
    validate({ body: refreshBody }),
    asyncHandler(async (req, res) => {
      const tokenHash = hashRefreshToken(req.validated.body.refreshToken);
      const collection = refreshTokens();
      const record = await collection.findOne({ tokenHash });
      const now = new Date();
      if (!record) {
        throw new ApiError(
          401,
          'INVALID_REFRESH_TOKEN',
          'Refresh token is invalid or expired.',
        );
      }

      if (record.revokedAt) {
        // A rotated token was replayed: assume theft and end every session
        // belonging to this account.
        await collection.updateMany(
          { userId: record.userId, revokedAt: null },
          { $set: { revokedAt: now } },
        );
        throw new ApiError(
          401,
          'INVALID_REFRESH_TOKEN',
          'Refresh token is invalid or expired.',
        );
      }
      if (!(record.expiresAt instanceof Date) || record.expiresAt <= now) {
        throw new ApiError(
          401,
          'INVALID_REFRESH_TOKEN',
          'Refresh token is invalid or expired.',
        );
      }

      const user = await users().findOne({ _id: record.userId });
      if (!user) {
        throw new ApiError(
          401,
          'INVALID_REFRESH_TOKEN',
          'Refresh token is invalid or expired.',
        );
      }

      const next = createRefreshToken(config);
      const rotation = await collection.updateOne(
        { _id: record._id, revokedAt: null },
        { $set: { revokedAt: now, replacedBy: next.tokenHash } },
      );
      if (rotation.modifiedCount !== 1) {
        throw new ApiError(
          401,
          'INVALID_REFRESH_TOKEN',
          'Refresh token is invalid or expired.',
        );
      }
      await collection.insertOne({
        userId: user._id,
        tokenHash: next.tokenHash,
        createdAt: now,
        expiresAt: next.expiresAt,
        revokedAt: null,
        replacedBy: null,
      });

      res.json({
        data: {
          user: publicUser(user),
          accessToken: signAccessToken(user, config),
          refreshToken: next.token,
          expiresIn: config.jwt.accessExpiresInSeconds,
        },
      });
    }),
  );

  router.post(
    '/logout',
    validate({ body: logoutBody }),
    asyncHandler(async (req, res) => {
      const token = req.validated.body?.refreshToken;
      if (token) {
        await refreshTokens().updateOne(
          { tokenHash: hashRefreshToken(token), revokedAt: null },
          { $set: { revokedAt: new Date() } },
        );
      }
      res.status(204).end();
    }),
  );

  router.get(
    '/me',
    authenticate,
    asyncHandler(async (req, res) => {
      res.json({ data: { user: publicUser(req.user) } });
    }),
  );

  router.post(
    '/change-password',
    authLimiter,
    authenticate,
    validate({ body: changePasswordBody }),
    asyncHandler(async (req, res) => {
      const { currentPassword, newPassword, confirmNewPassword } =
        req.validated.body;
      const user = req.user;
      const valid = await verifyPassword(currentPassword, user.passwordHash);
      if (!valid) {
        throw new ApiError(
          400,
          'CURRENT_PASSWORD_INCORRECT',
          'Current password is incorrect.',
        );
      }
      const issues = passwordIssues(newPassword);
      if (issues.length > 0) {
        throw new ApiError(
          400,
          'NEW_PASSWORD_WEAK',
          'New password does not meet the requirements.',
          { issues },
        );
      }
      if (newPassword !== confirmNewPassword) {
        throw new ApiError(
          400,
          'PASSWORDS_DO_NOT_MATCH',
          'Passwords do not match.',
        );
      }
      if (newPassword === currentPassword) {
        throw new ApiError(
          400,
          'NEW_PASSWORD_SAME',
          'New password must be different from the current password.',
        );
      }

      const now = new Date();
      const nextVersion = (user.tokenVersion ?? 0) + 1;
      const passwordHash = await hashPassword(newPassword, config.bcryptRounds);
      await users().updateOne(
        { _id: user._id },
        { $set: { passwordHash, tokenVersion: nextVersion, updatedAt: now } },
      );
      // Every existing session is invalidated after a password change.
      await refreshTokens().updateMany(
        { userId: user._id, revokedAt: null },
        { $set: { revokedAt: now } },
      );

      const updated = { ...user, passwordHash, tokenVersion: nextVersion };
      const session = await issueSession(db, config, updated);
      res.json({ data: { user: publicUser(updated), ...session } });
    }),
  );

  router.post(
    '/reset-password',
    authLimiter,
    validate({ body: resetPasswordBody }),
    asyncHandler(async (req, res) => {
      const { email: rawEmail, recoveryCode, newPassword, confirmNewPassword } =
        req.validated.body;
      const email = rawEmail.trim().toLowerCase();
      const user = await users().findOne({ email });
      const valid =
        user && (await verifyRecoveryCode(recoveryCode, user.recoveryHash));
      if (!valid) {
        throw new ApiError(
          400,
          'INVALID_RECOVERY',
          'Recovery code is invalid.',
        );
      }

      const issues = passwordIssues(newPassword);
      if (issues.length > 0) {
        throw new ApiError(
          400,
          'NEW_PASSWORD_WEAK',
          'New password does not meet the requirements.',
          { issues },
        );
      }
      if (newPassword !== confirmNewPassword) {
        throw new ApiError(
          400,
          'PASSWORDS_DO_NOT_MATCH',
          'Passwords do not match.',
        );
      }

      const nextRecoveryCode = generateRecoveryCode();
      const now = new Date();
      await users().updateOne(
        { _id: user._id },
        {
          $set: {
            passwordHash: await hashPassword(newPassword, config.bcryptRounds),
            recoveryHash: await hashRecoveryCode(
              nextRecoveryCode,
              config.bcryptRounds,
            ),
            tokenVersion: (user.tokenVersion ?? 0) + 1,
            updatedAt: now,
          },
        },
      );
      await refreshTokens().updateMany(
        { userId: user._id, revokedAt: null },
        { $set: { revokedAt: now } },
      );

      res.json({ data: { recoveryCode: nextRecoveryCode } });
    }),
  );

  return router;
}
