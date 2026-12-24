import { Router } from 'express';

import { COLLECTIONS, ROLES } from '../constants.js';
import { requireAdmin } from '../middleware/auth.js';
import { ApiError, asyncHandler, toObjectId } from '../middleware/errors.js';
import { validate } from '../middleware/validate.js';
import { serializeFeedback } from '../utils/serializers.js';
import {
  createFeedbackBody,
  listFeedbackQuery,
  objectIdParam,
  updateFeedbackBody,
} from '../validators/schemas.js';

/**
 * Learner feedback. Signed-in users can submit feedback and read only their
 * own entries; administrators can list everything and triage any entry.
 */
export function createFeedbackRouter({ db, authenticate }) {
  const router = Router();
  const feedback = () => db.collection(COLLECTIONS.feedback);

  router.use(authenticate);

  router.post(
    '/',
    validate({ body: createFeedbackBody }),
    asyncHandler(async (req, res) => {
      const { category, message } = req.validated.body;
      const now = new Date();
      const document = {
        category,
        message,
        authorId: req.user._id,
        authorEmail: req.user.email,
        status: 'newFeedback',
        adminNote: null,
        createdAt: now,
        updatedAt: now,
      };
      const result = await feedback().insertOne(document);
      res
        .status(201)
        .json({ data: serializeFeedback({ ...document, _id: result.insertedId }) });
    }),
  );

  router.get(
    '/',
    validate({ query: listFeedbackQuery }),
    asyncHandler(async (req, res) => {
      const filter = {};
      if (req.user.role !== ROLES.admin) filter.authorId = req.user._id;
      const { status, category } = req.validated.query;
      if (status) filter.status = status;
      if (category) filter.category = category;

      const docs = await feedback()
        .find(filter)
        .sort({ createdAt: -1 })
        .limit(500)
        .toArray();
      res.json({ data: { entries: docs.map(serializeFeedback) } });
    }),
  );

  router.patch(
    '/:id',
    requireAdmin,
    validate({ params: objectIdParam, body: updateFeedbackBody }),
    asyncHandler(async (req, res) => {
      const id = toObjectId(req.validated.params.id);
      const existing = id ? await feedback().findOne({ _id: id }) : null;
      if (!existing) {
        throw new ApiError(404, 'FEEDBACK_NOT_FOUND', 'Feedback was not found.');
      }

      const updates = { updatedAt: new Date() };
      const { status, adminNote } = req.validated.body;
      if (status !== undefined) updates.status = status;
      if (adminNote !== undefined) {
        const trimmed = adminNote === null ? '' : adminNote.trim();
        updates.adminNote = trimmed === '' ? null : trimmed;
      }

      await feedback().updateOne({ _id: existing._id }, { $set: updates });
      res.json({
        data: serializeFeedback({ ...existing, ...updates }),
      });
    }),
  );

  router.delete(
    '/:id',
    requireAdmin,
    validate({ params: objectIdParam }),
    asyncHandler(async (req, res) => {
      const id = toObjectId(req.validated.params.id);
      const result = id
        ? await feedback().deleteOne({ _id: id })
        : { deletedCount: 0 };
      if (result.deletedCount === 0) {
        throw new ApiError(404, 'FEEDBACK_NOT_FOUND', 'Feedback was not found.');
      }
      res.status(204).end();
    }),
  );

  return router;
}
