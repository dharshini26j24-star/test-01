import cors from 'cors';
import { rateLimit } from 'express-rate-limit';

import { ApiError } from './errors.js';

/**
 * Allow-list based CORS. Requests without an Origin header (mobile apps,
 * server-to-server, curl) are allowed because CORS only guards browsers.
 */
export function createCorsMiddleware(config) {
  return cors({
    origin(origin, callback) {
      if (!origin) return callback(null, true);
      if (config.corsOrigins.includes('*') || config.corsOrigins.includes(origin)) {
        return callback(null, true);
      }
      return callback(
        new ApiError(403, 'CORS_ORIGIN_DENIED', 'Origin is not allowed.'),
      );
    },
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    maxAge: 600,
  });
}

function limiter(config, { windowMs, limit, message }) {
  return rateLimit({
    windowMs,
    limit,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    skip: () => config.isTest,
    handler(req, res) {
      res.status(429).json({
        error: { code: 'RATE_LIMITED', message },
      });
    },
  });
}

/** Creates the auth and general API rate limiters. */
export function createRateLimiters(config) {
  return {
    authLimiter: limiter(config, {
      windowMs: config.rateLimit.authWindowMs,
      limit: config.rateLimit.authMax,
      message: 'Too many authentication attempts. Please try again later.',
    }),
    apiLimiter: limiter(config, {
      windowMs: config.rateLimit.apiWindowMs,
      limit: config.rateLimit.apiMax,
      message: 'Too many requests. Please try again later.',
    }),
  };
}
