// Shared helpers for the Prayer Watch server test scripts.
import { createHmac } from 'node:crypto';

export const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
export const secret = process.env.PW_TEST_JWT_SECRET ?? 'test-secret';
let failures = 0;
export const check = (ok, label, detail = '') => {
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${detail ? ` ${detail}` : ''}`);
};
export const done = () => {
  console.log(failures ? `${failures} FAILED` : 'all ok');
  process.exitCode = failures ? 1 : 0;
  setTimeout(() => process.exit(process.exitCode), 200).unref();
};
const b64 = (o) => Buffer.from(typeof o === 'string' ? o : JSON.stringify(o)).toString('base64url');
/** HS256 Supabase-style access token. */
export function token(sub, { expIn = 3600 } = {}) {
  const head = b64({ alg: 'HS256', typ: 'JWT' });
  const body = b64({ sub, role: 'authenticated', exp: Math.floor(Date.now() / 1000) + expIn });
  const sig = createHmac('sha256', secret).update(`${head}.${body}`).digest('base64url');
  return `${head}.${body}.${sig}`;
}
export async function get(path, tok) {
  const res = await fetch(`${api}${path}`, { headers: tok ? { authorization: `Bearer ${tok}` } : {} });
  const text = await res.text();
  let body = null;
  try { body = text ? JSON.parse(text) : null; } catch { body = text; }
  return { status: res.status, body };
}
