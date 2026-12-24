import { MongoClient } from 'mongodb';

import { COLLECTIONS } from '../constants.js';

/**
 * Creates the indexes required for authentication, ownership lookups and
 * automatic expiry of refresh tokens. Safe to run on every boot.
 * @param {import('mongodb').Db} db
 */
export async function ensureIndexes(db) {
  await Promise.all([
    db.collection(COLLECTIONS.users).createIndex({ email: 1 }, { unique: true }),
    db
      .collection(COLLECTIONS.refreshTokens)
      .createIndex({ tokenHash: 1 }, { unique: true }),
    db
      .collection(COLLECTIONS.refreshTokens)
      .createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0 }),
    db.collection(COLLECTIONS.refreshTokens).createIndex({ userId: 1 }),
    db
      .collection(COLLECTIONS.feedback)
      .createIndex({ createdAt: -1 }),
    db
      .collection(COLLECTIONS.feedback)
      .createIndex({ authorId: 1, createdAt: -1 }),
    db
      .collection(COLLECTIONS.libraries)
      .createIndex({ userId: 1 }, { unique: true }),
    db
      .collection(COLLECTIONS.progress)
      .createIndex({ userId: 1 }, { unique: true }),
  ]);
}

/**
 * Connects to MongoDB and prepares indexes.
 * @param {string} uri
 * @returns {Promise<{ client: MongoClient, db: import('mongodb').Db }>}
 */
export async function connectToDatabase(uri) {
  const client = new MongoClient(uri, {
    serverSelectionTimeoutMS: 10_000,
  });
  await client.connect();
  const db = client.db();
  await ensureIndexes(db);
  return { client, db };
}
