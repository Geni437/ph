// Windows time sync can move the PC's clock by hours while the channel runs
// (after a long power cut with a flat CMOS battery: +4 h 33 min on the media
// server). The channel picks programmes by airTime(), so that must follow the
// corrected clock at once, not stay hours behind until a restart.
// Needs media-relay running (RTMP on 1935, no publish secret); builds on
// dist/. Usage:  node scripts/clock-jump-test.mjs
process.env.DATABASE_URL ??= 'postgres://unused';
process.env.MEDIA_STORAGE_DIR ??= '.';
const { Channel } = await import('../dist/channel.js');

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const slate = (seconds) => ({ label: 'slate', hasVideo: false, hasAudio: false, seekSeconds: 0, maxSeconds: seconds });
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
await channel.play(slate(6));
for (const [label, shift] of [['forward 4 h 33 min', 16415_000], ['back again', 0]]) {
  shiftMs = shift;
  const off = (channel.airTime().getTime() - Date.now()) / 1000;
  // The feeders run several seconds ahead of what is on air (~6 s here); the
  // failure this guards against is hours.
  check(Math.abs(off) < 15, `clock ${label}: the next programme is timed by the corrected clock (${off.toFixed(1)} s off)`);
  await channel.play(slate(4));
}
await sleep(500);
process.exit(failures ? 1 : 0);
