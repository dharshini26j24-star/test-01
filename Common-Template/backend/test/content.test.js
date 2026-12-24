import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  authHeader,
  registerAndLogin,
  sampleContent,
  startTestContext,
} from './helpers.js';

describe('Content REST resource', () => {
  let context;
  let admin;

  before(async () => {
    context = await startTestContext();
  });

  after(async () => {
    await context.close();
  });

  beforeEach(async () => {
    await context.reset();
    admin = await registerAndLogin(context.api, 'admin@example.com');
  });

  it('returns bundled fallback metadata until content is published', async () => {
    const response = await context.api.get('/api/v1/content');
    assert.equal(response.status, 200);
    assert.deepEqual(response.body.data, {
      customized: false,
      modules: [],
      quizzes: [],
      updatedAt: null,
    });
  });

  it('allows an admin to publish, replace and reset content', async () => {
    const content = sampleContent();
    const published = await context.api
      .put('/api/v1/content')
      .set(authHeader(admin.accessToken))
      .send(content);
    assert.equal(published.status, 200);
    assert.equal(published.body.data.customized, true);
    assert.equal(published.body.data.modules.length, 6);
    assert.equal(published.body.data.quizzes.length, 2);
    assert.equal(typeof published.body.data.updatedAt, 'string');

    // Reading is public.
    const fetched = await context.api.get('/api/v1/content');
    assert.equal(fetched.status, 200);
    assert.equal(fetched.body.data.customized, true);
    assert.deepEqual(fetched.body.data.modules, content.modules);
    assert.deepEqual(fetched.body.data.quizzes, content.quizzes);

    const stored = await context.db.collection('content').findOne({});
    assert.equal(stored.updatedByEmail, 'admin@example.com');
    assert.equal('_id' in stored, true);

    // Replacing content removes old items.
    const replaced = sampleContent();
    replaced.quizzes = [];
    const second = await context.api
      .put('/api/v1/content')
      .set(authHeader(admin.accessToken))
      .send(replaced);
    assert.equal(second.status, 200);
    const afterReplace = await context.api.get('/api/v1/content');
    assert.deepEqual(afterReplace.body.data.quizzes, []);

    const reset = await context.api
      .delete('/api/v1/content')
      .set(authHeader(admin.accessToken));
    assert.equal(reset.status, 204);
    const afterReset = await context.api.get('/api/v1/content');
    assert.equal(afterReset.body.data.customized, false);
  });

  it('validates content structure before writing to MongoDB', async () => {
    const put = (body) =>
      context.api.put('/api/v1/content').set(authHeader(admin.accessToken)).send(body);

    const missingModule = sampleContent();
    missingModule.modules.pop();
    let response = await put(missingModule);
    assert.equal(response.status, 400);
    assert.equal(response.body.error.code, 'VALIDATION_ERROR');

    const duplicateModule = sampleContent();
    duplicateModule.modules[1] = { ...duplicateModule.modules[0] };
    response = await put(duplicateModule);
    assert.equal(response.status, 400);

    const duplicateLesson = sampleContent();
    duplicateLesson.modules[0].lessons.push({ ...duplicateLesson.modules[0].lessons[0] });
    response = await put(duplicateLesson);
    assert.equal(response.status, 400);
    assert.ok(response.body.error.details.some((item) => item.message.includes('Duplicate lesson id')));

    const badCorrectIndex = sampleContent();
    badCorrectIndex.quizzes[0].questions[0].correctIndex = 99;
    response = await put(badCorrectIndex);
    assert.equal(response.status, 400);

    const badMinutes = sampleContent();
    badMinutes.modules[0].lessons[0].minutes = 0;
    response = await put(badMinutes);
    assert.equal(response.status, 400);

    const badOptionCount = sampleContent();
    badOptionCount.quizzes[0].questions[0].options = [{ en: 'Only one', ta: 'ஒன்று' }];
    badOptionCount.quizzes[0].questions[0].correctIndex = 0;
    response = await put(badOptionCount);
    assert.equal(response.status, 400);

    const emptyQuestion = sampleContent();
    emptyQuestion.quizzes[0].questions[0].prompt = { en: '  ', ta: '' };
    response = await put(emptyQuestion);
    assert.equal(response.status, 400);

    // Nothing was persisted by invalid requests.
    const stored = await context.db.collection('content').findOne({});
    assert.equal(stored, null);
  });

  it('rejects malformed JSON and oversized payloads', async () => {
    const malformed = await context.api
      .put('/api/v1/content')
      .set(authHeader(admin.accessToken))
      .set('Content-Type', 'application/json')
      .send('{"modules": [');
    assert.equal(malformed.status, 400);
    assert.equal(malformed.body.error.code, 'INVALID_JSON');

    const hugeModule = sampleContent();
    hugeModule.modules[0].lessons[0].summary = {
      en: 'x'.repeat(1_200_000),
      ta: 'y'.repeat(1_200_000),
    };
    const tooLarge = await context.api
      .put('/api/v1/content')
      .set(authHeader(admin.accessToken))
      .send(hugeModule);
    assert.equal(tooLarge.status, 413);
    assert.equal(tooLarge.body.error.code, 'PAYLOAD_TOO_LARGE');
  });
});
