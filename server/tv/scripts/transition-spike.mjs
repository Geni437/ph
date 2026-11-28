// Phase 5 transition spike (see STATUS.md "Phase 5"). Make three mismatched clips first:
//   ffmpeg -f lavfi -i testsrc=size=640x360:rate=25 -f lavfi -i sine=f=440:r=44100 -t 6 -c:v libx264 -c:a aac -ac 1 a.mp4
//   ffmpeg -f lavfi -i testsrc2=size=1920x1080:rate=30 -f lavfi -i sine=f=880:r=48000 -t 6 -c:v libx264 -c:a aac -ac 2 b.mp4
//   ffmpeg -f lavfi -i smptebars=size=1280x720:rate=24 -t 5 -c:v libx264 c.mp4
// Run: node transition-spike.mjs <clip dir> <out.flv | signed rtmp:// url>
import { spawn, execFileSync } from 'node:child_process';
import { join } from 'node:path';

const dir = process.argv[2];
const out = process.argv[3]; // file path or rtmp:// url
const items = Array(3).fill(['a.mp4', 'b.mp4', 'c.mp4']).flat();

function hasAudio(file) {
  const r = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'a', '-show_entries', 'stream=index', '-of', 'csv=p=0', file]).toString().trim();
  return r.length > 0;
}

const sink = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'warning', '-y',
  '-re', '-readrate_initial_burst', '0', '-f', 'mpegts', '-i', 'pipe:0', '-c', 'copy', '-progress', 'pipe:2', '-f', 'flv', out], { stdio: ['pipe', 'inherit', 'pipe'] });
let sinkUs = 0; sink.stderr.on('data', (d) => { for (const m of d.toString().matchAll(/out_time_us=(\d+)/g)) sinkUs = Number(m[1]); });
setInterval(() => console.log('lag=' + ((Date.now() - t0) / 1000 - sinkUs / 1e6).toFixed(2)), 6000).unref();

let offset = 0;
const t0 = Date.now();

function feed(file) {
  return new Promise((resolve, reject) => {
    const audio = hasAudio(file);
    const args = ['-hide_banner', '-loglevel', 'error', '-i', file];
    if (!audio) args.push('-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo');
    args.push(
      '-map', '0:v:0', '-map', audio ? '0:a:0' : '1:a:0', '-shortest',
      '-vf', 'scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,fps=30,format=yuv420p,setsar=1',
      '-c:v', 'libx264', '-preset', 'veryfast', '-profile:v', 'high', '-g', '60', '-keyint_min', '60', '-sc_threshold', '0', '-b:v', '2500k',
      '-c:a', 'aac', '-ar', '48000', '-ac', '2', '-b:a', '128k',
      '-muxdelay', '0', '-muxpreload', '0', '-output_ts_offset', String(offset),
      '-progress', 'pipe:2', '-f', 'mpegts', 'pipe:1');
    const f = spawn('ffmpeg', args, { stdio: ['ignore', 'pipe', 'pipe'] });
    let lastUs = 0;
    f.stderr.on('data', (d) => {
      for (const m of d.toString().matchAll(/out_time_us=(\d+)/g)) lastUs = Number(m[1]);
    });
    f.stdout.pipe(sink.stdin, { end: false });
    f.on('exit', (code) => {
      if (code !== 0) return reject(new Error(`feeder ${file} exit ${code}`));
      console.log(`fed ${file} offset=${offset.toFixed(3)} dur=${(lastUs / 1e6).toFixed(3)} wall=${((Date.now() - t0) / 1000).toFixed(2)}`);
      offset += lastUs / 1e6 + 0.1;
      resolve();
    });
  });
}

for (const it of items) await feed(join(dir, it));
console.log(`done: media=${offset.toFixed(2)}s wall=${((Date.now() - t0) / 1000).toFixed(2)}s`);
sink.stdin.end();
await new Promise((r) => sink.on('exit', r)); console.log('sink exit wall=' + ((Date.now() - t0) / 1000).toFixed(2));
