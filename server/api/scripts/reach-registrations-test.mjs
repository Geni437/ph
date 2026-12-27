// Awaken Reach registrations (the QR welcome page) and the Reach endpoints,
// against a dev stack: dev-db + this API started with
// WELCOME_RATE_LIMIT=3 REACH_API_TOKEN=test-token.
// Usage: DATABASE_URL=... node scripts/reach-registrations-test.mjs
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
const call = async (method, path, body, { auth = false, ip } = {}) => {
  const headers = {};
  if (body) headers['content-type'] = 'application/json';
  if (auth) headers.authorization = `Bearer ${token}`;
  headers['cf-connecting-ip'] = ip ?? `10.0.0.${ipSeq++}`;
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
const rows = async (e164) =>
  (await pool.query('select * from reach_registrations where e164 = $1 order by created_at', [e164])).rows;

await pool.query('delete from reach_registrations');
await pool.query('delete from reach_texts_sent');
await pool.query('delete from reach_optouts');

// ---- Task 1: the public page and registration ----
const page = await call('GET', '/welcome');
check(
  page.status === 200 && page.type.includes('text/html') &&
    ['Welcome to Awaken City Church', 'Visitor', 'Monthly partner'].every((s) => String(page.body).includes(s)),
  'page served',
);

for (const phone of ['0811234567', '811234567', '+264 81 123 4567', '264811234567']) {
  const r = await call('POST', '/api/welcome', { kind: 'visitor', name: 'Anna Demo', phone });
  check(r.status === 201, `accepts ${phone}`, JSON.stringify(r.body));
}
const anna = await rows('+264811234567');
check(anna.length === 1, 'normalises Namibian numbers', `rows=${anna.length}`);

const junk = await call('POST', '/api/welcome', { kind: 'visitor', name: 'X', phone: '12' });
check(junk.status === 400 && /phone/i.test(junk.body?.error ?? ''), 'refuses junk numbers');
check((await call('POST', '/api/welcome', { kind: 'visitor', name: '   ', phone: '0812223333' })).status === 400, 'refuses a blank name');

const v = await call('POST', '/api/welcome', {
  kind: 'visitor', name: 'Selma Visitor', phone: '0813330001', welcomeOk: true, inviteOk: true, birthDay: 2, birthMonth: 1,
});
const [selma] = await rows('+264813330001');
check(v.status === 201 && v.body.firstName === 'Selma' && selma?.kind === 'visitor' && selma.welcome_ok && selma.invite_ok,
  'visitor saved with both boxes');

await call('POST', '/api/welcome', {
  kind: 'partner', name: 'Daniel Demo', phone: '0813330002', partnerType: 'monthly', pledgeCents: 30000, pledgeDay: 25, textsOk: true,
});
const [daniel] = await rows('+264813330002');
check(daniel?.kind === 'partner' && daniel.partner_type === 'monthly' && daniel.pledge_cents === 30000 &&
  daniel.pledge_day === 25 && daniel.texts_ok === true, 'partner monthly saved');

await call('POST', '/api/welcome', {
  kind: 'partner', name: 'Once Giver', phone: '0813330003', partnerType: 'once', pledgeCents: 50000, pledgeDay: 25,
});
const [once] = await rows('+264813330003');
check(once?.partner_type === 'once' && once.pledge_day === null, 'pledge day only for monthly');

const first = await call('POST', '/api/welcome', { kind: 'visitor', name: 'Joel', phone: '0813330004' });
const again = await call('POST', '/api/welcome', { kind: 'visitor', name: 'Joel Demo', phone: '0813330004' });
const joel = await rows('+264813330004');
check(joel.length === 1 && joel[0].name === 'Joel Demo' && first.body?.id === again.body?.id, 'resubmit within 24h updates');

const bot = await call('POST', '/api/welcome', { kind: 'visitor', name: 'Bot', phone: '0813330005', website: 'x' });
check(bot.status === 201 && (await rows('+264813330005')).length === 0, 'honeypot drops silently');

// ---- Task 2: the Reach endpoints ----
if (process.env.SKIP_REACH !== '1') {
  check((await call('GET', '/api/reach/registrations?pending=1')).status === 401, 'pending needs the token');
  const pending = await call('GET', '/api/reach/registrations?pending=1', null, { auth: true });
  check(pending.status === 200 && pending.body.length === 5 && pending.body[0].e164 === '+264811234567' &&
    pending.body.every((r, i, a) => i === 0 || a[i - 1].createdAt <= r.createdAt), 'pending lists unimported, oldest first');
  const sel = pending.body.find((r) => r.e164 === '+264813330001');
  check(sel && sel.kind === 'visitor' && sel.welcomeOk === true && sel.birthMonth === 1 && sel.birthDay === 2, 'pending carries the fields');
  const dan = pending.body.find((r) => r.e164 === '+264813330002');
  check(dan && dan.partnerType === 'monthly' && dan.pledgeCents === 30000 && dan.pledgeDay === 25 && dan.textsOk === true,
    'pending carries the pledge');

  const imp1 = await call('POST', `/api/reach/registrations/${sel.id}/imported`, null, { auth: true });
  const imp2 = await call('POST', `/api/reach/registrations/${sel.id}/imported`, null, { auth: true });
  const after = await call('GET', '/api/reach/registrations?pending=1', null, { auth: true });
  check(imp1.status === 204 && imp2.status === 204 && !after.body.some((r) => r.id === sel.id),
    'imported hides it from pending, twice is fine');

  const today = new Date().toLocaleDateString('en-CA', { timeZone: 'Africa/Windhoek' });
  const due = await call('GET', `/api/reach/texts?date=${today}`, null, { auth: true });
  const wKey = 'welcome_visitor:+264813330001';
  check(due.status === 200 && due.body.some((t) => t.key === wKey && t.kind === 'welcome_visitor' && t.name === 'Selma Visitor'),
    'welcome due');
  check(due.body.some((t) => t.key === 'welcome_partner:+264813330002' && t.kind === 'welcome_partner'), 'partner welcome due');
  const claim1 = await call('POST', '/api/reach/texts/sent', { keys: [wKey] }, { auth: true });
  const claim2 = await call('POST', '/api/reach/texts/sent', { keys: [wKey] }, { auth: true });
  check(claim1.status === 200 && claim1.body.claimed.includes(wKey) && claim2.body.claimed.length === 0,
    'a key is claimed by one sender only', JSON.stringify([claim1.body, claim2.body]));
  const due2 = await call('GET', `/api/reach/texts?date=${today}`, null, { auth: true });
  check(!due2.body.some((t) => t.key === wKey), 'welcome due once');

  await call('DELETE', `/api/reach/texts/sent/${encodeURIComponent(wKey)}`, null, { auth: true });
  const due3 = await call('GET', `/api/reach/texts?date=${today}`, null, { auth: true });
  check(due3.body.some((t) => t.key === wKey), 'failed send frees the key');

  // Selma comes back next week: a new row (past the 24 h window), no second welcome.
  await call('POST', '/api/reach/texts/sent', { keys: [wKey] }, { auth: true });
  await pool.query(
    `insert into reach_registrations (kind, name, e164, welcome_ok, invite_ok, texts_ok, created_at)
     values ('visitor', 'Selma Visitor', '+264813330001', true, true, false, now() - interval '1 minute')`);
  const back = await call('GET', `/api/reach/texts?date=${today}`, null, { auth: true });
  check(!back.body.some((t) => t.kind === 'welcome_visitor' && t.e164 === '+264813330001'),
    'coming back next week gets no second welcome');
  await pool.query(`delete from reach_registrations where e164 = '+264813330001' and id <> $1`, [sel.id]);

  await pool.query(`update reach_registrations set created_at = now() - interval '4 days' where id = $1`, [daniel.id]);
  const due4 = await call('GET', `/api/reach/texts?date=${today}`, null, { auth: true });
  check(!due4.body.some((t) => t.key === 'welcome_partner:+264813330002'), 'stale welcome is not due');

  // Invitations: Selma registered "now"; pretend the dates around a Saturday.
  await pool.query(`update reach_registrations set created_at = '2026-12-27T09:00:00+02' where id = $1`, [sel.id]);
  const sat = await call('GET', '/api/reach/texts?date=2027-01-02', null, { auth: true });
  const sun = await call('GET', '/api/reach/texts?date=2027-01-03', null, { auth: true });
  check(sat.body.some((t) => t.key === `invite:${sel.id}:2027-01-02` && t.kind === 'invite') &&
    !sun.body.some((t) => t.kind === 'invite'), 'invite only on Saturday');
  const late = await call('GET', '/api/reach/texts?date=2027-01-30', null, { auth: true });
  check(!late.body.some((t) => t.kind === 'invite' && t.e164 === '+264813330001'), 'invite stops after 4 weeks');

  // Birthdays: Selma (visitor) on 2 Jan; Daniel is a partner, never here.
  await pool.query(`update reach_registrations set birth_month = 1, birth_day = 2 where id = $1`, [daniel.id]);
  const bday = await call('GET', '/api/reach/texts?date=2027-01-02', null, { auth: true });
  check(bday.body.some((t) => t.key === 'birthday:+264813330001:2027' && t.kind === 'birthday') &&
    !bday.body.some((t) => t.kind === 'birthday' && t.e164 === '+264813330002'), 'visitor birthday due, partner birthday not');

  check((await call('POST', '/api/reach/optouts', { e164s: ['+264813330001'], source: 'stop' }, { auth: true })).status === 204,
    'opt-out accepted');
  const opted = await call('GET', '/api/reach/texts?date=2027-01-02', null, { auth: true });
  const list = await call('GET', '/api/reach/optouts', null, { auth: true });
  check(!opted.body.some((t) => t.e164 === '+264813330001') && list.body.includes('+264813330001'),
    'opted-out number gets nothing');
}

// ---- last: the rate limit (WELCOME_RATE_LIMIT=3), one IP ----
const statuses = [];
for (let i = 0; i < 3; i++) {
  await call('POST', '/api/welcome', { kind: 'visitor', name: `Typo ${i}`, phone: '12' }, { ip: '10.9.9.9' });
}
for (let i = 0; i < 4; i++) {
  statuses.push((await call('POST', '/api/welcome', { kind: 'visitor', name: `Rate ${i}`, phone: `081444000${i}` }, { ip: '10.9.9.9' })).status);
}
check(statuses.slice(0, 3).every((s) => s === 201) && statuses[3] === 429, 'rate limit counts only valid registrations', statuses.join(','));

await pool.end();
console.log(failures ? `\n${failures} FAILED` : '\nall passed');
process.exit(failures ? 1 : 0);
