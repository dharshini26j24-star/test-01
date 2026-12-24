import { Router } from 'express';

import { ApiError, asyncHandler } from '../middleware/errors.js';

export function createHealthRouter({ db }) {
  const router = Router();

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      try {
        await db.command({ ping: 1 });
      } catch {
        throw new ApiError(503, 'DATABASE_UNAVAILABLE', 'Database is unavailable.');
      }
      res.json({
        data: { status: 'ok', database: 'connected', time: new Date().toISOString() },
      });
    }),
  );

  return router;
}
