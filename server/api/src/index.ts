import Fastify from 'fastify';
import cors from '@fastify/cors';
import fastifyStatic from '@fastify/static';
import { config, filesDir } from './config.js';
import { mediaRoutes } from './routes/media.js';
import { uploadRoutes } from './routes/uploads.js';
import { tvRoutes } from './routes/tv.js';
import { pool } from './db/pool.js';

const app = Fastify({ logger: true });

await app.register(cors, { origin: true });

// Range-request support (video scrubbing, resumed downloads) comes for free
// from @fastify/static's underlying send() implementation.
await app.register(fastifyStatic, {
  root: filesDir,
  prefix: '/files/',
  decorateReply: false,
});

await app.register(uploadRoutes);
await app.register(mediaRoutes);
await app.register(tvRoutes);

app.get('/health', async () => {
  await pool.query('select 1');
  return { status: 'ok' };
});

app.listen({ port: config.port, host: '0.0.0.0' }, (err) => {
  if (err) {
    app.log.error(err);
    process.exit(1);
  }
});
