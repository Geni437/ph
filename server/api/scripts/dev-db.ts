// Dev-only: a real Postgres-wire-protocol endpoint with no Docker/native
// Postgres install required, for local development and for verifying this
// API's SQL actually works. Not used in production (see docker-compose.yml,
// which runs a real `postgres:16-alpine` instead) — PGlite is a genuine
// Postgres (compiled to WASM), not a mock, so behavior here matches prod.
import { readdirSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { PGlite } from '@electric-sql/pglite';
import { PGLiteSocketServer } from '@electric-sql/pglite-socket';

const __dirname = dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.DEV_DB_PORT ?? 5433);

const db = new PGlite();
const initDir = join(__dirname, '..', '..', 'db', 'init');
for (const file of readdirSync(initDir).filter((f) => f.endsWith('.sql')).sort()) {
  await db.exec(readFileSync(join(initDir, file), 'utf8'));
}

// The default is 1 connection, which resets a second pg.Pool connection; the
// api, radio and tv services each hold their own pool.
const server = new PGLiteSocketServer({ db, port, host: '127.0.0.1', maxConnections: 20 });
await server.start();
console.log(`dev Postgres-compatible server listening on 127.0.0.1:${port}`);
console.log(`DATABASE_URL=postgres://postgres@127.0.0.1:${port}/postgres`);
