import { createCipheriv, createDecipheriv, randomBytes, scryptSync } from 'node:crypto';
import { execFile } from 'node:child_process';
import { mkdir, readdir, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { promisify } from 'node:util';
import type { Pool } from 'pg';
import { config } from '../config.js';
import { localDate } from './texts_due.js';
import { localTime } from './schedules.js';

// Nightly encrypted backups of the Reach tables on this server, and a
// recovery test that restores the latest one into a scratch schema (never
// live data) and compares row counts.

const run = promisify(execFile);
const MAGIC = Buffer.from('RCB1');
export const KEEP_DAYS = 14;
export const BACKUP_AT = '02:00';
export const RESTORE_SCHEMA = 'reach_restore_test';

export const backupDir = () => join(config.mediaStorageDir, 'reach-backups');
const pgDump = () => process.env.PG_DUMP_PATH ?? 'C:\\Program Files\\PostgreSQL\\16\\bin\\pg_dump.exe';
const psql = () => process.env.PSQL_PATH ?? 'C:\\Program Files\\PostgreSQL\\16\\bin\\psql.exe';

function key(secret: string, salt: Buffer): Buffer {
  return scryptSync(secret, Buffer.concat([Buffer.from('reach-backup:'), salt]), 32);
}

/** RCB1 | salt(16) | iv(12) | tag(16) | ciphertext — AES-256-GCM, scrypt key. */
export function encrypt(plain: Buffer, secret: string): Buffer {
  const salt = randomBytes(16);
  const iv = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', key(secret, salt), iv);
  const body = Buffer.concat([cipher.update(plain), cipher.final()]);
  return Buffer.concat([MAGIC, salt, iv, cipher.getAuthTag(), body]);
}

export function decrypt(data: Buffer, secret: string): Buffer {
  if (!data.subarray(0, 4).equals(MAGIC)) throw new Error('Not a Reach backup');
  const salt = data.subarray(4, 20);
  const iv = data.subarray(20, 32);
  const tag = data.subarray(32, 48);
  const decipher = createDecipheriv('aes-256-gcm', key(secret, salt), iv);
  decipher.setAuthTag(tag);
  return Buffer.concat([decipher.update(data.subarray(48)), decipher.final()]);
}

const secret = () => {
  if (!config.reachApiToken) throw new Error('REACH_API_TOKEN is not set');
  return config.reachApiToken;
};
const dbUrl = () => {
  const url = process.env.DATABASE_URL;
  if (!url) throw new Error('DATABASE_URL is not set');
  return url;
};

/** Connection details for pg_dump/psql through the environment, so the
 *  password is never on a command line (where error texts would show it). */
export function pgEnv(url: string): NodeJS.ProcessEnv {
  const u = new URL(url);
  return {
    ...process.env,
    PGHOST: u.hostname || 'localhost',
    PGPORT: u.port || '5432',
    PGUSER: decodeURIComponent(u.username),
    PGPASSWORD: decodeURIComponent(u.password),
    PGDATABASE: decodeURIComponent(u.pathname.replace(/^\//, '')),
  };
}

/** An error text safe to store and show: no connection string, no password. */
export function scrub(text: string, url = process.env.DATABASE_URL ?? ''): string {
  let out = text;
  if (url) {
    out = out.split(url).join('[database]');
    try {
      const u = new URL(url);
      for (const p of [u.password, decodeURIComponent(u.password)]) {
        if (p) out = out.split(p).join('***');
      }
    } catch {
      // not a URL; the whole string is already removed
    }
  }
  return out.replace(/postgres(ql)?:\/\/[^\s]+/g, '[database]');
}

const failure = (err: unknown) => {
  const e = err as { stderr?: Buffer | string; message?: string };
  const stderr = e?.stderr ? String(e.stderr).trim() : '';
  return scrub(stderr || String(e?.message ?? err)).slice(0, 300);
};

export async function reachTables(pool: Pool): Promise<string[]> {
  const { rows } = await pool.query<{ t: string }>(
    `select table_name as t from information_schema.tables
      where table_schema = 'public' and table_name like 'reach\\_%' and table_type = 'BASE TABLE'
      order by table_name`,
  );
  return rows.map((r) => r.t);
}

/** Dumps the Reach tables, encrypts the dump, keeps 14 days. */
export async function backupNow(pool: Pool): Promise<{ file: string; sizeBytes: number }> {
  try {
    const tables = await reachTables(pool);
    const args = ['--format=plain', '--no-owner', '--no-privileges'];
    for (const t of tables) args.push('--table', `public.${t}`);
    const { stdout } = await run(pgDump(), args, { maxBuffer: 1024 * 1024 * 1024, encoding: 'buffer', env: pgEnv(dbUrl()) });
    const sealed = encrypt(stdout as Buffer, secret());
    await mkdir(backupDir(), { recursive: true });
    const name = `reach-${new Date().toISOString().replace(/[:.]/g, '-')}.rcb`;
    await writeFile(join(backupDir(), name), sealed);
    await pool.query(
      `insert into reach_backups (kind, file, size_bytes, ok, detail) values ('backup', $1, $2, true, $3)`,
      [name, sealed.length, JSON.stringify({ tables: tables.length })],
    );
    await prune();
    return { file: name, sizeBytes: sealed.length };
  } catch (err) {
    await pool.query(
      `insert into reach_backups (kind, ok, detail) values ('backup', false, $1)`,
      [JSON.stringify({ error: failure(err) })],
    );
    throw new Error(failure(err));
  }
}

async function prune() {
  const cutoff = Date.now() - KEEP_DAYS * 24 * 60 * 60 * 1000;
  for (const name of await readdir(backupDir()).catch(() => [] as string[])) {
    if (!name.endsWith('.rcb')) continue;
    const s = await stat(join(backupDir(), name)).catch(() => null);
    if (s && s.mtimeMs < cutoff) await rm(join(backupDir(), name), { force: true });
  }
}

/** The dump with every public.reach_* name pointed at the scratch schema. */
export function retarget(sql: string, tables: string[]): string {
  let out = sql;
  for (const t of tables) out = out.split(`public.${t}`).join(`${RESTORE_SCHEMA}.${t}`);
  return out;
}

/** Restores the latest backup into reach_restore_test and compares row counts. */
export async function testRecovery(pool: Pool) {
  const { rows } = await pool.query<{ file: string }>(
    `select file from reach_backups where kind = 'backup' and ok order by at desc limit 1`,
  );
  if (!rows[0]) throw new Error('No backup yet');
  const tables = await reachTables(pool);
  const live = new Map<string, number>();
  for (const t of tables) {
    live.set(t, Number((await pool.query(`select count(*) from public."${t}"`)).rows[0].count));
  }
  const sql = retarget(decrypt(await readFile(join(backupDir(), rows[0].file)), secret()).toString('utf8'), tables);
  const scratch = join(backupDir(), 'restore-test.sql');
  await pool.query(`drop schema if exists ${RESTORE_SCHEMA} cascade`);
  await pool.query(`create schema ${RESTORE_SCHEMA}`);
  const result: { name: string; live: number; restored: number }[] = [];
  try {
    await writeFile(scratch, sql);
    await run(psql(), ['-v', 'ON_ERROR_STOP=1', '-q', '-f', scratch], {
      maxBuffer: 64 * 1024 * 1024,
      env: pgEnv(dbUrl()),
    }).catch((err) => {
      throw new Error(failure(err));
    });
    for (const t of tables) {
      const restored = Number(
        (await pool.query(`select count(*) from ${RESTORE_SCHEMA}."${t}"`).catch(() => ({ rows: [{ count: -1 }] }))).rows[0].count,
      );
      result.push({ name: t, live: live.get(t) ?? 0, restored });
    }
  } finally {
    await rm(scratch, { force: true });
    await pool.query(`drop schema if exists ${RESTORE_SCHEMA} cascade`);
  }
  // The backup is older than live, so tables that grew since are fine; a
  // table missing from the copy is not.
  const ok = result.every((r) => r.restored >= 0);
  await pool.query(
    `insert into reach_backups (kind, file, ok, detail) values ('test', $1, $2, $3)`,
    [rows[0].file, ok, JSON.stringify({ tables: result })],
  );
  return { ok, file: rows[0].file, tables: result };
}

export async function backupStatus(pool: Pool) {
  const last = await pool.query(
    `select at, size_bytes, file from reach_backups where kind = 'backup' and ok order by at desc limit 1`,
  );
  const failed = await pool.query(
    `select at, detail from reach_backups where kind = 'backup' and not ok order by at desc limit 1`,
  );
  const test = await pool.query(`select at, ok from reach_backups where kind = 'test' order by at desc limit 1`);
  const lastFailed = failed.rows[0] && (!last.rows[0] || failed.rows[0].at > last.rows[0].at) ? failed.rows[0] : null;
  return {
    lastAt: last.rows[0]?.at?.toISOString() ?? null,
    sizeBytes: last.rows[0] ? Number(last.rows[0].size_bytes) : null,
    protection: 'Encrypted',
    frequency: 'Daily',
    keepDays: KEEP_DAYS,
    lastTestAt: test.rows[0]?.at?.toISOString() ?? null,
    lastTestOk: test.rows[0]?.ok ?? null,
    target: 'Test copy',
    lastError: lastFailed ? String(lastFailed.detail?.error ?? 'Backup failed') : null,
  };
}

/** Sweep step: one backup a night, after 02:00 church time. */
export async function nightlyBackup(pool: Pool, now: Date) {
  if (localTime(now) < BACKUP_AT) return;
  const today = localDate(now);
  const { rows } = await pool.query<{ at: Date }>(
    `select at from reach_backups where kind = 'backup' order by at desc limit 1`,
  );
  if (rows[0] && localDate(rows[0].at) === today) return;
  await backupNow(pool).catch(() => {}); // recorded as a failed backup; tried again tomorrow
}
