import { Router } from 'express';

import { COLLECTIONS, CONTENT_DOC_ID } from '../constants.js';
import { requireAdmin } from '../middleware/auth.js';
import { asyncHandler } from '../middleware/errors.js';
import { validate } from '../middleware/validate.js';
import { serializeContent } from '../utils/serializers.js';
import { contentBody } from '../validators/schemas.js';

/**
 * Curriculum content is a singleton REST resource. Reading is public so the
 * learner app can fetch published content before signing in; replacing or
 * resetting it requires an administrator token.
 */
export function createContentRouter({ db, authenticate }) {
  const router = Router();
  const content = () => db.collection(COLLECTIONS.content);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const doc = await content().findOne({ _id: CONTENT_DOC_ID });
      res.json({ data: serializeContent(doc) });
    }),
  );

  router.put(
    '/',
    authenticate,
    requireAdmin,
    validate({ body: contentBody }),
    asyncHandler(async (req, res) => {
      const { modules, quizzes } = req.validated.body;
      const now = new Date();
      const document = {
        _id: CONTENT_DOC_ID,
        modules,
        quizzes,
        updatedAt: now,
        updatedBy: req.user._id,
        updatedByEmail: req.user.email,
      };
      await content().replaceOne({ _id: CONTENT_DOC_ID }, document, {
        upsert: true,
      });
      res.json({ data: serializeContent(document) });
    }),
  );

  router.delete(
    '/',
    authenticate,
    requireAdmin,
    asyncHandler(async (req, res) => {
      await content().deleteOne({ _id: CONTENT_DOC_ID });
      res.status(204).end();
    }),
  );

  return router;
}
