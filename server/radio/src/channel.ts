import { spawn, type ChildProcess } from 'node:child_process';
import { createHash } from 'node:crypto';
import { config } from './config.js';
import { redact } from './redact.js';

// The radio station: one continuous audio publish to media-relay for the whole
// life of the service, the same design as server/tv's channel (see its
// channel.ts and STATUS.md Phase 5). A long-lived stream-copy FFmpeg (the
// "sink") owns the RTMP connection; each programme, track or live source is
// encoded by a short-lived "feeder" FFmpeg piped into it.
//
// Pacing lives only in the sink (`-re`); feeders run unpaced behind pipe
// backpressure, except live sources, which arrive in real time anyway.

const SAMPLE_RATE = 48000;
// One AAC frame. Every feeder starts on this grid so timestamps never collide
// once RTMP rounds them to milliseconds.
const FRAME_S = 1024 / SAMPLE_RATE;
// Gap left between feeders' timestamps (AAC priming can land a few packets early).
const NATURAL_GAP_S = 0.05;
// A killed feeder's last reported time can trail what it wrote by one stats period.
const CUT_GAP_S = 0.3;

export interface Segment {
  label: string;
  /** A file, or an HTTP-FLV URL for a live source. Absent = silence. */
  input?: string;
  live: boolean;
  seekSeconds: number;
  /** Infinity for a live source: it plays until the source ends or is cut. */
  maxSeconds: number;
}

export interface SegmentResult {
  ok: boolean;
  playedSeconds: number;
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
  if (!segment.input) {
    args.push('-f', 'lavfi', '-i', `anullsrc=r=${SAMPLE_RATE}:cl=stereo`);
  } else if (segment.live) {
    // Small probe: a live FLV's header and codec config arrive first.
    // media-relay keeps a player's connection open after its publisher leaves
    // (waiting for a re-publish), so a live source "ends" when no data has
    // arrived for 5 s.
    args.push('-rw_timeout', '5000000', '-probesize', '64k', '-analyzeduration', '1000000', '-i', segment.input);
  } else {
    if (segment.seekSeconds > 0) args.push('-ss', segment.seekSeconds.toFixed(3));
    args.push('-i', segment.input);
  }
  args.push(
    '-map', '0:a:0', '-vn',
    ...(Number.isFinite(segment.maxSeconds) ? ['-t', segment.maxSeconds.toFixed(3)] : []),
    // Even loudness between tracks, sermons and live microphones.
    '-af', 'aresample=async=1000,loudnorm=I=-16:TP=-1.5:LRA=11',
    '-c:a', 'aac', '-ar', String(SAMPLE_RATE), '-ac', '2', '-b:a', `${config.audioKbps}k`,
    '-muxdelay', '0', '-muxpreload', '0',
    '-output_ts_offset', offsetSeconds.toFixed(3),
    '-stats_period', '0.1', '-progress', 'pipe:2',
    '-f', 'mpegts', 'pipe:1',
  );
  return args;
}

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
    ], { stdio: ['pipe', 'ignore', 'pipe'], windowsHide: true });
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
    console.log(`[radio:sink] publishing to ${config.relayRtmpBase}${config.streamPath}`);
  }

  get connected(): boolean {
    return this.sink !== null;
  }

  async waitUntilConnected(): Promise<void> {
    while (!this.sink) await new Promise((r) => setTimeout(r, 500));
  }

  /** When the next feeder's first sound goes out, on the station's own clock. */
  airTime(): Date {
    return new Date(this.t0 === 0 ? Date.now() : this.t0 + this.offset * 1000);
  }

  /** Ends the current feeder early: 'q' flushes cleanly, a kill is the fallback. */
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
    return new Promise((resolve) => {
      const feeder = spawn(config.ffmpegPath, feederArgs(segment, this.offset), {
        stdio: ['pipe', 'pipe', 'pipe'],
        windowsHide: true,
      });
      feeder.stdin!.on('error', () => {});
      this.feeder = feeder;

      let lastUs = 0;
      feeder.stderr!.on('data', (chunk: Buffer) => {
        for (const line of chunk.toString().split(/\r?\n/)) {
          const m = /^out_time_us=(\d+)/.exec(line);
          if (m) lastUs = Number(m[1]);
          else if (line && !/^[a-z0-9_]+=/.test(line)) console.log(`[radio:feeder] ${segment.label}: ${redact(line)}`);
        }
      });
      if (this.t0 === 0) feeder.stdout!.once('data', () => { this.t0 = Date.now(); });
      feeder.stdout!.pipe(sink.stdin!, { end: false });

      feeder.on('close', (code, signal) => {
        feeder.stdout!.unpipe(sink.stdin!);
        if (this.feeder === feeder) this.feeder = null;
        const played = lastUs / 1e6;
        const cut = this.cutFeeders.has(feeder);
        const hardKilled = signal !== null || (cut && code !== 0);
        if (this.sink === sink) {
          this.offset = Math.ceil((this.offset + played + (hardKilled ? CUT_GAP_S : NATURAL_GAP_S)) / FRAME_S) * FRAME_S;
        }
        // A live source ending (presenter stopped) is a normal end too.
        const ok = cut || code === 0 || segment.live;
        console.log(`[radio:feeder] ${segment.label}: ended after ${played.toFixed(2)}s (${hardKilled ? 'hard-killed' : cut ? 'cut cleanly' : `exit ${code}`})`);
        resolve({ ok, playedSeconds: played });
      });
    });
  }
}
