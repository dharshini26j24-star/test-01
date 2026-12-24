import { Router } from 'express';

import { COLLECTIONS } from '../constants.js';
import { asyncHandler } from '../middleware/errors.js';
import { validate } from '../middleware/validate.js';
import { serializeLibrary } from '../utils/serializers.js';
import { libraryBody } from '../validators/schemas.js';

/**
 * Per-account library (bookmarks, offline lessons and reading position).
 * The document is scoped by the authenticated user's id, never by a
 * client-supplied identifier.
 */
export function createLibraryRouter({ db, authenticate }) {
  const router = Router();
  const libraries = () => db.collection(COLLECTIONS.libraries);

  router.use(authenticate);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const doc = await libraries().findOne({ userId: req.user._id });
      res.json({ data: serializeLibrary(doc) });
    }),
  );

  router.put(
    '/',
    validate({ body: libraryBody }),
    asyncHandler(async (req, res) => {
      const body = req.validated.body;
      const update = {
        bookmarks: body.bookmarks,
        offline: body.offline,
        readingProgress: body.readingProgress,
        lastOpened: body.lastOpened,
        lastReadLessonId: body.lastReadLessonId ?? null,
        updatedAt: new Date(),
      };
      await libraries().updateOne(
        { userId: req.user._id },
        { $set: update, $setOnInsert: { userId: req.user._id } },
        { upsert: true },
      );
      const doc = await libraries().findOne({ userId: req.user._id });
      res.json({ data: serializeLibrary(doc) });
    }),
  );

  return router;
}
