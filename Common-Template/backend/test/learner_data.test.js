import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  authHeader,
  registerAndLogin,
  startTestContext,
} from './helpers.js';

describe('Health, library and progress endpoints', () => {
  let context;
  let first;
  let second;

  before(async () => {
    context = await startTestContext();
  });

  after(async () => {
    await context.close();
  });

  beforeEach(async () => {
    await context.reset();
    first = await registerAndLogin(context.api, 'first@example.com');
    second = await registerAndLogin(context.api, 'second@example.com');
  });

  it('reports health', async () => {
    const response = await context.api.get('/api/v1/health');
    assert.equal(response.status, 200);
    assert.equal(response.body.data.status, 'ok');
    assert.equal(response.body.data.database, 'connected');
  });

  it('stores a library per authenticated user', async () => {
    const anonymous = await context.api.get('/api/v1/library');
    assert.equal(anonymous.status, 401);

    const empty = await context.api.get('/api/v1/library').set(authHeader(first.accessToken));
    assert.equal(empty.status, 200);
    assert.deepEqual(empty.body.data, {
      bookmarks: [],
      offline: [],
      readingProgress: {},
      lastOpened: {},
      lastReadLessonId: null,
      updatedAt: null,
    });

    const library = {
      bookmarks: ['copyright-basics', 'fair-use'],
      offline: ['fair-use'],
      readingProgress: { 'fair-use': 0.42, 'copyright-basics': 1 },
      lastOpened: { 'fair-use': '2026-12-25T08:30:00.000Z' },
      lastReadLessonId: 'fair-use',
    };
    const saved = await context.api
      .put('/api/v1/library')
      .set(authHeader(first.accessToken))
      .send(library);
    assert.equal(saved.status, 200);
    assert.equal(saved.body.data.bookmarks.length, 2);
    assert.equal(saved.body.data.readingProgress['fair-use'], 0.42);
    assert.equal(saved.body.data.lastReadLessonId, 'fair-use');
    assert.equal(typeof saved.body.data.updatedAt, 'string');

    const fetched = await context.api.get('/api/v1/library').set(authHeader(first.accessToken));
    assert.deepEqual(fetched.body.data.bookmarks, library.bookmarks);
    assert.deepEqual(fetched.body.data.readingProgress, library.readingProgress);

    // A second user sees their own empty library.
    const other = await context.api.get('/api/v1/library').set(authHeader(second.accessToken));
    assert.deepEqual(other.body.data.bookmarks, []);

    // Replacing is a full update, not a partial merge.
    const replaced = await context.api
      .put('/api/v1/library')
      .set(authHeader(first.accessToken))
      .send({ bookmarks: [], offline: [], readingProgress: {}, lastOpened: {} });
    assert.equal(replaced.status, 200);
    assert.deepEqual(replaced.body.data.bookmarks, []);
    assert.equal(replaced.body.data.lastReadLessonId, null);
  });

  it('validates library payloads', async () => {
    const put = (body) =>
      context.api.put('/api/v1/library').set(authHeader(first.accessToken)).send(body);

    let response = await put({
      bookmarks: ['ok'],
      offline: [],
      readingProgress: { 'some-lesson': 1.5 },
      lastOpened: {},
    });
    assert.equal(response.status, 400);

    response = await put({
      bookmarks: ['bad id with spaces'],
      offline: [],
      readingProgress: {},
      lastOpened: {},
    });
    assert.equal(response.status, 400);

    response = await put({
      bookmarks: [],
      offline: [],
      readingProgress: {},
      lastOpened: { 'some-lesson': 'not-a-date' },
    });
    assert.equal(response.status, 400);

    response = await put({
      bookmarks: [],
      offline: [],
      readingProgress: {},
      lastOpened: {},
      userId: '000000000000000000000000',
    });
    assert.equal(response.status, 400);
  });

  it('stores progress per authenticated user', async () => {
    const empty = await context.api.get('/api/v1/progress').set(authHeader(first.accessToken));
    assert.equal(empty.status, 200);
    assert.deepEqual(empty.body.data, {
      completedTopics: [],
      completedLessons: [],
      completedLessonDates: {},
      activeDates: [],
      updatedAt: null,
    });

    const progress = {
      completedTopics: ['copyrightBasics', 'fairUse'],
      completedLessons: ['copyright-basics', 'fair-use'],
      completedLessonDates: {
        'copyright-basics': '2026-12-24T10:00:00.000Z',
        'fair-use': '2026-12-25T09:15:00.000Z',
      },
      activeDates: ['2026-12-24', '2026-12-25'],
    };
    const saved = await context.api
      .put('/api/v1/progress')
      .set(authHeader(first.accessToken))
      .send(progress);
    assert.equal(saved.status, 200);
    assert.deepEqual(saved.body.data.completedTopics, progress.completedTopics);
    assert.deepEqual(saved.body.data.activeDates, progress.activeDates);

    const other = await context.api.get('/api/v1/progress').set(authHeader(second.accessToken));
    assert.deepEqual(other.body.data.completedLessons, []);

    const put = (body) =>
      context.api.put('/api/v1/progress').set(authHeader(first.accessToken)).send(body);

    let invalid = await put({ ...progress, completedTopics: ['unknownTopic'] });
    assert.equal(invalid.status, 400);

    invalid = await put({ ...progress, activeDates: ['25-12-2026'] });
    assert.equal(invalid.status, 400);

    invalid = await put({
      ...progress,
      completedLessonDates: { 'fair-use': 'yesterday' },
    });
    assert.equal(invalid.status, 400);

    invalid = await put({ ...progress, completedLessons: 'not-an-array' });
    assert.equal(invalid.status, 400);
  });
});
