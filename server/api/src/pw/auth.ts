// Awaken Prayer Watch: verifies Supabase access tokens without a Supabase call
// per request. Order: test secret (NODE_ENV=test), the project's JWKS
// (asymmetric signing keys), else Supabase's /auth/v1/user, cached per token
// until it expires.
import { createHash, createHmac, createPublicKey, timingSafeEqual, verify, type KeyObject } from 'node:crypto';
import type { IncomingMessage } from 'node:http';
import type { FastifyRequest } from 'fastify';
import { config } from '../config.js';

export type PwUser = { userId: string; exp: number; token: string };

const b64json = (s: string) => JSON.parse(Buffer.from(s, 'base64url').toString('utf8'));

let jwks: { at: number; keys: Map<string, { key: KeyObject; alg: string }> } | null = null;
async function loadJwks() {
  if (jwks && Date.now() - jwks.at < 60 * 60 * 1000) return jwks.keys;
  const keys = new Map<string, { key: KeyObject; alg: string }>();
  try {
    if (config.supabaseUrl) {
      const res = await fetch(`${config.supabaseUrl}/auth/v1/.well-known/jwks.json`, {
        headers: config.supabaseAnonKey ? { apikey: config.supabaseAnonKey } : {},
        signal: AbortSignal.timeout(5000),
      });
      if (res.ok) {
        const body = (await res.json()) as { keys?: Array<Record<string, string>> };
        for (const k of body.keys ?? []) {
          if (!k.kid) continue;
          keys.set(k.kid, { key: createPublicKey({ key: k as never, format: 'jwk' }), alg: k.alg ?? (k.kty === 'EC' ? 'ES256' : 'RS256') });
        }
      }
    }
  } catch {
    // No keys: fall through to the /auth/v1/user check.
  }
  jwks = { at: Date.now(), keys };
  return keys;
}

const userCache = new Map<string, { userId: string; exp: number }>();
async function checkWithSupabase(token: string, exp: number): Promise<string | null> {
  const hash = createHash('sha256').update(token).digest('hex');
  const hit = userCache.get(hash);
  if (hit) return hit.userId;
  if (!config.supabaseUrl || !config.supabaseAnonKey) return null;
  try {
    const res = await fetch(`${config.supabaseUrl}/auth/v1/user`, {
      headers: { apikey: config.supabaseAnonKey, authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(5000),
    });
    if (!res.ok) return null;
    const user = (await res.json()) as { id?: string };
    if (!user.id) return null;
    if (userCache.size > 5000) userCache.clear();
    userCache.set(hash, { userId: user.id, exp });
    return user.id;
  } catch {
    return null;
  }
}

export async function verifySupabaseToken(token: string): Promise<PwUser | null> {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  let head: { alg?: string; kid?: string };
  let body: { sub?: string; exp?: number };
  try {
    head = b64json(parts[0]);
    body = b64json(parts[1]);
  } catch {
    return null;
  }
  if (!body.sub || !body.exp || body.exp <= Math.floor(Date.now() / 1000)) return null;
  const signed = Buffer.from(`${parts[0]}.${parts[1]}`);
  const sig = Buffer.from(parts[2], 'base64url');

  if (config.pwTestJwtSecret && head.alg === 'HS256') {
    const expected = createHmac('sha256', config.pwTestJwtSecret).update(signed).digest();
    return expected.length === sig.length && timingSafeEqual(expected, sig) ? { userId: body.sub, exp: body.exp, token } : null;
  }
  if (head.kid && head.alg !== 'HS256') {
    const k = (await loadJwks()).get(head.kid);
    if (k) {
      const ok = head.alg === 'ES256'
        ? verify('sha256', signed, { key: k.key, dsaEncoding: 'ieee-p1363' }, sig)
        : verify('sha256', signed, k.key, sig);
      return ok ? { userId: body.sub, exp: body.exp, token } : null;
    }
  }
  const userId = await checkWithSupabase(token, body.exp);
  return userId === body.sub ? { userId, exp: body.exp, token } : null;
}

export function bearerFrom(req: IncomingMessage | FastifyRequest): string | null {
  const header = req.headers.authorization;
  const m = header ? /^bearer (.+)$/i.exec(header) : null;
  if (m) return m[1];
  const url = new URL(req.url ?? '/', 'http://x');
  return url.searchParams.get('access_token');
}

const adminCache = new Map<string, { at: number; admin: boolean }>();
export async function isAdmin(user: PwUser): Promise<boolean> {
  if (config.pwTestJwtSecret) {
    return (process.env.PW_TEST_ADMINS ?? '').split(',').includes(user.userId);
  }
  const hit = adminCache.get(user.userId);
  if (hit && Date.now() - hit.at < 5 * 60 * 1000) return hit.admin;
  let admin = false;
  try {
    const res = await fetch(`${config.supabaseUrl}/rest/v1/profiles?id=eq.${encodeURIComponent(user.userId)}&select=role`, {
      headers: { apikey: config.supabaseAnonKey ?? '', authorization: `Bearer ${user.token}` },
      signal: AbortSignal.timeout(5000),
    });
    if (res.ok) admin = ((await res.json()) as Array<{ role?: string }>)[0]?.role === 'admin';
  } catch {
    admin = false;
  }
  adminCache.set(user.userId, { at: Date.now(), admin });
  return admin;
}

/** Fastify helper: the signed-in member, or a 401 already sent. */
export async function requireMember(request: FastifyRequest, reply: { code: (n: number) => { send: (b: unknown) => unknown } }): Promise<PwUser | null> {
  const tok = bearerFrom(request);
  const user = tok ? await verifySupabaseToken(tok) : null;
  if (!user) {
    reply.code(401).send({ error: 'Sign in again' });
    return null;
  }
  return user;
}
