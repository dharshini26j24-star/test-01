import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, it } from 'node:test';

import jwt from 'jsonwebtoken';

import {
  STRONG_PASSWORD,
  authHeader,
  registerAndLogin,
  sampleContent,
  startTestContext,
} from './helpers.js';

describe('Role based access control and admin user management', () => {
  let context;
  let admin;
  let learner;

  before(async () => {
    context = await startTestContext();
  });

  after(async () => {
    await context.close();
  });

  beforeEach(async () => {
    await context.reset();
    admin = await registerAndLogin(context.api, 'admin@example.com');
    learner = await registerAndLogin(context.api, 'learner@example.com');
  });

  it('guards admin routes with authentication and the admin role', async () => {
    const anonymous = await context.api.get('/api/v1/users');
    assert.equal(anonymous.status, 401);
    assert.equal(anonymous.body.error.code, 'UNAUTHORIZED');

    const asLearner = await context.api.get('/api/v1/users').set(authHeader(learner.accessToken));
    assert.equal(asLearner.status, 403);
    assert.equal(asLearner.body.error.code, 'FORBIDDEN');

    const contentAsLearner = await context.api
      .put('/api/v1/content')
      .set(authHeader(learner.accessToken))
      .send(sampleContent());
    assert.equal(contentAsLearner.status, 403);

    const deleteContentAsLearner = await context.api
      .delete('/api/v1/content')
      .set(authHeader(learner.accessToken));
    assert.equal(deleteContentAsLearner.status, 403);

    const asAdmin = await context.api.get('/api/v1/users').set(authHeader(admin.accessToken));
    assert.equal(asAdmin.status, 200);
    assert.equal(asAdmin.body.data.users.length, 2);
    for (const user of asAdmin.body.data.users) {
      assert.deepEqual(Object.keys(user).sort(), ['createdAt', 'email', 'id', 'role']);
      assert.equal('passwordHash' in user, false);
      assert.equal('recoveryHash' in user, false);
    }
  });

  it('uses the role stored in the database rather than trusting the JWT claim', async () => {
    const forged = jwt.sign(
      { type: 'access', role: 'admin', email: learner.user.email, tv: 0 },
      context.config.jwt.accessSecret,
      {
        algorithm: 'HS256',
        expiresIn: '15m',
        issuer: context.config.jwt.issuer,
        audience: context.config.jwt.audience,
        subject: learner.user.id,
      },
    );
    const response = await context.api.get('/api/v1/users').set(authHeader(forged));
    assert.equal(response.status, 403);
    assert.equal(response.body.error.code, 'FORBIDDEN');

    const wrongSecret = jwt.sign({ type: 'access', role: 'admin', tv: 0 }, 'another-secret-that-is-long-enough-for-tests', {
      algorithm: 'HS256',
      issuer: context.config.jwt.issuer,
      audience: context.config.jwt.audience,
      subject: learner.user.id,
    });
    const badSignature = await context.api.get('/api/v1/users').set(authHeader(wrongSecret));
    assert.equal(badSignature.status, 401);
    assert.equal(badSignature.body.error.code, 'INVALID_TOKEN');
  });

  it('promotes and demotes users while protecting the last admin', async () => {
    const promote = await context.api
      .patch(`/api/v1/users/${learner.user.id}/role`)
      .set(authHeader(admin.accessToken))
      .send({ role: 'admin' });
    assert.equal(promote.status, 200);
    assert.equal(promote.body.data.user.role, 'admin');

    // The promoted user's existing token is now an admin without re-login.
    const asNewAdmin = await context.api.get('/api/v1/users').set(authHeader(learner.accessToken));
    assert.equal(asNewAdmin.status, 200);

    // Demote the original admin; one admin (the learner) still remains.
    const demote = await context.api
      .patch(`/api/v1/users/${admin.user.id}/role`)
      .set(authHeader(learner.accessToken))
      .send({ role: 'learner' });
    assert.equal(demote.status, 200);
    assert.equal(demote.body.data.user.role, 'learner');

    // The demoted admin loses access immediately with the same token.
    const afterDemotion = await context.api.get('/api/v1/users').set(authHeader(admin.accessToken));
    assert.equal(afterDemotion.status, 403);

    // The only remaining admin cannot be demoted.
    const lastAdmin = await context.api
      .patch(`/api/v1/users/${learner.user.id}/role`)
      .set(authHeader(learner.accessToken))
      .send({ role: 'learner' });
    assert.equal(lastAdmin.status, 409);
    assert.equal(lastAdmin.body.error.code, 'LAST_ADMIN');

    const invalidRole = await context.api
      .patch(`/api/v1/users/${learner.user.id}/role`)
      .set(authHeader(learner.accessToken))
      .send({ role: 'superuser' });
    assert.equal(invalidRole.status, 400);

    const unknownUser = await context.api
      .patch('/api/v1/users/000000000000000000000000/role')
      .set(authHeader(learner.accessToken))
      .send({ role: 'learner' });
    assert.equal(unknownUser.status, 404);
    assert.equal(unknownUser.body.error.code, 'USER_NOT_FOUND');

    const badId = await context.api
      .patch('/api/v1/users/not-an-id/role')
      .set(authHeader(learner.accessToken))
      .send({ role: 'learner' });
    assert.equal(badId.status, 400);
  });

  it('deletes users with safeguards and cleans up their data and sessions', async () => {
    await context.api
      .put('/api/v1/library')
      .set(authHeader(learner.accessToken))
      .send({ bookmarks: ['copyright-basics'], offline: [], readingProgress: {}, lastOpened: {} });
    await context.api
      .put('/api/v1/progress')
      .set(authHeader(learner.accessToken))
      .send({ completedTopics: [], completedLessons: ['copyright-basics'], completedLessonDates: {}, activeDates: ['2026-12-25'] });

    const self = await context.api
      .delete(`/api/v1/users/${admin.user.id}`)
      .set(authHeader(admin.accessToken));
    assert.equal(self.status, 409);
    assert.equal(self.body.error.code, 'CANNOT_DELETE_SELF');

    const removed = await context.api
      .delete(`/api/v1/users/${learner.user.id}`)
      .set(authHeader(admin.accessToken));
    assert.equal(removed.status, 204);

    const library = await context.db.collection('libraries').findOne({});
    assert.equal(library, null);
    const progress = await context.db.collection('progress').findOne({});
    assert.equal(progress, null);
    const refreshTokens = await context.db
      .collection('refresh_tokens')
      .find({ userId: { $exists: true } })
      .toArray();
    assert.equal(
      refreshTokens.some((token) => token.userId.toString() === learner.user.id),
      false,
    );

    // Deleted user's access token no longer works.
    const me = await context.api.get('/api/v1/auth/me').set(authHeader(learner.accessToken));
    assert.equal(me.status, 401);

    // Re-registering the same email creates a learner (admin already exists).
    const again = await registerAndLogin(context.api, 'learner@example.com');
    assert.equal(again.user.role, 'learner');
  });
});
