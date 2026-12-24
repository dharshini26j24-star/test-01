import { MongoMemoryServer } from 'mongodb-memory-server';
import request from 'supertest';

import { createApp } from '../src/app.js';
import { loadConfig } from '../src/config.js';
import { ensureIndexes } from '../src/db/mongo.js';

/**
 * Starts an in-memory MongoDB instance and an Express app for integration
 * tests. Tests run sequentially so a single shared instance is reused and the
 * database is wiped between tests.
 */
export async function startTestContext() {
  const mongo = await MongoMemoryServer.create();
  const { MongoClient } = await import('mongodb');
  const client = new MongoClient(mongo.getUri());
  await client.connect();
  const db = client.db('licensia_test');
  await ensureIndexes(db);

  const config = loadConfig({
    NODE_ENV: 'test',
    MONGODB_URI: mongo.getUri(),
    JWT_ACCESS_SECRET: 'test-access-secret-that-is-at-least-32-characters-long',
    JWT_REFRESH_SECRET: 'test-refresh-secret-that-is-at-least-32-characters-long',
    JWT_ACCESS_EXPIRES_IN: '15m',
    JWT_REFRESH_EXPIRES_IN: '7d',
    BCRYPT_ROUNDS: '4',
  });
  const app = createApp({ db, config });
  const api = request(app);

  return {
    mongo,
    client,
    db,
    config,
    app,
    api,
    async reset() {
      const collections = await db.collections();
      await Promise.all(collections.map((collection) => collection.deleteMany({})));
    },
    async close() {
      await client.close();
      await mongo.stop();
    },
  };
}

export const STRONG_PASSWORD = 'Str0ng!Passw0rd';

export async function registerUser(api, email, password = STRONG_PASSWORD) {
  const response = await api
    .post('/api/v1/auth/register')
    .send({ email, password, confirmPassword: password });
  return response;
}

export async function registerAndLogin(api, email, password = STRONG_PASSWORD) {
  const response = await registerUser(api, email, password);
  if (response.status !== 201) {
    throw new Error(`Registration failed: ${response.status} ${JSON.stringify(response.body)}`);
  }
  return {
    user: response.body.data.user,
    accessToken: response.body.data.accessToken,
    refreshToken: response.body.data.refreshToken,
    recoveryCode: response.body.data.recoveryCode,
  };
}

export function authHeader(token) {
  return { Authorization: `Bearer ${token}` };
}

export function sampleContent() {
  const localized = (en, ta = `${en} (TA)`) => ({ en, ta });
  const lesson = (id, title) => ({
    id,
    title: localized(title),
    summary: localized(`${title} summary`),
    minutes: 5,
    sections: [
      {
        heading: localized('Section heading'),
        paragraphs: [localized('A paragraph of lesson content.')],
      },
    ],
    takeaways: [localized('Remember this.')],
    example: localized('An example.'),
  });
  const question = (id) => ({
    id,
    prompt: localized('Question prompt?'),
    options: [
      localized('Option A'),
      localized('Option B'),
      localized('Option C'),
      localized('Option D'),
    ],
    correctIndex: 1,
    explanation: localized('Because option B is correct.'),
  });

  return {
    modules: [
      ['copyrightBasics', 'copyrightBasics', 'Copyright basics'],
      ['fairUse', 'fairUse', 'Fair use'],
      ['creativeCommons', 'creativeCommons', 'Creative Commons'],
      ['attribution', 'attribution', 'Attribution'],
      ['publicDomain', 'publicDomain', 'Public domain'],
      ['sharingYourWork', null, 'Sharing your work'],
    ].map(([id, topic, title]) => ({
      id,
      topic,
      title: localized(title),
      description: localized(`${title} description`),
      lessons: [lesson(`${id}-lesson`, `${title} lesson`)],
    })),
    quizzes: ['copyrightBasics', 'fairUse'].map((moduleId) => ({
      id: `${moduleId}-quiz`,
      moduleId,
      title: localized(`${moduleId} quiz`),
      description: localized(`${moduleId} quiz description`),
      questions: [question(`${moduleId}-quiz-q1`)],
    })),
  };
}
