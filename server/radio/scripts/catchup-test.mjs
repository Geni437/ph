// After a long stall (nothing on air for longer than 10 s), the station must
// catch up to real time at the next segment, not stay behind for good.
// FFmpeg's MPEG-TS reader treats a timestamp jump over 10 s as a broken
// stream and undoes it unless told otherwise. Needs media-relay running
// (RTMP on 1935, no publish secret); builds on dist/. Usage:
//   node scripts/catchup-test.mjs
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

const channel = new Channel();
channel.start();
await channel.waitUntilConnected();
await channel.play(silence(10)); // long enough for the sink to be running
await sleep(16000); // a stall: nothing reaches the sink (> 10 s once the lead is used up)
const playing = channel.play(silence(8));
await sleep(6000);
let worst = 0;
for (let i = 0; i < 4; i++) {
  worst = Math.max(worst, channel.lagSeconds);
  await sleep(250);
}
check(worst < 1, `back on time after a 16 s stall: lag ${worst.toFixed(2)} s`);
await playing;
process.exit(failures ? 1 : 0);
