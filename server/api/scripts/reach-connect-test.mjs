// Awaken Connect on our server: the church-phone outbox, the shared inbox,
// phone status, scheduled texts, team links, check-ins and backups.
// Against a dev stack: dev-db + this API started with NODE_ENV=test
// REACH_API_TOKEN=test-token. Usage: DATABASE_URL=... API_URL=... node scripts/reach-connect-test.mjs
import pg from 'pg';

const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const token = process.env.REACH_API_TOKEN ?? 'test-token';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
let failures = 0;
const check = (ok, label, detail = '') => {
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${detail ? ` ${detail}` : ''}`);
};
let ipSeq = 1;
const call = async (method, path, body, { user = 'u-admin', name = 'Admin', auth = true } = {}) => {
  const headers = { 'x-reach-user': user, 'x-reach-name': name, 'cf-connecting-ip': `10.9.0.${ipSeq++}` };
  if (body) headers['content-type'] = 'application/json';
  if (auth) headers.authorization = `Bearer ${token}`;
  const res = await fetch(`${api}${path}`, { method, headers, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  let parsed = null;
  try {
    parsed = text ? JSON.parse(text) : null;
  } catch {
    parsed = text;
  }
  return { status: res.status, body: parsed, type: res.headers.get('content-type') ?? '' };
};
const sweep = () => call('POST', '/api/reach/_sweep', {});

for (const t of ['reach_schedule_runs', 'reach_schedules', 'reach_checkins', 'reach_codes', 'reach_teams', 'reach_outbox', 'reach_inbox', 'reach_inbox_reads', 'reach_inbox_assign', 'reach_phone_status',
  'reach_registrations', 'reach_optouts']) {
  await pool.query(`delete from ${t}`);
}

// ---- Task 1: outbox ----
check((await call('GET', '/api/reach/outbox?state=open', null, { auth: false })).status === 401, 'outbox needs the token');

await pool.query(`insert into reach_optouts (e164, source) values ('+264810000009', 'stop')`);
const q = await call('POST', '/api/reach/outbox', {
  items: [
    { e164: '+264810000001', name: 'Anna', body: 'Hello Anna' },
    { e164: '+264810000002', name: 'Ben', body: 'Hello Ben' },
    { e164: '+264810000003', name: 'Cara', body: 'Hello Cara' },
    { e164: '+264810000009', name: 'Stopped', body: 'Hello' },
  ],
}, { user: 'u-sara', name: 'Sara' });
check(q.status === 200 && q.body?.queued === 3 && q.body?.skipped === 1 && q.body?.ids?.length === 3,
  'outbox drops opted-out numbers', JSON.stringify(q.body));

const open = await call('GET', '/api/reach/outbox?state=open');
check(open.status === 200 && open.body.length === 3 && open.body.every((o) => o.state === 'queued' && o.fromName === 'Sara'),
  'open queue lists who queued', JSON.stringify(open.body?.[0]));

// A STOP after queueing: Cara's text must not go out.
await pool.query(`insert into reach_optouts (e164, source) values ('+264810000003', 'stop')`);

const [c1, c2] = await Promise.all([
  call('POST', '/api/reach/outbox/claim', { limit: 1 }),
  call('POST', '/api/reach/outbox/claim', { limit: 10 }),
]);
const claimedIds = [...(c1.body ?? []), ...(c2.body ?? [])].map((i) => i.id);
check(c1.status === 200 && c2.status === 200 && claimedIds.length === 2 && new Set(claimedIds).size === 2,
  'an item is claimed once', JSON.stringify([c1.body, c2.body]));
const cara = (await pool.query(`select state from reach_outbox where e164 = '+264810000003'`)).rows[0];
check(cara?.state === 'skipped' && !claimedIds.some((id) => id === q.body.ids[2]), 'claim skips opted-out numbers', cara?.state);
const again = await call('POST', '/api/reach/outbox/claim', { limit: 10 });
check(again.status === 200 && again.body.length === 0, 'nothing is claimed twice');

const [first, second] = claimedIds;
check((await call('POST', '/api/reach/outbox/result', { id: first, state: 'sent' })).status === 204, 'result accepted');
const firstRow = (await pool.query('select state from reach_outbox where id = $1', [first])).rows[0];
check(firstRow?.state === 'sent', 'result marks sent');
check((await call('POST', '/api/reach/outbox/result', { id: first, state: 'nonsense' })).status === 400, 'result refuses unknown states');

await pool.query(`update reach_outbox set claimed_at = now() - interval '11 minutes' where id = $1`, [second]);
check((await sweep()).status === 204, 'sweep hook runs in tests');
const secondRow = (await pool.query('select state from reach_outbox where id = $1', [second])).rows[0];
check(secondRow?.state === 'unconfirmed', 'stale sending becomes unconfirmed', secondRow?.state);
// A late result for an unconfirmed text is still recorded (the phone came back).
await call('POST', '/api/reach/outbox/result', { id: second, state: 'sent' });
check((await pool.query('select state from reach_outbox where id = $1', [second])).rows[0]?.state === 'sent',
  'a late result is still kept');

const q2 = await call('POST', '/api/reach/outbox', { items: [{ e164: '+264810000004', name: 'Dan', body: 'Hi' }] });
const [dId] = q2.body.ids;
check((await call('DELETE', `/api/reach/outbox/${first}`)).status === 409, 'a sent text cannot be cancelled');
check((await call('DELETE', `/api/reach/outbox/${dId}`)).status === 204, 'a queued text can be cancelled');
check((await pool.query('select state from reach_outbox where id = $1', [dId])).rows[0]?.state === 'cancelled', 'cancel only queued');
const forAnna = await call('GET', '/api/reach/outbox/for/%2B264810000001');
check(forAnna.status === 200 && forAnna.body.length === 1 && forAnna.body[0].body === 'Hello Anna', 'texts out per number');

// ---- Task 1: phone status ----
check((await call('GET', '/api/reach/phone/status')).body === null, 'no status before the phone checks in');
const st = await call('POST', '/api/reach/phone/status', {
  battery: 84, charging: true, network: 'wifi', simReady: true, carrier: 'MTC', pending: 0, appVersion: '1.0.0+19',
});
check(st.status === 204, 'status accepted');
const got = await call('GET', '/api/reach/phone/status');
check(got.body?.battery === 84 && got.body?.network === 'wifi' && got.body?.carrier === 'MTC' && got.body?.simReady === true &&
  typeof got.body?.lastSeen === 'string' && got.body?.queued === 0, 'phone status round-trip', JSON.stringify(got.body));

// ---- Task 1: received texts ----
const stop = await call('POST', '/api/reach/inbox', { e164: '+264810000005', body: 'Stop.', receivedAt: Date.now() });
const optedOut = (await pool.query(`select source from reach_optouts where e164 = '+264810000005'`)).rows[0];
check(stop.status === 200 && stop.body?.stop === true && optedOut?.source === 'stop', 'STOP text opts out');

const vis = await call('POST', '/api/reach/inbox', { e164: '+264810000006', body: 'visitor | Anna Demo | yes', receivedAt: Date.now() });
const visReg = (await pool.query(`select * from reach_registrations where e164 = '+264810000006'`)).rows[0];
check(vis.body?.registered === true && visReg?.kind === 'visitor' && visReg?.name === 'Anna Demo' && visReg?.welcome_ok === true,
  'VISITOR text registers', JSON.stringify(vis.body));

const par = await call('POST', '/api/reach/inbox', {
  e164: '+264810000007', body: 'PARTNER | Daniel Demo | N$300 | 25 | YES', receivedAt: Date.now(),
});
const parReg = (await pool.query(`select * from reach_registrations where e164 = '+264810000007'`)).rows[0];
check(par.body?.registered === true && parReg?.kind === 'partner' && parReg?.pledge_cents === 30000 &&
  parReg?.pledge_day === 25 && parReg?.texts_ok === true && parReg?.partner_type === 'monthly', 'PARTNER text registers pledge');

const junk = await call('POST', '/api/reach/inbox', { e164: '+264810000001', body: 'Thank you pastor!', receivedAt: Date.now() - 1000 });
check(junk.status === 200 && junk.body?.stop === false && junk.body?.registered === false, 'junk text only stored');
const before = Number((await pool.query('select count(*) from reach_inbox')).rows[0].count);
const ts = Date.now() - 5000;
await call('POST', '/api/reach/inbox', { e164: '+264810000001', body: 'Same', receivedAt: ts });
await call('POST', '/api/reach/inbox', { e164: '+264810000001', body: 'Same', receivedAt: ts });
const after = Number((await pool.query('select count(*) from reach_inbox')).rows[0].count);
check(after === before + 1, 'a retried post is stored once');
check((await call('POST', '/api/reach/inbox', { e164: 'abc', body: 'x', receivedAt: Date.now() })).status === 400, 'inbox refuses bad numbers');

const inbox = await call('GET', '/api/reach/inbox', null, { user: 'u-sara' });
const annaThread = inbox.body?.find((t) => t.e164 === '+264810000001');
check(inbox.status === 200 && annaThread?.count === 2 && annaThread?.unread === 2 && annaThread?.lastBody === 'Thank you pastor!' &&
  inbox.body.length === 4, 'inbox groups by number with unread per user', JSON.stringify(annaThread));
await call('POST', '/api/reach/inbox/%2B264810000001/read', {}, { user: 'u-sara' });
const inbox2 = await call('GET', '/api/reach/inbox', null, { user: 'u-sara' });
const inboxOther = await call('GET', '/api/reach/inbox', null, { user: 'u-ben' });
check(inbox2.body.find((t) => t.e164 === '+264810000001')?.unread === 0 &&
  inboxOther.body.find((t) => t.e164 === '+264810000001')?.unread === 2, 'read state is per user');
const thread = await call('GET', '/api/reach/inbox/%2B264810000001');
check(thread.status === 200 && thread.body.length === 2 && typeof thread.body[0].receivedAt === 'string', 'thread lists messages');

check((await call('POST', '/api/reach/inbox/%2B264810000001/assign', { userId: 'u-ben', userName: 'Ben' })).status === 204, 'assign accepted');
const inbox3 = await call('GET', '/api/reach/inbox');
const assigned = inbox3.body.find((t) => t.e164 === '+264810000001');
check(assigned?.assignedTo === 'u-ben' && assigned?.assignedName === 'Ben', 'assign round-trip');
await call('POST', '/api/reach/inbox/%2B264810000001/assign', { userId: null });
check((await call('GET', '/api/reach/inbox')).body.find((t) => t.e164 === '+264810000001')?.assignedTo === null, 'unassign');

const reply = await call('POST', '/api/reach/outbox', { items: [{ e164: '+264810000001', name: 'Anna', body: 'Bless you' }], replyTo: '+264810000001' });
check(reply.body?.queued === 1, 'a reply queues through the church phone');

// ---- Task 2: scheduled texts ----
const tz = 'Africa/Windhoek';
const localToday = new Date().toLocaleDateString('en-CA', { timeZone: tz });
const weekday = new Date(`${localToday}T12:00:00Z`).getUTCDay();
await pool.query('delete from reach_outbox');
await pool.query(`insert into reach_registrations (kind, name, e164, welcome_ok) values
  ('visitor', 'No Consent', '+264810000011', false),
  ('visitor', 'Opted Visitor', '+264810000012', true)`);
await pool.query(`insert into reach_optouts (e164, source) values ('+264810000012', 'stop') on conflict do nothing`);

const badSched = await call('POST', '/api/reach/schedules', { name: 'x', time: '25:00', audience: 'visitors', body: 'Hi' });
check(badSched.status === 400, 'schedule refuses a bad time');
const vs = await call('POST', '/api/reach/schedules', {
  name: 'Sunday invite', weekday, date: null, time: '00:00', audience: 'visitors', recipients: [],
  body: 'Hi {name}, see you Sunday. Reply STOP to opt out.', active: true,
});
check(vs.status === 200 && typeof vs.body?.id === 'string', 'schedule saved', JSON.stringify(vs.body));
const preview = await call('GET', `/api/reach/schedules/${vs.body.id}/preview`);
check(preview.body?.count === 1, 'visitors audience uses consent and opt-outs', JSON.stringify(preview.body));
// Saved today after its time: it must not fire until the next occurrence.
await sweep();
check(Number((await pool.query('select count(*) from reach_outbox where schedule_id = $1', [vs.body.id])).rows[0].count) === 0,
  'a schedule saved after today\'s time waits for the next one');
await pool.query(`update reach_schedules set created_at = now() - interval '8 days' where id = $1`, [vs.body.id]);
await sweep();
await sweep();
const fired = (await pool.query('select e164, body from reach_outbox where schedule_id = $1', [vs.body.id])).rows;
check(fired.length === 1 && fired[0].e164 === '+264810000006' && fired[0].body.startsWith('Hi Anna,'),
  'schedule expands once per occurrence', JSON.stringify(fired));

const ls = await call('POST', '/api/reach/schedules', {
  name: 'Partners', weekday: null, date: localToday, time: '00:00', audience: 'list',
  recipients: [{ e164: '+264810000007', name: 'Daniel Demo' }, { e164: '+264810000012', name: 'Opted' }],
  body: 'Thank you {name}', active: true,
});
await pool.query(`update reach_schedules set created_at = now() - interval '1 day' where id = $1`, [ls.body.id]);
check((await call('GET', `/api/reach/schedules/${ls.body.id}/preview`)).body?.count === 1, 'list preview leaves out opt-outs');
await sweep();
const lf = (await pool.query('select body from reach_outbox where schedule_id = $1', [ls.body.id])).rows;
check(lf.length === 1 && lf[0].body === 'Thank you Daniel\nReply STOP to opt out.', 'list audience sends to the snapshot, with the opt-out line', JSON.stringify(lf));
check(fired[0].body.split('STOP').length === 2, 'a body that already says STOP gets no second line', fired[0].body);
const list = await call('GET', '/api/reach/schedules');
check(list.status === 200 && list.body.length === 2 && list.body.some((x) => x.lastRun === localToday), 'schedules list shows the last run');
check((await call('PUT', `/api/reach/schedules/${ls.body.id}`, { ...ls.body, name: 'Partners renamed', weekday: null, date: localToday,
  time: '09:30', audience: 'list', recipients: [], body: 'Hi', active: false })).status === 204, 'schedule updated');
check((await call('DELETE', `/api/reach/schedules/${ls.body.id}`)).status === 204 &&
  (await call('GET', '/api/reach/schedules')).body.length === 1, 'schedule deleted');

// ---- Task 2: teams ----
check((await call('POST', '/api/reach/teams', { code: 'North Team!', name: 'North' })).status === 400, 'team code must be simple');
check((await call('POST', '/api/reach/teams', { code: 'north', name: 'North team' })).status === 204, 'team saved');
const page = await call('GET', '/welcome?team=north');
check(String(page.body).includes('name="team"'), 'welcome page carries team');
const tReg = await call('POST', '/api/welcome', { kind: 'visitor', name: 'Team Joiner', phone: '0810000021', welcomeOk: true, team: 'north' });
const tReg2 = await call('POST', '/api/welcome', { kind: 'visitor', name: 'Team Two', phone: '0810000022', team: 'north' });
const tReg3 = await call('POST', '/api/welcome', { kind: 'visitor', name: 'No Team', phone: '0810000023', team: 'nosuch' });
const teamRows = (await pool.query(`select e164, team from reach_registrations where e164 in ('+264810000021','+264810000022','+264810000023') order by e164`)).rows;
check(tReg.status === 201 && teamRows[0]?.team === 'north' && teamRows[1]?.team === 'north' && teamRows[2]?.team === null,
  'team registration counted', JSON.stringify(teamRows));
check(typeof tReg.body?.checkinCode === 'string' && /^[A-HJ-NP-Z2-9]{6}$/.test(tReg.body.checkinCode), 'registration gets a check-in code', JSON.stringify(tReg.body));
check(String(page.body).includes('check-in code'), 'welcome page shows the check-in code');

// ---- Task 2: codes and check-ins ----
const code1 = await call('POST', '/api/reach/codes', { e164: '0810000021', name: 'Team Joiner' });
check(code1.body?.code === tReg.body.checkinCode, 'code is stable per number');
const code2 = await call('POST', '/api/reach/codes', { e164: '+264810000031', name: 'Walk In' });
check(/^[A-HJ-NP-Z2-9]{6}$/.test(code2.body?.code ?? '') && code2.body.code !== code1.body.code, 'new number gets a new code');
const svg = await call('GET', `/checkin/${code1.body.code}.svg`, null, { auth: false });
check(svg.status === 200 && svg.type.includes('image/svg+xml') && String(svg.body).includes('<svg'), 'checkin svg is served');
check((await call('GET', '/checkin/NOPE00.svg', null, { auth: false })).status === 404, 'unknown code has no svg');

check((await call('GET', '/api/reach/checkins/today')).body?.count === 0, 'no check-ins yet');
const ci1 = await call('POST', '/api/reach/checkins', { code: `AWAKEN:${code1.body.code}` }, { user: 'u-ben', name: 'Ben' });
check(ci1.status === 200 && ci1.body?.status === 'checked_in' && ci1.body?.name === 'Team Joiner' && ci1.body?.count === 1,
  'checkin by code from registration', JSON.stringify(ci1.body));
const ci2 = await call('POST', '/api/reach/checkins', { code: code1.body.code });
check(ci2.body?.status === 'repeat' && ci2.body?.at === ci1.body.at && ci2.body?.count === 1, 'check-in counts unique, flags repeat');
const ci3 = await call('POST', '/api/reach/checkins', { e164: '0810000099' });
check(ci3.body?.status === 'checked_in' && ci3.body?.name === 'Visitor 099' && ci3.body?.count === 2, 'manual check-in by number');
check((await call('POST', '/api/reach/checkins', { code: 'ZZZZZZ' })).status === 404, 'unknown code is refused');
const today = await call('GET', '/api/reach/checkins/today');
check(today.body?.count === 2 && today.body?.last?.name === 'Visitor 099', 'today summary', JSON.stringify(today.body));
check((await call('GET', `/api/reach/checkins/summary?date=${localToday}`)).body?.count === 2, 'summary by date');
const ls2 = await call('GET', '/api/reach/attendance/last-sunday');
check(ls2.status === 200 && /^\d{4}-\d{2}-\d{2}$/.test(ls2.body?.date) && new Date(`${ls2.body.date}T12:00:00Z`).getUTCDay() === 0,
  'last sunday is a sunday', JSON.stringify(ls2.body));

const perf = await call('GET', `/api/reach/teams/performance?from=${localToday}&to=${localToday}`);
const north = perf.body?.teams?.find((t) => t.code === 'north');
check(perf.body?.total === 2 && north?.joined === 2 && north?.visited === 1, 'visited needs a check-in', JSON.stringify(perf.body));
check((await call('DELETE', '/api/reach/teams/north')).status === 204 && (await call('GET', '/api/reach/teams')).body.length === 0, 'team removed');

// ---- Task 2: backups ----
const { execFileSync } = await import('node:child_process');
let selftest = '';
try {
  selftest = execFileSync(process.execPath, ['--import', 'tsx', 'scripts/backup-selftest.ts'], { encoding: 'utf8' });
} catch (e) {
  selftest = String(e.stdout ?? e.message);
}
check(selftest.includes('backup encryption ok'), 'backup encryption round-trip', selftest.trim().split('\n').pop());
const b0 = await call('GET', '/api/reach/backup');
check(b0.status === 200 && b0.body?.protection === 'Encrypted' && b0.body?.frequency === 'Daily' && 'lastAt' in b0.body,
  'backup status', JSON.stringify(b0.body));
if (process.env.PG_DUMP_PATH && process.env.PSQL_PATH) {
  const run = await call('POST', '/api/reach/backup');
  check(run.status === 200 && run.body?.sizeBytes > 0, 'backup now', JSON.stringify(run.body));
  const test = await call('POST', '/api/reach/backup/test');
  check(test.body?.ok === true && test.body.tables.every((t) => t.live === t.restored), 'backup round-trip', JSON.stringify(test.body));
} else {
  console.log('note: PG_DUMP_PATH/PSQL_PATH not set, the real dump and restore were not run here');
}


console.log(failures ? `\n${failures} failed` : '\nall passed');
await pool.end();
process.exit(failures ? 1 : 0);
