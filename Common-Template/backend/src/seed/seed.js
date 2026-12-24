import { randomBytes } from 'node:crypto';

import { loadConfig } from '../config.js';
import { COLLECTIONS, ROLES } from '../constants.js';
import { connectToDatabase } from '../db/mongo.js';
import {
  generateRecoveryCode,
  hashPassword,
  hashRecoveryCode,
  passwordIssues,
} from '../utils/password.js';

/**
 * Seeds an administrator account from ADMIN_EMAIL / ADMIN_PASSWORD.
 * If ADMIN_PASSWORD is omitted a strong password is generated and printed
 * once. Bundled curriculum content is published by the app's admin panel and
 * therefore does not need to be duplicated in this repository.
 */
async function main() {
  const config = loadConfig(process.env);
  const email = (process.env.ADMIN_EMAIL || '').trim().toLowerCase();
  if (!email) {
    console.error('ADMIN_EMAIL is required, for example: ADMIN_EMAIL=admin@example.com npm run seed');
    process.exit(1);
  }

  let password = process.env.ADMIN_PASSWORD || '';
  const generatedPassword = password === '';
  if (generatedPassword) {
    password = `Lx-${randomBytes(9).toString('base64url')}!7Qa`;
  }
  if (passwordIssues(password).length > 0) {
    console.error(
      'ADMIN_PASSWORD must be at least 8 characters and include upper, lower, number and symbol characters.',
    );
    process.exit(1);
  }

  const { client, db } = await connectToDatabase(config.mongoUri);
  try {
    const users = db.collection(COLLECTIONS.users);
    const existing = await users.findOne({ email });
    if (existing) {
      console.log(`[seed] Account ${email} already exists (role: ${existing.role}). No changes made.`);
      return;
    }

    const recoveryCode = generateRecoveryCode();
    const now = new Date();
    await users.insertOne({
      email,
      passwordHash: await hashPassword(password, config.bcryptRounds),
      recoveryHash: await hashRecoveryCode(recoveryCode, config.bcryptRounds),
      role: ROLES.admin,
      tokenVersion: 0,
      createdAt: now,
      updatedAt: now,
    });

    console.log(`[seed] Administrator created: ${email}`);
    if (generatedPassword) {
      console.log(`[seed] Generated password (shown once): ${password}`);
    }
    console.log(`[seed] Recovery code (shown once): ${recoveryCode}`);
  } finally {
    await client.close();
  }
}

main().catch((error) => {
  console.error('[seed] Failed:', error.message);
  process.exit(1);
});
