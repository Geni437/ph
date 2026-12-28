// Prayer Watch: watch live state and the office's per-slot status.
import { writeFileSync } from 'node:fs';
import pg from 'pg';
import { check, done, get, token } from './pw-test-lib.mjs';

const W = '22222222-2222-2222-2222-222222222222';
const admin = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const member = '11111111-1111-1111-1111-111111111111';
const at = (min) => new Date(Date.now() + min * 60000).toISOString();
const slots = [
  { id: '33333333-0000-0000-0000-000000000000', watchId: W, startsAt: at(-186), endsAt: at(-126), memberId: member, memberName: 'Martha Amutenya' },
  { id: '33333333-0000-0000-0000-000000000001', watchId: W, startsAt: at(-126), endsAt: at(-66), memberId: member, memberName: 'Martha Amutenya' },
  { id: '33333333-0000-0000-0000-000000000002', watchId: W, startsAt: at(-6), endsAt: at(54), memberId: member, memberName: 'Ndapewa Shikongo' },
  { id: '33333333-0000-0000-0000-000000000003', watchId: W, startsAt: at(54), endsAt: at(114), memberId: null, memberName: null },
];
writeFileSync(process.env.PW_TEST_FIXTURE ?? 'scripts/pw-fixture.json', JSON.stringify({ slots }));
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
await pool.query(
  `insert into pw_sessions (watch_id, slot_id, member_id, started_at, ended_at, end_reason) values ($1, $2, $3, $4, $5, 'handover')`,
  [W, slots[1].id, member, at(-126), at(-66)],
);
// Left open by an API restart: nobody is live in it any more.
await pool.query(`insert into pw_sessions (watch_id, slot_id, member_id, started_at) values ($1, $2, $3, $4)`, [W, slots[0].id, member, at(-186)]);
await pool.end();

let r = await get(`/api/pw/watch/${W}/status`, token(admin));
check(r.status === 200, 'admin gets status', String(r.status));
check(JSON.stringify(r.body?.slots?.map((s) => s.state)) === JSON.stringify(['dropped', 'done', 'not_started', 'upcoming']),
  'states: stale open row is dropped, then done, not started, upcoming', JSON.stringify(r.body));
r = await get(`/api/pw/watch/${W}/status`, token(member));
check(r.status === 403, 'member is refused status', String(r.status));
r = await get(`/api/pw/watch/${W}/live`, token(member));
check(r.status === 200 && r.body?.live === false, 'nobody live yet', JSON.stringify(r.body));
check(r.body?.hlsUrl === `https://hls.test/hls/live/pw-${W}/index.m3u8`, 'hls url per watch', r.body?.hlsUrl);
done();
