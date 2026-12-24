import { ApiError } from './errors.js';

/**
 * Validates `body`, `params` and `query` against zod schemas. Parsed values are
 * stored on `req.validated` so unknown keys are stripped and raw input can
 * never reach a database query.
 * @param {{ body?: import('zod').ZodType, params?: import('zod').ZodType, query?: import('zod').ZodType }} schemas
 */
export function validate(schemas) {
  return function validateRequest(req, res, next) {
    const validated = {};
    for (const key of ['params', 'query', 'body']) {
      const schema = schemas[key];
      if (!schema) continue;
      const input = key === 'body' ? (req.body ?? {}) : req[key];
      const result = schema.safeParse(input);
      if (!result.success) {
        const details = result.error.issues.map((issue) => ({
          field: issue.path.join('.') || key,
          message: issue.message,
        }));
        return next(
          new ApiError(400, 'VALIDATION_ERROR', 'Request validation failed.', details),
        );
      }
      validated[key] = result.data;
    }
    req.validated = validated;
    return next();
  };
}
