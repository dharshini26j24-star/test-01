import { Router } from 'express';

import { COLLECTIONS } from '../constants.js';
import { asyncHandler } from '../middleware/errors.js';
import { validate } from '../middleware/validate.js';
import { serializeProgress } from '../utils/serializers.js';
import { progressBody } from '../validators/schemas.js';

/**
 * Per-account learning progress (completed lessons/topics and active days).
 * Scoped by the authenticated user's id.
 */
export function createProgressRouter({ db, authenticate }) {
  const router = Router();
  const progress = () => db.collection(COLLECTIONS.progress);

  router.use(authenticate);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const doc = await progress().findOne({ userId: req.user._id });
      res.json({ data: serializeProgress(doc) });
    }),
  );

  router.put(
    '/',
    validate({ body: progressBody }),
    asyncHandler(async (req, res) => {
      const body = req.validated.body;
      const update = {
        completedTopics: body.completedTopics,
        completedLessons: body.completedLessons,
        completedLessonDates: body.completedLessonDates,
        activeDates: body.activeDates,
        updatedAt: new Date(),
      };
      await progress().updateOne(
        { userId: req.user._id },
        { $set: update, $setOnInsert: { userId: req.user._id } },
        { upsert: true },
      );
      const doc = await progress().findOne({ userId: req.user._id });
      res.json({ data: serializeProgress(doc) });
    }),
  );

  return router;
}
