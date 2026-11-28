// Dev-only: a real Postgres-wire-protocol endpoint with no Docker/native
// Postgres install required, for local development and for verifying this
// API's SQL actually works. Not used in production (see docker-compose.yml,
// which runs a real `postgres:16-alpine` instead) — PGlite is a genuine
// Postgres (compiled to WASM), not a mock, so behavior here matches prod.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { PGlite } from '@electric-sql/pglite';
import { PGLiteSocketServer } from '@electric-sql/pglite-socket';

const __dirname = dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.DEV_DB_PORT ?? 5433);

const db = new PGlite();
const initSql = readFileSync(join(__dirname, '..', '..', 'db', 'init', '001_init.sql'), 'utf8');
await db.exec(initSql);

const server = new PGLiteSocketServer({ db, port, host: '127.0.0.1' });
await server.start();
console.log(`dev Postgres-compatible server listening on 127.0.0.1:${port}`);
console.log(`DATABASE_URL=postgres://postgres@127.0.0.1:${port}/postgres`);
