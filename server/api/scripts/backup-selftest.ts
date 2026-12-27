// Checks the backup file format without a database: encrypt then decrypt,
// a wrong key and a changed byte are both refused, names are retargeted.
// Usage: node --import tsx scripts/backup-selftest.ts
import { decrypt, encrypt, pgEnv, retarget, scrub } from '../src/reach/backup.js';

const plain = Buffer.from('COPY public.reach_outbox (id) FROM stdin;\nselect 1;\n');
const sealed = encrypt(plain, 'secret-one');
let ok = decrypt(sealed, 'secret-one').equals(plain) && !sealed.includes(plain);
try {
  decrypt(sealed, 'secret-two');
  ok = false;
} catch {
  // refused, as it should be
}
const tampered = Buffer.from(sealed);
tampered[tampered.length - 1] ^= 1;
try {
  decrypt(tampered, 'secret-one');
  ok = false;
} catch {
  // refused
}
ok = ok && retarget('x public.reach_outbox y public.reach_outbox_x', ['reach_outbox']) ===
  'x reach_restore_test.reach_outbox y reach_restore_test.reach_outbox_x';
// The database password never goes on a command line or into an error text.
const url = 'postgres://media_api:s3cr%40t@db.local:5544/media_server';
const env = pgEnv(url);
ok = ok && env.PGHOST === 'db.local' && env.PGPORT === '5544' && env.PGUSER === 'media_api' &&
  env.PGPASSWORD === 's3cr@t' && env.PGDATABASE === 'media_server';
const said = scrub(`Command failed: pg_dump --dbname ${url}\npassword s3cr@t s3cr%40t rejected`, url);
ok = ok && !said.includes('s3cr') && !said.includes(url);
console.log(ok ? 'backup encryption ok' : 'backup encryption FAILED');
process.exit(ok ? 0 : 1);
