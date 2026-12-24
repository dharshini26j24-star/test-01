import { Router } from 'express';

import { COLLECTIONS, ROLES } from '../constants.js';
import { requireAdmin } from '../middleware/auth.js';
import { ApiError, asyncHandler, toObjectId } from '../middleware/errors.js';
import { validate } from '../middleware/validate.js';
import { publicUser } from '../utils/serializers.js';
import { objectIdParam, updateRoleBody } from '../validators/schemas.js';

/**
 * Admin-only user management. Every route requires a valid access token whose
 * database role is `admin`, so a learner JWT cannot reach any handler here.
 */
export function createUsersRouter({ db, authenticate }) {
  const router = Router();
  const users = () => db.collection(COLLECTIONS.users);

  router.use(authenticate, requireAdmin);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const docs = await users()
        .find({})
        .sort({ createdAt: 1, email: 1 })
        .project({ passwordHash: 0, recoveryHash: 0 })
        .toArray();
      res.json({ data: { users: docs.map(publicUser) } });
    }),
  );

  router.patch(
    '/:id/role',
    validate({ params: objectIdParam, body: updateRoleBody }),
    asyncHandler(async (req, res) => {
      const targetId = toObjectId(req.validated.params.id);
      const target = targetId
        ? await users().findOne({ _id: targetId })
        : null;
      if (!target) {
        throw new ApiError(404, 'USER_NOT_FOUND', 'User was not found.');
      }

      const nextRole = req.validated.body.role;
      if (target.role === ROLES.admin && nextRole !== ROLES.admin) {
        const adminCount = await users().countDocuments({ role: ROLES.admin });
        if (adminCount <= 1) {
          throw new ApiError(
            409,
            'LAST_ADMIN',
            'At least one administrator must remain.',
          );
        }
      }

      if (target.role !== nextRole) {
        await users().updateOne(
          { _id: target._id },
          { $set: { role: nextRole, updatedAt: new Date() } },
        );
      }
      res.json({
        data: { user: publicUser({ ...target, role: nextRole }) },
      });
    }),
  );

  router.delete(
    '/:id',
    validate({ params: objectIdParam }),
    asyncHandler(async (req, res) => {
      const targetId = toObjectId(req.validated.params.id);
      if (targetId && targetId.equals(req.user._id)) {
        throw new ApiError(
          409,
          'CANNOT_DELETE_SELF',
          'You cannot delete your own account.',
        );
      }
      const target = targetId
        ? await users().findOne({ _id: targetId })
        : null;
      if (!target) {
        throw new ApiError(404, 'USER_NOT_FOUND', 'User was not found.');
      }
      if (target.role === ROLES.admin) {
        const adminCount = await users().countDocuments({ role: ROLES.admin });
        if (adminCount <= 1) {
          throw new ApiError(
            409,
            'LAST_ADMIN',
            'At least one administrator must remain.',
          );
        }
      }

      await Promise.all([
        users().deleteOne({ _id: target._id }),
        db
          .collection(COLLECTIONS.refreshTokens)
          .deleteMany({ userId: target._id }),
        db.collection(COLLECTIONS.libraries).deleteOne({ userId: target._id }),
        db.collection(COLLECTIONS.progress).deleteOne({ userId: target._id }),
      ]);
      res.status(204).end();
    }),
  );

  return router;
}
