// Academy uploads: the media API accepts content type 'study' and the DB
// constraint (db/init/013) stores it. Run: bash scripts/pw-test-run.sh scripts/study-type-test.mjs
const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
let failures = 0;
const check = (ok, label, detail = '') => {
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${detail ? ` ${detail}` : ''}`);
};
const post = async (body) => {
  const res = await fetch(`${api}/api/media`, {
    method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(body),
  });
  return { status: res.status, body: await res.json() };
};
const made = await post({ title: 'Day 1 teaching', contentType: 'study' });
check(made.status === 201 && made.body.content_type === 'study', 'creates a study item', `${made.status} ${JSON.stringify(made.body)}`);
check((await post({ title: 'x', contentType: 'nope' })).status === 400, 'still refuses an unknown type');
if (made.status === 201) await fetch(`${api}/api/media/${made.body.id}`, { method: 'DELETE' });
process.exitCode = failures ? 1 : 0;
setTimeout(() => process.exit(process.exitCode), 200).unref();
