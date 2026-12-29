// Academy live classes: teacher start, hands, one speaker, speaker audio to
// the teacher, member leaving frees the slot, teacher-gone grace, end.
import { writeFileSync } from 'node:fs';
import WebSocket from 'ws';
import { api, check, done, get, token } from './pw-test-lib.mjs';

const K = '77777777-0000-0000-0000-00000000000a';
const E = '77777777-0000-0000-0000-00000000000e';
const admin = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const ann = '11111111-1111-1111-1111-111111111111';
const ben = '55555555-5555-5555-5555-555555555555';
writeFileSync(process.env.PW_TEST_FIXTURE, JSON.stringify({
  slots: [],
  names: { [ann]: 'Ann Shilongo', [ben]: 'Ben Iipinge' },
  classes: [
    { id: K, title: 'Day 3 class', status: 'scheduled', starts_at: new Date().toISOString(), minutes: 60 },
    { id: E, title: 'Day 1 class', status: 'ended', starts_at: new Date().toISOString(), minutes: 60 },
  ],
}));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const wsUrl = (role, user, id = K) => `${api.replace('http', 'ws')}/api/pw/class/${id}?role=${role}&access_token=${token(user)}`;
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
const send = (c, o) => c.ws.send(JSON.stringify(o));

// Who may connect.
check((await open(wsUrl('teacher', ann))).status === 403, 'a member cannot be the teacher');
check((await open(`${api.replace('http', 'ws')}/api/pw/class/${K}?role=member`)).status === 401, 'no sign-in, no class');
check((await open(wsUrl('member', ann, '77777777-0000-0000-0000-0000000000ff'))).status === 404, 'unknown class');

let st = await get(`/api/pw/class/${K}/live`, token(ann));
check(st.status === 200 && st.body.live === false && st.body.hlsUrl === null, 'not live before the teacher starts', JSON.stringify(st.body));

const t = await open(wsUrl('teacher', admin));
send(t, { type: 'start' });
await sleep(150);
st = await get(`/api/pw/class/${K}/live`, token(ann));
check(st.body.live === true, 'live once the teacher starts');
check(st.body.hlsUrl === 'https://hls.test/hls/live/class-777777770000/index.m3u8', 'class HLS address', st.body.hlsUrl);
check((await get(`/api/pw/class/${K}/live`)).status === 401, 'the live state needs a sign-in');

const a = await open(wsUrl('member', ann));
const b = await open(wsUrl('member', ben));
await sleep(150);
check(last(t, 'state')?.attendees === 2, 'teacher sees two here', JSON.stringify(last(t, 'state')));
check(last(t, 'state')?.names?.includes('Ann Shilongo'), 'teacher sees names from profiles');

send(a, { type: 'raise' });
send(b, { type: 'raise' });
await sleep(150);
check(last(t, 'state')?.hands?.length === 2, 'two hands up');
check(last(a, 'state')?.raised === true, 'Ann sees her hand up');

// Ann's audio before she is accepted goes nowhere.
a.ws.send(frame());
await sleep(100);
check(t.bins.length === 0, 'no audio before being accepted');

send(t, { type: 'accept', userId: ann });
await sleep(150);
check(last(a, 'speaking')?.on === true, 'Ann is told she is speaking');
check(last(t, 'state')?.speakerId === ann && last(t, 'state')?.hands?.length === 1, 'Ann speaks; her hand is down');
for (let i = 0; i < 5; i++) { a.ws.send(frame()); await sleep(20); }
await sleep(100);
check(t.bins.length === 5 && t.bins[0].length === 640, 'the speaker reaches the teacher', String(t.bins.length));
b.ws.send(frame());
await sleep(100);
check(t.bins.length === 5, 'a non-speaker is not heard');

send(t, { type: 'accept', userId: ben });
await sleep(150);
check(last(a, 'speaking')?.on === false && last(b, 'speaking')?.on === true, 'one speaker at a time');

b.ws.close();
await sleep(200);
check(last(t, 'state')?.speakerId === null && last(t, 'state')?.attendees === 1, 'a speaker leaving frees the slot');

// Teacher drops: the class stays for the grace time, a reconnect keeps it.
t.ws.close();
await sleep(300);
check((await get(`/api/pw/class/${K}/live`, token(ann))).body.live === true, 'still live right after the teacher drops');
const t2 = await open(wsUrl('teacher', admin));
await sleep(1500);
check((await get(`/api/pw/class/${K}/live`, token(ann))).body.live === true, 'a reconnect inside the grace keeps it live');
t2.ws.close();
await sleep(1500);
check((await get(`/api/pw/class/${K}/live`, token(ann))).body.live === false, 'ends after the grace without the teacher');
check(last(a, 'ended') !== undefined, 'members are told the class ended');

// An ended class stays ended: whoever connects is told so, and start does nothing.
const late = await open(wsUrl('member', ann, E));
await sleep(150);
check(last(late, 'ended') !== undefined, 'a member reaching an ended class is told it ended');
const back = await open(wsUrl('teacher', admin, E));
await sleep(150);
check(last(back, 'ended') !== undefined, 'a teacher reaching an ended class is told it ended');
if (back.ws.readyState === WebSocket.OPEN) send(back, { type: 'start' });
await sleep(150);
check((await get(`/api/pw/class/${E}/live`, token(ann))).body.live === false, 'an ended class cannot be started again');
done();
