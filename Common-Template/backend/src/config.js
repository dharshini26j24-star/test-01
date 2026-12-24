import 'dotenv/config';

const PLACEHOLDER_MARKER = 'replace-with';

/**
 * Parses durations such as `15m`, `7d`, `3600` into seconds.
 * @param {string | number | undefined} value
 * @param {number} fallbackSeconds
 * @returns {number}
 */
export function parseDurationSeconds(value, fallbackSeconds) {
  if (typeof value === 'number' && Number.isFinite(value) && value > 0) {
    return Math.floor(value);
  }
  if (typeof value !== 'string') return fallbackSeconds;
  const trimmed = value.trim();
  if (/^\d+$/.test(trimmed)) {
    const seconds = Number(trimmed);
    return seconds > 0 ? seconds : fallbackSeconds;
  }
  const match = /^(\d+)\s*(s|m|h|d)$/i.exec(trimmed);
  if (!match) return fallbackSeconds;
  const amount = Number(match[1]);
  const multipliers = { s: 1, m: 60, h: 3600, d: 86400 };
  const seconds = amount * multipliers[match[2].toLowerCase()];
  return seconds > 0 ? seconds : fallbackSeconds;
}

/**
 * Reads the duration again for `jsonwebtoken` so string values such as `15m`
 * stay in their native format.
 * @param {string | number | undefined} value
 * @param {string} fallback
 * @returns {string | number}
 */
function jwtDuration(value, fallback) {
  if (typeof value === 'number' && Number.isFinite(value) && value > 0) {
    return Math.floor(value);
  }
  if (typeof value === 'string' && value.trim() !== '') {
    return value.trim();
  }
  return fallback;
}

function requireSecret(name, value, { isProduction }) {
  const secret = typeof value === 'string' ? value.trim() : '';
  const weak = secret.length < 32 || secret.includes(PLACEHOLDER_MARKER);
  if (weak) {
    if (isProduction) {
      throw new Error(
        `${name} must be set to a random value of at least 32 characters. ` +
          'Generate one with: node -e "console.log(require(\'node:crypto\').randomBytes(48).toString(\'hex\'))"',
      );
    }
    // Development convenience: derive a deterministic dev-only secret when the
    // variable is not configured, while still refusing placeholder values.
    if (secret.includes(PLACEHOLDER_MARKER)) {
      throw new Error(
        `${name} still contains the example placeholder. Replace it in .env with a random value of at least 32 characters.`,
      );
    }
    return `${name.toLowerCase()}-insecure-development-secret-${'0'.repeat(16)}`;
  }
  return secret;
}

function parseBoolean(value, fallback = false) {
  if (typeof value === 'boolean') return value;
  if (typeof value !== 'string') return fallback;
  return ['1', 'true', 'yes', 'on'].includes(value.trim().toLowerCase());
}

function parseInteger(value, fallback, { min, max }) {
  const parsed = Number.parseInt(String(value ?? ''), 10);
  if (!Number.isFinite(parsed)) return fallback;
  return Math.min(Math.max(parsed, min), max);
}

/**
 * Builds the runtime configuration from environment variables.
 * @param {Record<string, string | undefined>} env
 */
export function loadConfig(env = process.env) {
  const nodeEnv = (env.NODE_ENV || 'development').trim().toLowerCase();
  const isProduction = nodeEnv === 'production';
  const bcryptRounds = parseInteger(env.BCRYPT_ROUNDS, 12, { min: 4, max: 15 });
  const accessExpiresIn = jwtDuration(env.JWT_ACCESS_EXPIRES_IN, '15m');
  const refreshExpiresIn = jwtDuration(env.JWT_REFRESH_EXPIRES_IN, '7d');
  const accessExpiresInSeconds = parseDurationSeconds(accessExpiresIn, 900);
  const refreshExpiresInSeconds = parseDurationSeconds(refreshExpiresIn, 604800);

  const accessSecret = requireSecret('JWT_ACCESS_SECRET', env.JWT_ACCESS_SECRET, {
    isProduction,
  });
  const refreshSecret = requireSecret(
    'JWT_REFRESH_SECRET',
    env.JWT_REFRESH_SECRET,
    { isProduction },
  );
  if (accessSecret === refreshSecret) {
    throw new Error('JWT_ACCESS_SECRET and JWT_REFRESH_SECRET must be different.');
  }

  const corsOrigins = (env.CORS_ORIGINS || 'http://localhost:8080,http://127.0.0.1:8080')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);

  const mongoUri = (env.MONGODB_URI || '').trim();
  if (isProduction && !mongoUri) {
    throw new Error('MONGODB_URI must be set in production.');
  }

  return {
    env: nodeEnv,
    isProduction,
    isTest: nodeEnv === 'test',
    port: parseInteger(env.PORT, 4000, { min: 0, max: 65535 }),
    mongoUri: mongoUri || 'mongodb://127.0.0.1:27017/licensia',
    apiPrefix: '/api/v1',
    trustProxy: parseBoolean(env.TRUST_PROXY, false),
    corsOrigins,
    bcryptRounds,
    rateLimit: {
      authWindowMs:
        parseInteger(env.AUTH_RATE_LIMIT_WINDOW_MINUTES, 15, { min: 1, max: 1440 }) * 60_000,
      authMax: parseInteger(env.AUTH_RATE_LIMIT_MAX, 30, { min: 1, max: 100000 }),
      apiWindowMs: 15 * 60_000,
      apiMax: 600,
    },
    jwt: {
      accessSecret,
      refreshSecret,
      accessExpiresIn,
      refreshExpiresIn,
      accessExpiresInSeconds,
      refreshExpiresInSeconds,
      issuer: (env.JWT_ISSUER || 'licensia-api').trim(),
      audience: (env.JWT_AUDIENCE || 'licensia-app').trim(),
    },
  };
}
