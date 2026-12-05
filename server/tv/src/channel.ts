import { spawn, type ChildProcess } from 'node:child_process';
import { createHash } from 'node:crypto';
import { config } from './config.js';
import { redact } from './redact.js';

// One continuous publish to media-relay for the whole life of the service:
// a long-lived stream-copy FFmpeg (the "sink") owns the RTMP connection, and
// each programme is normalized by a short-lived "feeder" FFmpeg piped into it.
// Proven by server/tv/scripts/transition-spike.mjs (see STATUS.md, Phase 5).
//
// Pacing lives ONLY in the sink (`-re`). Feeders run unpaced behind pipe
// backpressure: pacing each feeder separately drifted ahead of real time by
// ~0.2s per programme in the spike, unbounded over a 24h channel. And
// `-readrate_initial_burst 0` must be explicit, because FFmpeg 7+ gives -re a
// default 0.5s burst.

const WIDTH = config.width;
const HEIGHT = config.height;
const FPS = 30;
// Gap left between programmes' timestamps. Without it, the next programme's
// first packets (AAC priming, B-frame reordering) land before the previous
// programme's last ones and the sink sees non-monotonic timestamps.
const NATURAL_GAP_S = 0.1;
// A killed feeder's last reported time can trail what it actually wrote by up
// to one stats period, so leave more room after a cut.
const CUT_GAP_S = 0.5;

export interface Segment {
  label: string;
  /** Absent = the slate (still image or black) with silence. */
  file?: string;
  hasVideo: boolean;
  hasAudio: boolean;
  seekSeconds: number;
  maxSeconds: number;
}

export interface SegmentResult {
  ok: boolean;
  playedSeconds: number;
}

// media-relay checks the signature only at connect, and every reconnect signs
// afresh, so it only has to outlive the handshake. Kept short because FFmpeg
// prints the full URL in its connection errors, i.e. into the service log.
function signedQuery(streamPath: string, ttlSeconds = 120): string {
  const secret = config.rtmpPublishSecret;
  if (!secret) return '';
  const exp = Math.floor(Date.now() / 1000) + ttlSeconds;
  const sign = createHash('md5').update(`${streamPath}-${exp}-${secret}`).digest('hex');
  return `?sign=${exp}-${sign}`;
}

function slateInput(): string[] {
  return config.slateImage
    ? ['-loop', '1', '-framerate', String(FPS), '-i', config.slateImage]
    : ['-f', 'lavfi', '-i', `color=c=black:s=${WIDTH}x${HEIGHT}:r=${FPS}`];
}

function feederArgs(segment: Segment, offsetSeconds: number): string[] {
  const args = ['-hide_banner', '-loglevel', 'error'];
  const seek = segment.seekSeconds > 0 ? ['-ss', segment.seekSeconds.toFixed(3)] : [];
  let videoMap: string;
  let audioMap: string;
  let generatedInput = false;

  if (segment.file && segment.hasVideo) {
    args.push(...seek, '-i', segment.file);
    videoMap = '0:v:0';
    if (segment.hasAudio) {
      audioMap = '0:a:0';
    } else {
      args.push('-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo');
      audioMap = '1:a:0';
      generatedInput = true;
    }
  } else if (segment.file) {
    // Audio-only programme (e.g. a sermon recording): the slate is the picture.
    args.push(...slateInput(), ...seek, '-i', segment.file);
    videoMap = '0:v:0';
    audioMap = '1:a:0';
    generatedInput = true;
  } else {
    args.push(...slateInput(), '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo');
    videoMap = '0:v:0';
    audioMap = '1:a:0';
    generatedInput = true;
  }

  args.push(
    '-map', videoMap, '-map', audioMap,
    ...(generatedInput ? ['-shortest'] : []),
    '-t', segment.maxSeconds.toFixed(3),
    '-vf', `scale=${WIDTH}:${HEIGHT}:force_original_aspect_ratio=decrease,pad=${WIDTH}:${HEIGHT}:(ow-iw)/2:(oh-ih)/2,fps=${FPS},format=yuv420p,setsar=1`,
    // 2s GOP to match the Broadcast Studio feed; media-relay stream-copies, so
    // the keyframe interval sets the HLS segment length.
    '-c:v', 'libx264', '-preset', 'veryfast', '-profile:v', 'high',
    '-g', String(FPS * 2), '-keyint_min', String(FPS * 2), '-sc_threshold', '0', '-b:v', `${config.videoKbps}k`, '-maxrate', `${Math.round(config.videoKbps * 1.2)}k`, '-bufsize', `${config.videoKbps * 2}k`,
    '-c:a', 'aac', '-ar', '48000', '-ac', '2', '-b:a', `${config.audioKbps}k`,
    '-muxdelay', '0', '-muxpreload', '0',
    '-output_ts_offset', offsetSeconds.toFixed(3),
    '-stats_period', '0.1', '-progress', 'pipe:2',
    '-f', 'mpegts', 'pipe:1',
  );
  return args;
}

/** Milliseconds on a clock that only moves forward at real speed. The channel
 * is timed on it, never on the PC's wall clock, which Windows time sync can
 * move by hours (after a long power cut with a flat CMOS battery). */
const monoNow = (): number => performance.now();

export class Channel {
  private sink: ChildProcess | null = null;
  private feeder: ChildProcess | null = null;
  private t0 = 0;
  private offset = 0;
  private readonly cutFeeders = new WeakSet<ChildProcess>();

  start(): void {
    const url = `${config.relayRtmpBase}${config.streamPath}${signedQuery(config.streamPath)}`;
    const sink = spawn(config.ffmpegPath, [
      '-hide_banner', '-loglevel', 'warning', '-nostdin',
      '-re', '-readrate_initial_burst', '0',
      '-f', 'mpegts', '-i', 'pipe:0',
      '-c', 'copy', '-f', 'flv', url,
    ], { stdio: ['pipe', 'ignore', 'pipe'] });
    // A dead sink makes the current feeder's pipe write fail; that's handled
    // by the close handler below, not worth crashing over.
    sink.stdin!.on('error', () => {});
    sink.stderr!.on('data', (chunk: Buffer) => {
      // Each new feeder restarts the MPEG-TS continuity counters, so the sink
      // reports a "corrupt" packet at every programme boundary. Harmless
      // (verified: clean decode, zero relay warnings), so it's not logged.
      const lines = chunk.toString().split(/\r?\n/)
        .filter((line) => line.trim() && !/Packet corrupt|corrupt input packet/.test(line));
      if (lines.length > 0) console.log(`[tv:sink] ${redact(lines.join('\n'))}`);
    });
    sink.on('close', (code) => {
      if (this.sink !== sink) return;
      console.log(`[tv:sink] exited (code ${code}), reconnecting shortly`);
      this.sink = null;
      this.cut();
      setTimeout(() => this.start(), 2000);
    });
    this.sink = sink;
    this.t0 = 0;
    this.offset = 0;
    console.log(`[tv:sink] publishing to ${config.relayRtmpBase}${config.streamPath}`);
  }

  get connected(): boolean {
    return this.sink !== null;
  }

  async waitUntilConnected(): Promise<void> {
    while (!this.sink) await new Promise((r) => setTimeout(r, 500));
  }

  /** The moment the next segment's first frame goes out, on the channel's own
   * clock (wall time plus a small, constant pipeline lag). Schedule decisions
   * are made against this, not Date.now(), because feeders run ahead. */
  airTime(): Date {
    // Before the first feeder has delivered anything, its first frame is "now".
    // Measured on the monotonic clock, dated by the wall clock as it is now.
    return new Date(Date.now() + (this.t0 === 0 ? 0 : this.t0 + this.offset * 1000 - monoNow()));
  }

  /** Ends the current programme early. 'q' makes FFmpeg flush its encoder and
   * exit cleanly; a hard kill loses the unflushed tail (measured: a 2.1s
   * freeze on air), so it is only the fallback. */
  cut(): void {
    const feeder = this.feeder;
    if (!feeder) return;
    this.cutFeeders.add(feeder);
    feeder.stdin?.write('q');
    setTimeout(() => {
      if (feeder.exitCode === null && feeder.signalCode === null) feeder.kill();
    }, 5000).unref();
  }

  play(segment: Segment): Promise<SegmentResult> {
    const sink = this.sink;
    if (!sink) return Promise.resolve({ ok: false, playedSeconds: 0 });

    // No "jump forward if behind real time" here on purpose: tried, and it put a
    // ~1.3s gap at every programme change. After a stall the sink's -re sends the
    // late data straight away until it is back on schedule, so lag doesn't build up.
    return new Promise((resolve) => {
      const feeder = spawn(config.ffmpegPath, feederArgs(segment, this.offset), {
        // stdin is how cut() asks for a clean stop.
        stdio: ['pipe', 'pipe', 'pipe'],
      });
      feeder.stdin!.on('error', () => {});
      this.feeder = feeder;

      let lastUs = 0;
      feeder.stderr!.on('data', (chunk: Buffer) => {
        for (const line of chunk.toString().split(/\r?\n/)) {
          const m = /^out_time_us=(\d+)/.exec(line);
          if (m) lastUs = Number(m[1]);
          else if (line && !/^[a-z0-9_]+=/.test(line)) console.log(`[tv:feeder] ${segment.label}: ${redact(line)}`);
        }
      });
      // The sink's -re clock starts at its first input, not at spawn; airTime()
      // must count from the same moment or every decision is off by the startup delay.
      if (this.t0 === 0) feeder.stdout!.once('data', () => { this.t0 = monoNow(); });
      feeder.stdout!.pipe(sink.stdin!, { end: false });

      // 'close', not 'exit': it fires only after stdout has drained into the
      // sink, so two feeders' bytes can never interleave.
      feeder.on('close', (code, signal) => {
        feeder.stdout!.unpipe(sink.stdin!);
        if (this.feeder === feeder) this.feeder = null;
        const played = lastUs / 1e6;
        const cut = this.cutFeeders.has(feeder);
        const hardKilled = signal !== null || (cut && code !== 0);
        // A feeder outliving its sink (killed after a reconnect already began)
        // must not advance the new sink's clock.
        if (this.sink === sink) {
          // Rounded up to a whole frame so every programme stays on one 30fps grid;
          // an off-grid start (e.g. after a 29.96s programme) made frames collide once
          // RTMP rounded timestamps to milliseconds.
          this.offset = Math.ceil((this.offset + played + (hardKilled ? CUT_GAP_S : NATURAL_GAP_S)) * FPS) / FPS;
        }
        const ok = cut || code === 0;
        console.log(`[tv:feeder] ${segment.label}: ended after ${played.toFixed(2)}s (${hardKilled ? 'hard-killed' : cut ? 'cut cleanly' : `exit ${code}`})`);
        if (!ok) console.log(`[tv:feeder] ${segment.label}: ffmpeg failed (code ${code})`);
        resolve({ ok, playedSeconds: played });
      });
    });
  }
}
