// Checks the backup file format without a database: encrypt then decrypt,
// a wrong key and a changed byte are both refused, names are retargeted.
// Usage: node --import tsx scripts/backup-selftest.ts
import { decrypt, encrypt, retarget } from '../src/reach/backup.js';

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
console.log(ok ? 'backup encryption ok' : 'backup encryption FAILED');
process.exit(ok ? 0 : 1);
