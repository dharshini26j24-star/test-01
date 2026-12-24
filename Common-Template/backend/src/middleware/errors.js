import { ObjectId } from 'mongodb';

/**
 * Error type that is safe to return to API clients. Anything else becomes a
 * generic 500 response in the error handler.
 */
export class ApiError extends Error {
  /**
   * @param {number} status
   * @param {string} code
   * @param {string} message
   * @param {unknown} [details]
   */
  constructor(status, code, message, details) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

/** Wraps async route handlers so rejected promises reach the error handler. */
export function asyncHandler(handler) {
  return function wrapped(req, res, next) {
    Promise.resolve(handler(req, res, next)).catch(next);
  };
}

/** Accepts only canonical 24-hex MongoDB ObjectIds. */
export function toObjectId(value) {
  if (value instanceof ObjectId) return value;
  if (typeof value !== 'string') return null;
  if (!/^[a-f\d]{24}$/i.test(value)) return null;
  const objectId = new ObjectId(value);
  return objectId.toString() === value.toLowerCase() ? objectId : null;
}

export function notFoundHandler(req, res, next) {
  next(new ApiError(404, 'NOT_FOUND', 'The requested resource was not found.'));
}

// eslint-disable-next-line no-unused-vars
export function errorHandler(error, req, res, next) {
  if (res.headersSent) {
    return next(error);
  }

  if (error instanceof ApiError) {
    const body = {
      error: {
        code: error.code,
        message: error.message,
      },
    };
    if (error.details !== undefined) body.error.details = error.details;
    return res.status(error.status).json(body);
  }

  if (error?.type === 'entity.too.large') {
    return res.status(413).json({
      error: {
        code: 'PAYLOAD_TOO_LARGE',
        message: 'Request body is too large.',
      },
    });
  }

  if (error?.type === 'entity.parse.failed' || error instanceof SyntaxError) {
    return res.status(400).json({
      error: {
        code: 'INVALID_JSON',
        message: 'Request body must be valid JSON.',
      },
    });
  }

  // Never leak stack traces or database error details to clients.
  if (process.env.NODE_ENV !== 'test') {
    console.error('[licensia-api] Unhandled error:', error);
  }
  return res.status(500).json({
    error: {
      code: 'INTERNAL_ERROR',
      message: 'An unexpected server error occurred.',
    },
  });
}
