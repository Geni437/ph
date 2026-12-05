// The PC's clock can jump by hours while the station runs: after a long power
// cut the clock comes back hours behind (flat CMOS battery) and Windows time
// sync then corrects it, on the media server +4 h 33 min a few minutes after
// boot. The station's timing must not follow the jump: going forward it would
// skip its timeline ahead by hours and the sink, which paces its output in
// real time, would then hold the stream back by as much (dead air).
// Needs media-relay running (RTMP on 1935, no publish secret); builds on
// dist/. Usage:  node scripts/clock-jump-test.mjs
process.env.DATABASE_URL ??= 'postgres://unused';
process.env.MEDIA_STORAGE_DIR ??= '.';
const { Channel } = await import('../dist/channel.js');

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const silence = (seconds) => ({ label: 'silence', live: false, seekSeconds: 0, maxSeconds: seconds });
let failures = 0;
const check = (ok, label) => {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}`);
  if (!ok) failures++;
};
const realNow = Date.now;
let shiftMs = 0;
Date.now = () => realNow() + shiftMs;

const channel = new Channel();
channel.start();
await channel.waitUntilConnected();
await channel.play(silence(8));

for (const [label, shift] of [['forward 4 h 33 min', 16415_000], ['back again', 0]]) {
  shiftMs = shift; // Windows time sync corrects the clock
  const sentBefore = channel.sentSeconds;
  // What's played next is dated (now playing, "started at") by the corrected clock.
  const airsAt = channel.airTime().getTime() - Date.now();
  const playing = channel.play(silence(12));
  await sleep(10000);
  const sent = channel.sentSeconds - sentBefore;
  check(sent > 8, `clock ${label}: the station keeps sending (${sent.toFixed(1)} s in 10 s)`);
  check(channel.lagSeconds < 1, `and stays on time: lag ${channel.lagSeconds.toFixed(2)} s`);
  check(Math.abs(airsAt) < 5000, // the feeders run a few seconds ahead
    `and dates what it plays by the corrected clock (${(airsAt / 1000).toFixed(1)} s off)`);
  // Held-back output would keep this segment going for hours.
  const ended = await Promise.race([playing.then(() => true), sleep(15000).then(() => false)]);
  check(ended, 'and the segment ends on time');
  if (!ended) break;
}
process.exit(failures ? 1 : 0);
