import Fastify from 'fastify';
import cors from '@fastify/cors';
import fastifyStatic from '@fastify/static';
import { config, filesDir } from './config.js';
import { mediaRoutes } from './routes/media.js';
import { sweepAbandonedUploads, uploadRoutes } from './routes/uploads.js';
import { tvRoutes } from './routes/tv.js';
import { radioRoutes } from './routes/radio.js';
import { snapshotRoutes } from './routes/snapshot.js';
import { liveRoutes } from './routes/live.js';
import { tvSectionRoutes } from './routes/tv_sections.js';
import { welcomeRoutes } from './routes/welcome.js';
import { reachRoutes } from './routes/reach.js';
import { reachHubRoutes } from './routes/reach_hub.js';
import { reachMoreRoutes } from './routes/reach_more.js';
import { pwRoutes } from './routes/pw.js';
import { startReachSweeps } from './reach/sweeps.js';
import { attachLiveIngest } from './live_ingest.js';
import { attachPwLive } from './pw/live.js';
import { attachPwClasses } from './pw/classes.js';
import { pool } from './db/pool.js';
import { resumeTranscodes } from './transcode.js';
import { backfillDurations } from './durations.js';

const app = Fastify({ logger: true });

await app.register(cors, { origin: true });

// Range-request support (video scrubbing, resumed downloads) comes for free
// from @fastify/static's underlying send() implementation.
await app.register(fastifyStatic, {
  root: filesDir,
  prefix: '/files/',
  decorateReply: false,
  // HLS renditions live under files/<id>/hls/ and never change once written
  // (ids are unique), so Cloudflare may keep them for good. The plugin's own
  // header would overwrite ours, hence cacheControl: false.
  cacheControl: false,
  setHeaders: (res, path) => {
    res.setHeader(
      'Cache-Control',
      /[\\/]hls[\\/]/.test(path) ? 'public, max-age=31536000, immutable' : 'public, max-age=0',
    );
  },
});

await app.register(uploadRoutes);
await app.register(mediaRoutes);
await app.register(tvRoutes);
await app.register(radioRoutes);
await app.register(snapshotRoutes);
await app.register(liveRoutes);
await app.register(tvSectionRoutes);
await app.register(welcomeRoutes);
await app.register(reachRoutes);
await app.register(reachHubRoutes);
await app.register(reachMoreRoutes);
await app.register(pwRoutes);

app.get('/health', async () => {
  await pool.query('select 1');
  return { status: 'ok' };
});

attachLiveIngest(app.server, app.log);
attachPwLive(app.server, app.log);
attachPwClasses(app.server, app.log);
if (process.env.NODE_ENV !== 'test') startReachSweeps(pool, app.log);

app.listen({ port: config.port, host: '0.0.0.0' }, (err) => {
  if (err) {
    app.log.error(err);
    process.exit(1);
  }
  resumeTranscodes().catch((error) => app.log.error(error, 'resuming transcodes failed'));
  backfillDurations().catch((error) => app.log.error(error, 'measuring durations failed'));
  const sweep = () => sweepAbandonedUploads().catch((error) => app.log.error(error, 'upload sweep failed'));
  void sweep();
  // Often enough that a file the radio held when it was deleted goes soon after.
  setInterval(sweep, Number(process.env.UPLOAD_SWEEP_INTERVAL_MS ?? 5 * 60 * 1000)).unref();
});
