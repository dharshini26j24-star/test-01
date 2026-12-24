import jwt from 'jsonwebtoken';

import { COLLECTIONS, ROLES } from '../constants.js';
import { verifyAccessToken } from '../utils/tokens.js';
import { ApiError } from './errors.js';
import { toObjectId } from './errors.js';

/**
 * Verifies the Bearer access token and loads the current user from MongoDB.
 * The database lookup means deleted accounts, changed roles and revoked token
 * versions are rejected immediately instead of at token expiry.
 */
export function createAuthenticate({ db, config }) {
  return async function authenticate(req, res, next) {
    try {
      const header = req.headers.authorization || '';
      const [scheme, token] = header.split(' ');
      if (scheme !== 'Bearer' || !token) {
        throw new ApiError(401, 'UNAUTHORIZED', 'Authentication is required.');
      }

      let payload;
      try {
        payload = verifyAccessToken(token, config);
      } catch (error) {
        if (error instanceof jwt.TokenExpiredError) {
          throw new ApiError(401, 'TOKEN_EXPIRED', 'Access token has expired.');
        }
        throw new ApiError(401, 'INVALID_TOKEN', 'Invalid access token.');
      }

      const userId = toObjectId(payload.sub);
      if (!userId) {
        throw new ApiError(401, 'INVALID_TOKEN', 'Invalid access token.');
      }

      const user = await db.collection(COLLECTIONS.users).findOne({ _id: userId });
      if (!user) {
        throw new ApiError(401, 'INVALID_TOKEN', 'Account no longer exists.');
      }
      if ((user.tokenVersion ?? 0) !== (payload.tv ?? 0)) {
        throw new ApiError(
          401,
          'TOKEN_REVOKED',
          'Session is no longer valid. Please sign in again.',
        );
      }

      req.user = user;
      return next();
    } catch (error) {
      return next(error);
    }
  };
}

/**
 * Restricts a route to the given roles. Must run after `authenticate`.
 * @param {...string} roles
 */
export function requireRole(...roles) {
  return function authorize(req, res, next) {
    if (!req.user) {
      return next(new ApiError(401, 'UNAUTHORIZED', 'Authentication is required.'));
    }
    if (!roles.includes(req.user.role)) {
      return next(
        new ApiError(
          403,
          'FORBIDDEN',
          'You do not have permission to perform this action.',
        ),
      );
    }
    return next();
  };
}

export const requireAdmin = requireRole(ROLES.admin);
