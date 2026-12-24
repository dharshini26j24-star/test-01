import { createApp } from './app.js';
import { loadConfig } from './config.js';
import { connectToDatabase } from './db/mongo.js';

async function main() {
  const config = loadConfig(process.env);
  const { client, db } = await connectToDatabase(config.mongoUri);
  const app = createApp({ db, config });

  const server = app.listen(config.port, () => {
    const address = server.address();
    const port = typeof address === 'object' && address ? address.port : config.port;
    console.log(
      `[licensia-api] Listening on http://localhost:${port}${config.apiPrefix} (${config.env})`,
    );
  });

  let shuttingDown = false;
  const shutdown = (signal) => {
    if (shuttingDown) return;
    shuttingDown = true;
    console.log(`[licensia-api] ${signal} received, closing server...`);
    const forceExit = setTimeout(() => process.exit(1), 10_000);
    forceExit.unref();
    server.close(async () => {
      try {
        await client.close();
      } finally {
        clearTimeout(forceExit);
        process.exit(0);
      }
    });
  };

  process.on('SIGINT', () => shutdown('SIGINT'));
  process.on('SIGTERM', () => shutdown('SIGTERM'));
}

main().catch((error) => {
  console.error('[licensia-api] Failed to start:', error.message);
  process.exit(1);
});
