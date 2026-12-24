import { createHash, randomBytes, randomUUID } from 'node:crypto';

import jwt from 'jsonwebtoken';

import { parseDurationSeconds } from '../config.js';

/**
 * Signs a short-lived access token. The role and token version are checked
 * against the database on every request, so role changes and password changes
 * take effect immediately.
 */
export function signAccessToken(user, config) {
  return jwt.sign(
    {
      type: 'access',
      role: user.role,
      email: user.email,
      tv: user.tokenVersion ?? 0,
    },
    config.jwt.accessSecret,
    {
      algorithm: 'HS256',
      expiresIn: config.jwt.accessExpiresIn,
      issuer: config.jwt.issuer,
      audience: config.jwt.audience,
      subject: user._id.toString(),
      jwtid: randomUUID(),
    },
  );
}

/** Verifies signature, algorithm, issuer, audience and expiry. */
export function verifyAccessToken(token, config) {
  const payload = jwt.verify(token, config.jwt.accessSecret, {
    algorithms: ['HS256'],
    issuer: config.jwt.issuer,
    audience: config.jwt.audience,
  });
  if (typeof payload === 'string' || payload.type !== 'access') {
    throw new jwt.JsonWebTokenError('Unexpected token type.');
  }
  return payload;
}

export function hashRefreshToken(token) {
  return createHash('sha256').update(String(token), 'utf8').digest('hex');
}

/**
 * Creates a random opaque refresh token. Only its SHA-256 hash is stored so a
 * database leak cannot be used to impersonate sessions.
 */
export function createRefreshToken(config) {
  const token = randomBytes(48).toString('base64url');
  const lifetimeSeconds = parseDurationSeconds(
    config.jwt.refreshExpiresIn,
    config.jwt.refreshExpiresInSeconds ?? 604_800,
  );
  return {
    token,
    tokenHash: hashRefreshToken(token),
    expiresAt: new Date(Date.now() + lifetimeSeconds * 1000),
  };
}
