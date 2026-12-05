// Anything deleted in the admin app must be gone from the server, and nothing
// an upload leaves behind may pile up. Runs against a dev API whose cleanup
// sweep runs every 2 s:
//   (scripts/dev-db.ts) + UPLOAD_SWEEP_INTERVAL_MS=2000 MEDIA_STORAGE_DIR=<dir> npx tsx src/index.ts
//   API_URL=http://127.0.0.1:3000 API_AUTH_TOKEN=<token> MEDIA_STORAGE_DIR=<dir> node scripts/upload-cleanup-test.mjs
import { spawn, spawnSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { existsSync, readdirSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const token = process.env.API_AUTH_TOKEN;
const storage = process.env.MEDIA_STORAGE_DIR;
const ffmpeg = process.env.FFMPEG_PATH ?? 'ffmpeg';
const uploadsDir = join(storage, 'uploads');
const filesDir = join(storage, 'files');
const auth = token ? { authorization: `Bearer ${token}` } : {};
const tus = { ...auth, 'tus-resumable': '1.0.0' };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (ok, label, detail) => {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${ok || detail === undefined ? '' : `: ${JSON.stringify(detail)}`}`);
  if (!ok) failures++;
};
/** Waits up to `ms` for `pred` to hold (the sweep runs every 2 s). */
const eventually = async (pred, ms = 8000) => {
  for (let t = 0; t < ms; t += 250) {
    if (await pred()) return true;
    await sleep(250);
  }
  return pred();
};
const b64 = (s) => Buffer.from(s).toString('base64');

async function createItem(title, contentType = 'radio_track') {
  const res = await fetch(`${api}/api/media`, {
    method: 'POST',
    headers: { ...auth, 'content-type': 'application/json' },
    body: JSON.stringify({ title, contentType }),
  });
  return (await res.json()).id;
}
async function createUpload(itemId, length, filename = 'x.mp3') {
  const res = await fetch(`${api}/uploads`, {
    method: 'POST',
    headers: {
      ...tus,
      'upload-length': String(length),
      'upload-metadata': `mediaItemId ${b64(itemId)},filename ${b64(filename)},filetype ${b64('audio/mpeg')}`,
    },
  });
  const location = res.headers.get('location');
  return { url: location.startsWith('http') ? location : `${api}${location}`, id: location.split('/').pop() };
}
const patch = (url, offset, body) =>
  fetch(url, {
    method: 'PATCH',
    headers: { ...tus, 'upload-offset': String(offset), 'content-type': 'application/offset+octet-stream' },
    body,
    duplex: 'half',
  });
const del = (id) => fetch(`${api}/api/media/${id}`, { method: 'DELETE', headers: auth });
const filesOf = (itemId) => readdirSync(filesDir).filter((f) => f.startsWith(itemId));

// 1. Deleting an item stops its upload: the partial file goes, and the app's
//    next chunk (or status check) is refused instead of bringing it back.
{
  const item = await createItem('Deleted while uploading');
  const up = await createUpload(item, 3 * 1024 * 1024);
  const first = await patch(up.url, 0, Buffer.alloc(1024 * 1024, 1));
  check(first.status === 204, 'the first chunk is accepted', first.status);
  check((await del(item)).status === 204, 'the item is deleted');
  check(await eventually(() => !existsSync(join(uploadsDir, up.id)) && !existsSync(join(uploadsDir, `${up.id}.json`))),
    'its partial upload is removed from the server');
  const next = await patch(up.url, 1024 * 1024, Buffer.alloc(1024 * 1024, 1));
  check(next.status === 404 || next.status === 410, 'the next chunk is refused', next.status);
  const head = await fetch(up.url, { method: 'HEAD', headers: tus });
  check(head.status === 404 || head.status === 410, 'and so is the status check', head.status);
  check(!existsSync(join(uploadsDir, up.id)), 'and the refused chunk did not bring the file back');
}

// 2. Deleted while its last chunk is still arriving: the finished file must
//    not appear in the library's storage.
{
  const item = await createItem('Deleted mid-chunk');
  const size = 512 * 1024;
  const up = await createUpload(item, size);
  let push;
  const body = new ReadableStream({ start: (c) => { push = c; } });
  const sending = patch(up.url, 0, body).then((r) => r.status, () => 'aborted');
  push.enqueue(new Uint8Array(size / 2));
  await sleep(500);
  const deleted = await del(item);
  check(deleted.status === 204, 'the item is deleted while a chunk is arriving', deleted.status);
  push.enqueue(new Uint8Array(size / 2));
  push.close();
  console.log(`     the in-flight chunk ended with ${await sending}`);
  check(await eventually(() => filesOf(item).length === 0 && !existsSync(join(uploadsDir, up.id))),
    'no file of the deleted item is left (finished or partial)', filesOf(item));
}

// 3. A finished upload leaves nothing behind in the upload folder.
const tone = join(tmpdir(), `cleanup-tone-${process.pid}.mp3`);
spawnSync(ffmpeg, ['-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'sine=frequency=440:duration=30', '-b:a', '64k', tone]);
const toneBytes = (await import('node:fs')).readFileSync(tone);
const keep = await createItem('Kept track');
{
  const up = await createUpload(keep, toneBytes.length);
  const done = await patch(up.url, 0, toneBytes);
  check(done.status === 204, 'a whole upload is accepted', done.status);
  check(await eventually(() => !existsSync(join(uploadsDir, up.id)) && !existsSync(join(uploadsDir, `${up.id}.json`)), 3000),
    'and its upload-folder leftovers are removed');
  check(filesOf(keep).length === 1, 'the finished file is in storage', filesOf(keep));
}

// 4. The sweep removes what nothing points at, and only that.
{
  const old = Date.now() / 1000 - 3600;
  const orphan = join(filesDir, `${randomUUID()}.mp3`);
  writeFileSync(orphan, 'x');
  utimesSync(orphan, old, old);
  const orphanDir = join(filesDir, randomUUID());
  (await import('node:fs')).mkdirSync(join(orphanDir, 'hls'), { recursive: true });
  utimesSync(orphanDir, old, old);
  // An upload finishing right now: its file exists a moment before its row points at it.
  const finishing = await createItem('Finishing upload');
  const fresh = join(filesDir, `${finishing}.mp3`);
  writeFileSync(fresh, 'x');
  // The file a replacement superseded, which couldn't be removed at the time.
  const replaced = join(filesDir, `${keep}-1.mp3`);
  writeFileSync(replaced, 'x');
  utimesSync(replaced, old, old);
  // A file of a deleted item is removed however new it is.
  const deletedNew = join(filesDir, `${randomUUID()}.mp3`);
  writeFileSync(deletedNew, 'x');
  const stray = join(uploadsDir, 'stray0123456789abcdef');
  writeFileSync(stray, 'partial');
  writeFileSync(`${stray}.json`, JSON.stringify({ id: 'stray0123456789abcdef', size: 100, offset: 7, metadata: { mediaItemId: randomUUID() }, creation_date: new Date().toISOString() }));
  check(await eventually(() => !existsSync(orphan) && !existsSync(orphanDir)), 'an old file and folder with no media item are removed');
  check(await eventually(() => !existsSync(deletedNew)), 'a new file with no media item is removed too');
  check(await eventually(() => !existsSync(replaced)), 'an old file its item no longer uses is removed');
  check(await eventually(() => !existsSync(stray) && !existsSync(`${stray}.json`)), 'a partial upload for a missing item is removed');
  check(existsSync(fresh), 'a brand-new file is left alone (it may be finishing right now)');
  check(filesOf(keep).length === 1, 'a library file is left alone', filesOf(keep));
}

// 5. A track deleted while the radio has it open: the delete succeeds and the
//    file goes as soon as the radio lets go of it.
{
  const [file] = filesOf(keep);
  const path = join(filesDir, file);
  const reader = spawn(ffmpeg, ['-loglevel', 'error', '-re', '-i', path, '-f', 'null', '-'], { stdio: 'ignore' });
  await sleep(1500);
  check((await del(keep)).status === 204, 'a track on air can be deleted');
  console.log(`     while it is open the file is ${existsSync(path) ? 'still there (locked)' : 'already gone'}`);
  reader.kill();
  check(await eventually(() => !existsSync(path)), 'its file is removed once it is free');
}

console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exit(failures ? 1 : 0);
