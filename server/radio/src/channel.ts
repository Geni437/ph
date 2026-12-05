import { spawn, type ChildProcess } from 'node:child_process';
import { createHash } from 'node:crypto';
import { config } from './config.js';
import { redact } from './redact.js';
import { CartWriter, PCM_RATE } from './cart.js';

// The radio station: one continuous audio publish to media-relay for the whole
// life of the service, the same design as server/tv's channel (see its
// channel.ts and STATUS.md Phase 5). A long-lived stream-copy FFmpeg (the
// "sink") owns the RTMP connection; each programme, track or live source is
// encoded by a short-lived "feeder" FFmpeg piped into it.
//
// The sink paces the output (`-re`). Feeders of recorded sources are paced
// too, only LEAD_S ahead of real time, so a cut (a presenter going live) is
// heard within seconds; live sources arrive in real time anyway.

const SAMPLE_RATE = 48000;
// One AAC frame. Every feeder starts on this grid so timestamps never collide
// once RTMP rounds them to milliseconds.
const FRAME_S = 1024 / SAMPLE_RATE;
// Gap left between feeders' timestamps (AAC priming can land a few packets early).
const NATURAL_GAP_S = 0.05;
// A killed feeder's last reported time can trail what it wrote by one stats period.
const CUT_GAP_S = 0.3;
// How far ahead of real time a recorded feeder may read. loudnorm holds back
// 3 s before its first output, so this leaves the feeder ~2 s ahead: enough to
// cover the next feeder's start-up, little enough that a cut is heard quickly.
// With less, every feeder change left the sink a little further behind.
const LEAD_S = 5;
// How far the timeline may trail the clock at a segment change before the
// station skips ahead to the present.
const REANCHOR_AFTER_S = 0.25;

export interface Segment {
  label: string;
  /** A file, or an HTTP-FLV URL for a live source. Absent = silence. */
  input?: string;
  live: boolean;
  seekSeconds: number;
  /** Infinity for a live source: it plays until the source ends or is cut. */
  maxSeconds: number;
  /** 'speech': take out background noise and even out the voice (uploads marked "clean up speech"). */
  cleanup?: 'none' | 'speech';
  /** Already cleaned, mixed and limited (the admin app's sound desk): a
   * limiter only. The leveller would pull room noise up in the pauses. */
  processed?: boolean;
}

// Spoken recordings with "clean up speech": rumble cut, noise reduction (16 dB
// measured ~9.5 dB clearer gaps on a noisy test tone; 20 starts to sound
// underwater), then gentle compression to even the voice out.
const SPEECH_CLEANUP = 'highpass=f=80,afftdn=nr=16:nf=-40,acompressor=threshold=-20dB:ratio=3:attack=10:release=200';
// About -1 dBTP: a safety net for the desk, which has its own limiter.
const SAFETY_LIMITER = 'alimiter=limit=0.89:level=false';

export interface SegmentResult {
  ok: boolean;
  playedSeconds: number;
  /** Ended by cut() rather than by itself. */
  cut: boolean;
}

function signedQuery(streamPath: string, ttlSeconds = 120): string {
  const secret = config.rtmpPublishSecret;
  if (!secret) return '';
  const exp = Math.floor(Date.now() / 1000) + ttlSeconds;
  const sign = createHash('md5').update(`${streamPath}-${exp}-${secret}`).digest('hex');
  return `?sign=${exp}-${sign}`;
}

function feederArgs(segment: Segment, offsetSeconds: number): string[] {
  const args = ['-hide_banner', '-loglevel', 'error'];
  // Recorded sources (silence, tracks, programmes) are read in real time with
  // a short head start. Unpaced, a feeder fills the sink's input buffer with
  // up to a whole segment, and everything it wrote still airs after a cut: a
  // presenter going live was heard only after the rest of a 30 s silence.
  const paced = ['-readrate', '1', '-readrate_initial_burst', String(LEAD_S)];
  if (!segment.input) {
    args.push(...paced, '-f', 'lavfi', '-i', `anullsrc=r=${SAMPLE_RATE}:cl=stereo`);
  } else if (segment.live) {
    // Small probe: a live FLV's header and codec config arrive first.
    // media-relay keeps a player's connection open after its publisher leaves
    // (waiting for a re-publish), so a live source "ends" when no data has
    // arrived for 5 s.
    // Stamped with arrival time, so the station keeps real time whatever the
    // presenter's connection does: a stall becomes a gap, audio that arrives
    // too late to air on time is dropped, small jitter is smoothed (below).
    args.push(
      '-rw_timeout', '5000000', '-probesize', '64k', '-analyzeduration', '1000000',
      '-use_wallclock_as_timestamps', '1', '-i', segment.input,
    );
  } else {
    if (segment.seekSeconds > 0) args.push('-ss', segment.seekSeconds.toFixed(3));
    args.push(...paced, '-i', segment.input);
  }
  // Even loudness between tracks, sermons and live microphones.
  const loudness = [
    ...(segment.cleanup === 'speech' ? [SPEECH_CLEANUP] : []),
    segment.processed ? SAFETY_LIMITER : 'loudnorm=I=-16:TP=-1.5:LRA=11',
  ].join(',');
  if (segment.live) {
    // The cartwall's input: raw PCM on pipe:3, silent until a jingle fires,
    // mixed under the live source (cart.ts).
    args.push('-f', 's16le', '-ar', String(PCM_RATE), '-ac', '2', '-i', 'pipe:3');
    args.push(
      '-filter_complex',
      // Both inputs restart their clocks at zero: the live stream's timestamps
      // carry on from wherever its publish began, and amix would otherwise
      // drop the cart's samples as already past.
      // Up to 0.5 s of jitter is evened out gently (at most 1% speed); a
      // larger gap or backlog is filled with silence or dropped.
      `[0:a:0]aresample=async=480:min_hard_comp=0.5,asetpts=N/SR/TB[live];[1:a]asetpts=N/SR/TB[cart];` +
        `[live][cart]amix=inputs=2:duration=first:dropout_transition=0:normalize=0,${loudness}[out]`,
      '-map', '[out]',
    );
  } else {
    args.push('-map', '0:a:0', '-af', `aresample=async=1000,${loudness}`);
  }
  args.push(
    '-vn',
    ...(Number.isFinite(segment.maxSeconds) ? ['-t', segment.maxSeconds.toFixed(3)] : []),
    '-c:a', 'aac', '-ar', String(SAMPLE_RATE), '-ac', '2', '-b:a', `${config.audioKbps}k`,
    '-muxdelay', '0', '-muxpreload', '0',
    '-output_ts_offset', offsetSeconds.toFixed(3),
    '-stats_period', '0.1', '-progress', 'pipe:2',
    '-f', 'mpegts', 'pipe:1',
  );
  return args;
}

/** Milliseconds on a clock that only moves forward at real speed. The station
 * is timed on it, never on the PC's wall clock: Windows time sync can move
 * that by hours (after a long power cut with a flat CMOS battery), and a
 * timeline that followed it forward would hold the stream back as long. */
const monoNow = (): number => performance.now();

export class Channel {
  private sink: ChildProcess | null = null;
  private feeder: ChildProcess | null = null;
  private t0 = 0;
  private offset = 0;
  private readonly cutFeeders = new WeakSet<ChildProcess>();
  /** Seconds of audio the sink has sent to the relay (its -progress out_time). */
  private sentSeconds = 0;
  /** When (monotonic ms, [monoNow]) the sink's timeline began: the smallest
   * "now - sent" it has reported. Its -re pacing never runs ahead of real
   * time, so the smallest value is when it was on time. */
  private origin = Infinity;
  /** The current feeder has written its first audio. */
  private feederStarted = false;
  /** The current feeder carries a live source. */
  private feederLive = false;
  /** The cartwall input of the live feeder now on air; null otherwise. */
  cart: CartWriter | null = null;

  start(): void {
    const url = `${config.relayRtmpBase}${config.streamPath}${signedQuery(config.streamPath)}`;
    const sink = spawn(config.ffmpegPath, [
      '-hide_banner', '-loglevel', 'warning', '-nostdin',
      // After a gap (a feeder failing to start) the sink catches up quickly
      // from the lead feeders keep, instead of staying behind for good.
      // After a stall it sends whatever is ready at once: the station skips
      // ahead instead of building a backlog (play()), so that's at most the
      // feeders' small lead. A gentler rate held the skip back for seconds.
      '-re', '-readrate_initial_burst', '0', '-readrate_catchup', '1000',
      // A catch-up to real time is a forward timestamp jump (play()). Without
      // this, a jump over 10 s is taken for a broken stream and undone, and
      // the station stays behind.
      '-dts_delta_threshold', '86400',
      '-f', 'mpegts', '-i', 'pipe:0',
      '-c', 'copy', '-f', 'flv', url,
      '-stats_period', '0.5', '-progress', 'pipe:1',
    ], { stdio: ['pipe', 'pipe', 'pipe'], windowsHide: true });
    sink.stdout!.on('data', (chunk: Buffer) => {
      const times = [...chunk.toString().matchAll(/^out_time_us=(\d+)/gm)];
      const last = times.at(-1);
      if (last) {
        this.sentSeconds = Number(last[1]) / 1e6;
        this.origin = Math.min(this.origin, monoNow() - this.sentSeconds * 1000);
      }
    });
    sink.stdin!.on('error', () => {});
    sink.stderr!.on('data', (chunk: Buffer) => {
      // Each feeder restarts MPEG-TS continuity counters: harmless, not logged.
      const lines = chunk.toString().split(/\r?\n/)
        .filter((line) => line.trim() && !/Packet corrupt|corrupt input packet/.test(line));
      if (lines.length > 0) console.log(`[radio:sink] ${redact(lines.join('\n'))}`);
    });
    sink.on('close', (code) => {
      if (this.sink !== sink) return;
      console.log(`[radio:sink] exited (code ${code}), reconnecting shortly`);
      this.sink = null;
      this.cut();
      setTimeout(() => this.start(), 2000);
    });
    this.sink = sink;
    this.t0 = 0;
    this.offset = 0;
    this.sentSeconds = 0;
    this.origin = Infinity;
    console.log(`[radio:sink] publishing to ${config.relayRtmpBase}${config.streamPath}`);
  }

  /** How far the station's output is behind real time, in seconds (0 when on time). */
  get lagSeconds(): number {
    if (!Number.isFinite(this.origin)) return 0;
    return Math.max(0, (monoNow() - this.origin) / 1000 - this.sentSeconds);
  }

  get connected(): boolean {
    return this.sink !== null;
  }

  async waitUntilConnected(): Promise<void> {
    while (!this.sink) await new Promise((r) => setTimeout(r, 500));
  }

  /** When the next feeder's first sound goes out, on the station's own clock. */
  airTime(): Date {
    // Measured on the monotonic clock, dated by the wall clock as it is now.
    return new Date(Date.now() + (this.t0 === 0 ? 0 : this.t0 + this.offset * 1000 - monoNow()));
  }

  /** Ends the current feeder early: 'q' flushes cleanly, a kill after [graceMs] is the fallback. */
  cut(graceMs = 5000): void {
    const feeder = this.feeder;
    if (!feeder) return;
    this.cutFeeders.add(feeder);
    // Not started yet (still connecting or probing): nothing to flush, and it
    // wouldn't read the 'q' until it starts. A live feeder likewise: its
    // source has usually gone, and it only reads the 'q' when data arrives.
    if (!this.feederStarted || this.feederLive) {
      feeder.kill();
      return;
    }
    feeder.stdin?.write('q');
    setTimeout(() => {
      if (feeder.exitCode === null && feeder.signalCode === null) feeder.kill();
    }, graceMs).unref();
  }

  play(segment: Segment): Promise<SegmentResult> {
    const sink = this.sink;
    if (!sink) return Promise.resolve({ ok: false, playedSeconds: 0, cut: false });
    // Never behind real time: when the timeline has fallen behind the clock (a
    // live source that arrived slowly, a feeder that started late), the next
    // feeder starts at the present. Listeners hear a short gap instead of a
    // delay that keeps growing.
    if (Number.isFinite(this.origin)) {
      const nowS = (monoNow() - this.origin) / 1000;
      if (nowS - this.offset > REANCHOR_AFTER_S) {
        console.log(`[radio] ${(nowS - this.offset).toFixed(2)} s behind real time, catching up`);
        this.offset = Math.ceil(nowS / FRAME_S) * FRAME_S;
      }
    }
    return new Promise((resolve) => {
      const feeder = spawn(config.ffmpegPath, feederArgs(segment, this.offset), {
        // pipe:3 is the cartwall input of a live feeder.
        stdio: segment.live ? ['pipe', 'pipe', 'pipe', 'pipe'] : ['pipe', 'pipe', 'pipe'],
        windowsHide: true,
      });
      feeder.stdin!.on('error', () => {});
      this.feeder = feeder;
      this.feederStarted = false;
      this.feederLive = segment.live;
      feeder.stdout!.once('data', () => { if (this.feeder === feeder) this.feederStarted = true; });
      this.cart = segment.live ? new CartWriter(feeder.stdio[3] as import('node:stream').Writable) : null;

      let lastUs = 0;
      feeder.stderr!.on('data', (chunk: Buffer) => {
        for (const line of chunk.toString().split(/\r?\n/)) {
          const m = /^out_time_us=(\d+)/.exec(line);
          if (m) lastUs = Number(m[1]);
          else if (line && !/^[a-z0-9_]+=/.test(line)) console.log(`[radio:feeder] ${segment.label}: ${redact(line)}`);
        }
      });
      if (this.t0 === 0) feeder.stdout!.once('data', () => { this.t0 = monoNow(); });
      feeder.stdout!.pipe(sink.stdin!, { end: false });

      feeder.on('close', (code, signal) => {
        feeder.stdout!.unpipe(sink.stdin!);
        if (this.feeder === feeder) {
          this.feeder = null;
          this.cart?.stop();
          this.cart = null;
        }
        const played = lastUs / 1e6;
        const cut = this.cutFeeders.has(feeder);
        const hardKilled = signal !== null || (cut && code !== 0);
        if (this.sink === sink) {
          this.offset = Math.ceil((this.offset + played + (hardKilled ? CUT_GAP_S : NATURAL_GAP_S)) / FRAME_S) * FRAME_S;
        }
        // A live source ending (presenter stopped) is a normal end too.
        const ok = cut || code === 0 || segment.live;
        console.log(`[radio:feeder] ${segment.label}: ended after ${played.toFixed(2)}s (${hardKilled ? 'hard-killed' : cut ? 'cut cleanly' : `exit ${code}`})`);
        resolve({ ok, playedSeconds: played, cut });
      });
    });
  }
}
