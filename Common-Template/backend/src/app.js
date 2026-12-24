import express from 'express';
import helmet from 'helmet';

import { createAuthenticate } from './middleware/auth.js';
import { errorHandler, notFoundHandler } from './middleware/errors.js';
import {
  createCorsMiddleware,
  createRateLimiters,
} from './middleware/security.js';
import { createAuthRouter } from './routes/authRoutes.js';
import { createContentRouter } from './routes/contentRoutes.js';
import { createFeedbackRouter } from './routes/feedbackRoutes.js';
import { createHealthRouter } from './routes/healthRoutes.js';
import { createLibraryRouter } from './routes/libraryRoutes.js';
import { createProgressRouter } from './routes/progressRoutes.js';
import { createUsersRouter } from './routes/userRoutes.js';

/**
 * Builds the Express application. The database handle and configuration are
 * injected so the same app can run against production MongoDB or an in-memory
 * server during tests.
 *
 * @param {{ db: import('mongodb').Db, config: ReturnType<typeof import('./config.js').loadConfig> }} deps
 */
export function createApp({ db, config }) {
  const app = express();
  app.disable('x-powered-by');
  if (config.trustProxy) app.set('trust proxy', 1);

  app.use(helmet());
  app.use(createCorsMiddleware(config));
  app.use(express.json({ limit: '1mb' }));

  const authenticate = createAuthenticate({ db, config });
  const { apiLimiter } = createRateLimiters(config);

  const api = express.Router();
  api.use(apiLimiter);
  api.use('/health', createHealthRouter({ db }));
  api.use('/auth', createAuthRouter({ db, config }));
  api.use('/users', createUsersRouter({ db, authenticate }));
  api.use('/content', createContentRouter({ db, authenticate }));
  api.use('/feedback', createFeedbackRouter({ db, authenticate }));
  api.use('/library', createLibraryRouter({ db, authenticate }));
  api.use('/progress', createProgressRouter({ db, authenticate }));

  app.use(config.apiPrefix, api);

  app.get('/', (req, res) => {
    res.json({
      data: {
        name: 'LICENSIA API',
        version: 'v1',
        health: `${config.apiPrefix}/health`,
      },
    });
  });

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
