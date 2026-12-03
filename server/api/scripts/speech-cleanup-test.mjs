// Checks the media items' "clean up speech" flag against a running dev API
// (scripts/dev-db.ts + `npm run dev`). Usage:
//   API_URL=http://127.0.0.1:3000 API_AUTH_TOKEN=<token> node scripts/speech-cleanup-test.mjs
const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const token = process.env.API_AUTH_TOKEN;
let failures = 0;

async function call(method, path, body) {
  const res = await fetch(`${api}${path}`, {
    method,
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return { status: res.status, json: res.status === 204 ? null : await res.json() };
}

function check(ok, label, detail) {
  if (ok) console.log(`ok   ${label}`);
  else {
    failures++;
    console.log(`FAIL ${label}: ${JSON.stringify(detail)}`);
  }
}

const sermon = await call('POST', '/api/media', { title: 'Speech test sermon', contentType: 'sermon' });
check(sermon.json?.speech_cleanup === true, 'a new sermon is cleaned up by default', sermon);

const track = await call('POST', '/api/media', { title: 'Speech test track', contentType: 'radio_track' });
check(track.json?.speech_cleanup === false, 'a new radio track is not', track);

const explicit = await call('POST', '/api/media', { title: 'Speech test override', contentType: 'sermon', speechCleanup: false });
check(explicit.json?.speech_cleanup === false, 'an explicit speechCleanup on create wins', explicit);

const on = await call('PATCH', `/api/media/${track.json.id}`, { speechCleanup: true });
check(on.json?.speech_cleanup === true, 'PATCH turns it on', on);

const kept = await call('PATCH', `/api/media/${track.json.id}`, { title: 'Renamed' });
check(kept.json?.speech_cleanup === true, 'a PATCH without it leaves it alone', kept);

const bad = await call('PATCH', `/api/media/${track.json.id}`, { speechCleanup: 'yes' });
check(bad.status === 400, 'a non-boolean is refused', bad);

for (const item of [sermon, track, explicit]) await call('DELETE', `/api/media/${item.json.id}`);
console.log(failures === 0 ? 'all ok' : `${failures} failed`);
process.exitCode = failures === 0 ? 0 : 1;
