import { execFile } from 'node:child_process';
import type { Writable } from 'node:stream';
import { promisify } from 'node:util';
import { config } from './config.js';

const run = promisify(execFile);

// The cartwall: jingles, station IDs and effects played over a live source.
// While a live feeder runs, it has a second, raw-PCM input (pipe:3) mixed
// under the live sound (see channel.ts). This writer keeps that pipe fed with
// silence and swaps in a jingle's samples when one is fired. The pipe's own
// backpressure paces it to the feeder's real-time consumption, so jingles
// play at the right speed and start within a fraction of a second.

export const PCM_RATE = 48000;
const BYTES_PER_SECOND = PCM_RATE * 2 * 2; // s16le stereo
const CHUNK = Math.round(BYTES_PER_SECOND / 50); // 20 ms
const SILENCE = Buffer.alloc(CHUNK);

/** Decoded jingles, by media item id (they're short; a few MB at most). */
const decoded = new Map<string, Buffer>();

export async function decodeJingle(mediaItemId: string, absolutePath: string): Promise<Buffer> {
  const cached = decoded.get(mediaItemId);
  if (cached) return cached;
  const { stdout } = await run(
    config.ffmpegPath,
    ['-v', 'error', '-i', absolutePath, '-t', '120', '-f', 's16le', '-ar', String(PCM_RATE), '-ac', '2', 'pipe:1'],
    { encoding: 'buffer', maxBuffer: 64 * 1024 * 1024, windowsHide: true },
  );
  decoded.set(mediaItemId, stdout);
  return stdout;
}

/** Drops a cached decode (after the file was replaced or deleted). */
export function forgetJingle(mediaItemId: string): void {
  decoded.delete(mediaItemId);
}

export class CartWriter {
  private stopped = false;
  private jingle: Buffer | null = null;
  private position = 0;
  private title = '';

  constructor(private readonly out: Writable) {
    out.on('error', () => this.stop());
    void this.pump();
  }

  /** What's playing and how much is left, for the studio. */
  get now(): { title: string; remainingSeconds: number } | null {
    if (!this.jingle) return null;
    return { title: this.title, remainingSeconds: (this.jingle.length - this.position) / BYTES_PER_SECOND };
  }

  /** Starts [pcm] now, cutting off a jingle that's still playing. */
  play(title: string, pcm: Buffer): void {
    this.title = title;
    this.jingle = pcm;
    this.position = 0;
  }

  stopJingle(): void {
    this.jingle = null;
  }

  stop(): void {
    this.stopped = true;
    this.jingle = null;
  }

  private async pump(): Promise<void> {
    while (!this.stopped) {
      let chunk: Buffer = SILENCE;
      if (this.jingle) {
        const end = Math.min(this.position + CHUNK, this.jingle.length);
        chunk = this.jingle.subarray(this.position, end);
        this.position = end;
        if (this.position >= this.jingle.length) this.jingle = null;
      }
      if (!this.out.write(chunk)) {
        await new Promise<void>((resolve) => {
          const done = () => {
            this.out.off('drain', done);
            this.out.off('close', done);
            resolve();
          };
          this.out.once('drain', done);
          this.out.once('close', done);
        });
      }
      if (this.out.destroyed || this.out.writableEnded) this.stop();
    }
  }
}
