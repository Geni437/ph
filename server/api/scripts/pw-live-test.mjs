// Prayer Watch live engine: pray, listen, amen, ask/admit, reconnect, replace, drop.
import { writeFileSync } from 'node:fs';
import pg from 'pg';
import WebSocket from 'ws';
import { api, check, done, get, token } from './pw-test-lib.mjs';

const W = '44444444-4444-4444-4444-444444444444';
const member = '11111111-1111-1111-1111-111111111111';
const other = '55555555-5555-5555-5555-555555555555';
const SLOT = '66666666-0000-0000-0000-000000000001';
const at = (min) => new Date(Date.now() + min * 60000).toISOString();
writeFileSync(process.env.PW_TEST_FIXTURE, JSON.stringify({ slots: [
  { id: SLOT, watchId: W, startsAt: at(-1), endsAt: at(59), memberId: member, memberName: 'Ndapewa Shikongo' },
  { id: '66666666-0000-0000-0000-000000000002', watchId: W, startsAt: at(59), endsAt: at(119), memberId: other, memberName: 'Johannes Nghipandulwa' },
], names: { [other]: 'Selma Amupolo' } }));
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const wsUrl = (slot, role, user, extra = '') => `${api.replace('http', 'ws')}/api/pw/live/${slot}?role=${role}&access_token=${token(user)}${extra}`;

function open(url) {
  return new Promise((resolve) => {
    const ws = new WebSocket(url);
    const c = { ws, events: [], bins: [], status: 0 };
    ws.on('message', (data, isBinary) => (isBinary ? c.bins.push(data) : c.events.push(JSON.parse(data.toString()))));
    ws.on('open', () => resolve(c));
    ws.on('unexpected-response', (_req, res) => { c.status = res.statusCode; resolve(c); });
    ws.on('error', () => resolve(c));
  });
}
const last = (c, type) => [...c.events].reverse().find((e) => e.type === type);
const frame = (v = 1000) => Buffer.from(new Int16Array(320).fill(v).buffer);
const pump = async (c, n, ms = 20) => { for (let i = 0; i < n; i++) { c.ws.send(frame()); await sleep(ms); } };

// mixFrames, imported straight from the source through tsx
const { mixFrames } = await import('../src/pw/mix.ts');
const m = mixFrames(new Int16Array(320).fill(30000), new Int16Array(320).fill(10000));
check(m[0] === 32767, 'mix clips at the top', String(m[0]));
check(mixFrames(new Int16Array(320).fill(5), null)[0] === 5, 'mix treats null as silence');

// The mixer is paced against a clock, not by counting timer ticks.
const { createPacer } = await import('../src/pw/pace.ts');
const pacer = createPacer(0);
check(pacer.due(20) === 1 && pacer.due(100) === 4 && pacer.due(100) === 0, 'pacer catches up on late ticks');
check(pacer.due(5100) === 10 && pacer.due(5120) === 1, 'pacer caps a long stall and resyncs');

// A publisher that dies is started again until it is stopped.
const { supervise } = await import('../src/pw/publisher.ts');
let starts = 0; let exitOf = null;
const sup = supervise((onExit) => { starts++; exitOf = onExit; return { write: () => {}, stop: () => {} }; }, 50);
exitOf();
await sleep(120);
check(starts === 2, 'a dead publisher is restarted', String(starts));
sup.stop();
exitOf();
await sleep(120);
check(starts === 2, 'a stopped publisher stays stopped', String(starts));

const intruder = await open(wsUrl(SLOT, 'pray', other));
check(intruder.status === 403, 'someone else cannot pray in this slot', String(intruder.status));
const bad = await open(`${api.replace('http', 'ws')}/api/pw/live/${SLOT}?role=listen&access_token=junk`);
check(bad.status === 401, 'bad token refused before upgrade', String(bad.status));
check((await get('/health')).status === 200, 'api healthy after refusals');

const pray = await open(wsUrl(SLOT, 'pray', member));
const listen = await open(wsUrl(SLOT, 'listen', other, '&name=Pastor%20X'));
await pump(pray, 10);
await sleep(100);
check(last(listen, 'state')?.live === true && last(listen, 'state')?.listeners === 1, 'listener sees live with 1 listening', JSON.stringify(last(listen, 'state')));
for (let i = 0; i < 5; i++) listen.ws.send(JSON.stringify({ type: 'amen' }));
await sleep(150);
check(last(pray, 'state')?.amens === 1, 'pray sees one amen from a burst of five', String(last(pray, 'state')?.amens));
listen.ws.send(JSON.stringify({ type: 'ask' }));
listen.ws.send(JSON.stringify({ type: 'ask' }));
await sleep(150);
check(last(pray, 'ask')?.userId === other && last(pray, 'ask')?.name === 'Selma Amupolo', 'pray gets the ask with the real name', JSON.stringify(last(pray, 'ask')));
check(pray.events.filter((e) => e.type === 'ask').length === 1, 'a repeated ask is not re-sent');
pray.ws.send(JSON.stringify({ type: 'admit', userId: other }));
await sleep(150);
check(!!last(listen, 'admitted'), 'listener is admitted');
await pump(listen, 3);
await pump(pray, 3);
await sleep(150);
check(pray.bins.length >= 3, 'joiner audio reaches the person praying', String(pray.bins.length));
check(listen.bins.length >= 1, 'praying audio reaches the joiner', String(listen.bins.length));
const live = await get(`/api/pw/watch/${W}/live`, token(other));
check(live.body?.live === true && live.body?.memberName === 'Ndapewa Shikongo', 'live route reports the session');

const rowsBefore = (await pool.query('select id from pw_sessions where slot_id = $1', [SLOT])).rows;
pray.ws.close();
await sleep(300);
const pray2 = await open(wsUrl(SLOT, 'pray', member));
await pump(pray2, 5);
await sleep(100);
const rowsAfter = (await pool.query('select id, ended_at from pw_sessions where slot_id = $1', [SLOT])).rows;
check(rowsBefore.length === 1 && rowsAfter.length === 1 && rowsAfter[0].id === rowsBefore[0].id && !rowsAfter[0].ended_at,
  'reconnect resumes the same session', JSON.stringify(rowsAfter));

const pray3 = await open(wsUrl(SLOT, 'pray', member));
await sleep(150);
check(!!last(pray2, 'replaced'), 'a newer device replaces the older one');
await pump(pray3, 3);
await sleep(1900); // PW_DROP_MS is 1500 in the test runner
check(last(listen, 'ended')?.reason === 'dropped', 'silence ends the session as dropped', JSON.stringify(last(listen, 'ended')));
const row = (await pool.query('select end_reason, amen_count, peak_listeners from pw_sessions where slot_id = $1', [SLOT])).rows[0];
check(row?.end_reason === 'dropped' && row.amen_count === 1 && row.peak_listeners >= 1, 'session row closed with counts', JSON.stringify(row));
// A failed slot lookup is "try again", not "no such hour".
writeFileSync(process.env.PW_TEST_FIXTURE, JSON.stringify({ fail: true }));
const flaky = await open(wsUrl(SLOT, 'listen', other));
check(flaky.status === 503, 'lookup failure refuses with 503', String(flaky.status));
for (const c of [listen, pray3, intruder, bad, flaky]) c.ws.close();
await pool.end();
done();
