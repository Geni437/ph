// Awaken Prayer Watch: FFmpeg publisher for one watch's mix, kept running
// while the session lives (a dead FFmpeg is started again).
import { spawn, type ChildProcess } from 'node:child_process';
import { config } from '../config.js';
import { signPublish } from '../live_ingest.js';

export type Publisher = { write: (frame: Int16Array) => void; stop: () => void };
type Log = { info: (o: object, m: string) => void; warn: (o: object, m: string) => void };

/** Runs start(); when it reports an exit, starts it again after retryMs until stop(). */
export function supervise(start: (onExit: () => void) => Publisher, retryMs = 2000): Publisher {
  let stopped = false;
  let current: Publisher | null = null;
  let timer: NodeJS.Timeout | null = null;
  const run = () => {
    if (stopped) return;
    let exited = false;
    current = start(() => {
      if (exited || stopped) return;
      exited = true;
      current = null;
      timer = setTimeout(run, retryMs);
      timer.unref?.();
    });
  };
  run();
  return {
    write: (f) => current?.write(f),
    stop: () => {
      stopped = true;
      if (timer) clearTimeout(timer);
      current?.stop();
      current = null;
    },
  };
}

export function startPublisher(watchId: string, log: Log): Publisher {
  if (process.env.PW_FFMPEG === 'stub' || !config.rtmpPublishSecret) {
    return { write: () => {}, stop: () => {} };
  }
  return supervise((onExit) => spawnFfmpeg(watchId, log, onExit));
}

function spawnFfmpeg(watchId: string, log: Log, onExit: () => void): Publisher {
  const key = `pw-${watchId}`;
  const target = `${config.liveRtmpLocal}/live/${key}?sign=${signPublish(`/live/${key}`, 6 * 60 * 60)}`;
  const ffmpeg: ChildProcess = spawn(
    config.ffmpegPath,
    ['-hide_banner', '-loglevel', 'error', '-f', 's16le', '-ar', '16000', '-ac', '1', '-i', 'pipe:0',
      '-c:a', 'aac', '-b:a', '48k', '-ar', '48000', '-f', 'flv', target],
    { stdio: ['pipe', 'ignore', 'pipe'], windowsHide: true },
  );
  let stopping = false;
  ffmpeg.stdin?.on('error', () => {});
  ffmpeg.stderr?.on('data', (d: Buffer) => log.warn({ watchId, ffmpeg: d.toString().slice(0, 300) }, 'pw publisher'));
  ffmpeg.on('error', (e) => log.warn({ watchId, err: String(e) }, 'pw publisher failed to start'));
  ffmpeg.on('close', (code) => {
    log.info({ watchId, code }, 'pw publisher stopped');
    if (!stopping) onExit();
  });
  return {
    write: (frame) => {
      if (ffmpeg.stdin && !ffmpeg.stdin.destroyed && ffmpeg.stdin.writableLength < 512 * 1024) {
        ffmpeg.stdin.write(Buffer.from(frame.buffer, frame.byteOffset, frame.byteLength));
      }
    },
    stop: () => {
      stopping = true;
      ffmpeg.stdin?.end();
      setTimeout(() => ffmpeg.kill(), 2000).unref();
    },
  };
}
