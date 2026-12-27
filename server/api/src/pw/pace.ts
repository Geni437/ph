// Paces the 20 ms mixer against the clock. Node timers drift (more so on
// Windows), so each tick asks how many frames are due instead of assuming one.
const FRAME_MS = 20;
const MAX_BURST = 10; // after a longer stall, resync rather than flood FFmpeg

export function createPacer(startMs: number) {
  let origin = startMs;
  let sent = 0;
  return {
    due(nowMs: number): number {
      const total = Math.floor((nowMs - origin) / FRAME_MS);
      let n = total - sent;
      if (n > MAX_BURST) {
        n = MAX_BURST;
        origin = nowMs;
        sent = 0;
        return n;
      }
      if (n <= 0) return 0;
      sent += n;
      return n;
    },
  };
}
