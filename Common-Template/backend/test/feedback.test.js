import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  authHeader,
  registerAndLogin,
  startTestContext,
} from './helpers.js';

describe('Feedback API and ownership rules', () => {
  let context;
  let admin;
  let learner;
  let otherLearner;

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
    otherLearner = await registerAndLogin(context.api, 'other@example.com');
  });

  it('requires authentication and validates input', async () => {
    const anonymous = await context.api.post('/api/v1/feedback').send({
      category: 'general',
      message: 'Hello',
    });
    assert.equal(anonymous.status, 401);

    const invalidCategory = await context.api
      .post('/api/v1/feedback')
      .set(authHeader(learner.accessToken))
      .send({ category: 'complaint', message: 'Hello' });
    assert.equal(invalidCategory.status, 400);

    const empty = await context.api
      .post('/api/v1/feedback')
      .set(authHeader(learner.accessToken))
      .send({ category: 'general', message: '   ' });
    assert.equal(empty.status, 400);

    const tooLong = await context.api
      .post('/api/v1/feedback')
      .set(authHeader(learner.accessToken))
      .send({ category: 'general', message: 'x'.repeat(801) });
    assert.equal(tooLong.status, 400);

    const injected = await context.api
      .post('/api/v1/feedback')
      .set(authHeader(learner.accessToken))
      .send({ category: 'general', message: 'Hello', status: 'resolved' });
    assert.equal(injected.status, 400);
  });

  it('lets learners submit and read only their own feedback', async () => {
    const created = await context.api
      .post('/api/v1/feedback')
      .set(authHeader(learner.accessToken))
      .send({ category: 'content', message: 'The fair use lesson could use more examples.' });
    assert.equal(created.status, 201);
    const entry = created.body.data;
    assert.equal(entry.authorEmail, 'learner@example.com');
    assert.equal(entry.status, 'newFeedback');
    assert.equal(entry.adminNote, null);
    assert.equal(entry.category, 'content');
    assert.ok(entry.id);

    await context.api
      .post('/api/v1/feedback')
      .set(authHeader(otherLearner.accessToken))
      .send({ category: 'bug', message: 'Quiz button did not respond.' });

    const own = await context.api.get('/api/v1/feedback').set(authHeader(learner.accessToken));
    assert.equal(own.status, 200);
    assert.equal(own.body.data.entries.length, 1);
    assert.equal(own.body.data.entries[0].id, entry.id);

    // Learners cannot triage or delete feedback, even their own.
    const patchOwn = await context.api
      .patch(`/api/v1/feedback/${entry.id}`)
      .set(authHeader(learner.accessToken))
      .send({ status: 'resolved' });
    assert.equal(patchOwn.status, 403);

    const deleteOwn = await context.api
      .delete(`/api/v1/feedback/${entry.id}`)
      .set(authHeader(learner.accessToken));
    assert.equal(deleteOwn.status, 403);
  });

  it('lets admins list, filter, annotate and delete all feedback', async () => {
    const seed = async (token, category, message) => {
      const response = await context.api
        .post('/api/v1/feedback')
        .set(authHeader(token))
        .send({ category, message });
      return response.body.data;
    };
    const first = await seed(learner.accessToken, 'general', 'First message');
    const second = await seed(otherLearner.accessToken, 'feature', 'Second message');
    const third = await seed(learner.accessToken, 'bug', 'Third message');

    const all = await context.api.get('/api/v1/feedback').set(authHeader(admin.accessToken));
    assert.equal(all.status, 200);
    assert.equal(all.body.data.entries.length, 3);

    const updated = await context.api
      .patch(`/api/v1/feedback/${first.id}`)
      .set(authHeader(admin.accessToken))
      .send({ status: 'reviewing', adminNote: '  Looking into this.  ' });
    assert.equal(updated.status, 200);
    assert.equal(updated.body.data.status, 'reviewing');
    assert.equal(updated.body.data.adminNote, 'Looking into this.');

    const resolved = await context.api
      .patch(`/api/v1/feedback/${second.id}`)
      .set(authHeader(admin.accessToken))
      .send({ status: 'resolved' });
    assert.equal(resolved.status, 200);
    assert.equal(resolved.body.data.adminNote, null);

    const byStatus = await context.api
      .get('/api/v1/feedback?status=resolved')
      .set(authHeader(admin.accessToken));
    assert.equal(byStatus.body.data.entries.length, 1);
    assert.equal(byStatus.body.data.entries[0].id, second.id);

    const byCategory = await context.api
      .get('/api/v1/feedback?category=bug')
      .set(authHeader(admin.accessToken));
    assert.equal(byCategory.body.data.entries.length, 1);
    assert.equal(byCategory.body.data.entries[0].id, third.id);

    // An empty note clears the stored note.
    const cleared = await context.api
      .patch(`/api/v1/feedback/${first.id}`)
      .set(authHeader(admin.accessToken))
      .send({ adminNote: '   ' });
    assert.equal(cleared.status, 200);
    assert.equal(cleared.body.data.adminNote, null);

    const emptyUpdate = await context.api
      .patch(`/api/v1/feedback/${first.id}`)
      .set(authHeader(admin.accessToken))
      .send({});
    assert.equal(emptyUpdate.status, 400);

    const removed = await context.api
      .delete(`/api/v1/feedback/${third.id}`)
      .set(authHeader(admin.accessToken));
    assert.equal(removed.status, 204);

    const afterDelete = await context.api.get('/api/v1/feedback').set(authHeader(admin.accessToken));
    assert.equal(afterDelete.body.data.entries.length, 2);

    const missing = await context.api
      .delete(`/api/v1/feedback/${third.id}`)
      .set(authHeader(admin.accessToken));
    assert.equal(missing.status, 404);
    assert.equal(missing.body.error.code, 'FEEDBACK_NOT_FOUND');
  });
});
