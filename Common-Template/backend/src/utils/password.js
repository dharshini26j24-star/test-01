import { createHash, randomInt } from 'node:crypto';

import bcrypt from 'bcryptjs';

/** Rule identifiers mirror `PasswordRule` in the Flutter app. */
export function passwordIssues(password) {
  if (typeof password !== 'string' || password.length === 0) {
    return ['minLength', 'uppercase', 'lowercase', 'number', 'symbol'];
  }
  const issues = [];
  if (password.length < 8) issues.push('minLength');
  if (!/[A-Z]/.test(password)) issues.push('uppercase');
  if (!/[a-z]/.test(password)) issues.push('lowercase');
  if (!/[0-9]/.test(password)) issues.push('number');
  if (!/[^A-Za-z0-9]/.test(password)) issues.push('symbol');
  return issues;
}

/**
 * bcrypt only reads the first 72 bytes of its input. Hashing a SHA-256 digest
 * first keeps every character of long passwords significant while keeping the
 * stored value bcrypt-compatible.
 */
function prehash(value) {
  return createHash('sha256').update(value, 'utf8').digest('hex');
}

export async function hashPassword(password, rounds) {
  return bcrypt.hash(prehash(password), rounds);
}

export async function verifyPassword(password, hash) {
  if (typeof password !== 'string' || typeof hash !== 'string' || hash.length === 0) {
    return false;
  }
  try {
    return await bcrypt.compare(prehash(password), hash);
  } catch {
    return false;
  }
}

const RECOVERY_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const RECOVERY_CODE_LENGTH = 12;

/** Generates a one-time recovery code formatted as XXXX-XXXX-XXXX. */
export function generateRecoveryCode() {
  const chars = Array.from(
    { length: RECOVERY_CODE_LENGTH },
    () => RECOVERY_ALPHABET[randomInt(RECOVERY_ALPHABET.length)],
  );
  return `${chars.slice(0, 4).join('')}-${chars.slice(4, 8).join('')}-${chars.slice(8).join('')}`;
}

export function normalizeRecoveryCode(code) {
  return String(code ?? '')
    .toUpperCase()
    .replace(/[^A-Z0-9]/g, '');
}

export async function hashRecoveryCode(code, rounds) {
  return bcrypt.hash(prehash(normalizeRecoveryCode(code)), rounds);
}

export async function verifyRecoveryCode(code, hash) {
  if (typeof hash !== 'string' || hash.length === 0) return false;
  try {
    return await bcrypt.compare(prehash(normalizeRecoveryCode(code)), hash);
  } catch {
    return false;
  }
}
