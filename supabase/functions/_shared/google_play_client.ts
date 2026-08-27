// Thin Google Play Developer API client, authenticated via a service
// account's key (no npm package — signs the OAuth2 JWT assertion
// directly with the Web Crypto API, same "no maintained Deno-native
// SDK" reasoning paypal_client.ts used for PayPal).

const ANDROID_PUBLISHER_SCOPE = 'https://www.googleapis.com/auth/androidpublisher';
const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const API_BASE = 'https://androidpublisher.googleapis.com/androidpublisher/v3';

let cachedToken: { value: string; expiresAt: number } | null = null;

function pemToArrayBuffer(pem: string): ArrayBuffer {
  const base64 = pem
    .replace(/-----BEGIN PRIVATE KEY-----/, '')
    .replace(/-----END PRIVATE KEY-----/, '')
    .replace(/\s+/g, '');
  const binary = atob(base64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes.buffer;
}

function base64url(input: ArrayBuffer | string): string {
  const bytes = typeof input === 'string'
    ? new TextEncoder().encode(input)
    : new Uint8Array(input);
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function getAccessToken(): Promise<string> {
  if (cachedToken && cachedToken.expiresAt > Date.now()) return cachedToken.value;

  const clientEmail = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_EMAIL')!;
  // Env vars can't hold real newlines cleanly, so the key is stored with
  // literal `\n` sequences and un-escaped here.
  const privateKeyPem = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY')!.replace(/\\n/g, '\n');

  const now = Math.floor(Date.now() / 1000);
  const header = { alg: 'RS256', typ: 'JWT' };
  const claims = {
    iss: clientEmail,
    scope: ANDROID_PUBLISHER_SCOPE,
    aud: TOKEN_URL,
    iat: now,
    exp: now + 3600,
  };
  const unsigned = `${base64url(JSON.stringify(header))}.${base64url(JSON.stringify(claims))}`;

  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToArrayBuffer(privateKeyPem),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(unsigned),
  );
  const jwt = `${unsigned}.${base64url(signature)}`;

  const response = await fetch(TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  });
  if (!response.ok) {
    throw new Error(`Google auth failed: ${response.status} ${await response.text()}`);
  }
  const data = await response.json();
  // Cached with a 60s safety margin so a near-expiry token is never
  // reused right up to the wire.
  cachedToken = {
    value: data.access_token,
    expiresAt: Date.now() + (data.expires_in - 60) * 1000,
  };
  return cachedToken.value;
}

/** `path` is relative to `.../androidpublisher/v3/applications/{packageName}`. */
export async function googlePlayJson<T>(path: string, init: RequestInit = {}): Promise<T> {
  const token = await getAccessToken();
  const packageName = Deno.env.get('GOOGLE_PLAY_PACKAGE_NAME')!;
  const headers = new Headers(init.headers);
  headers.set('Authorization', `Bearer ${token}`);
  if (init.body && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }
  const response = await fetch(`${API_BASE}/applications/${packageName}${path}`, {
    ...init,
    headers,
  });
  const text = await response.text();
  if (!response.ok) {
    throw new Error(`Google Play API error (${response.status}) on ${path}: ${text}`);
  }
  return text ? (JSON.parse(text) as T) : ({} as T);
}

/**
 * Every product id follows `gift_<one_time|weekly|monthly>_<amountCents>`
 * (see `GivingProductCatalog` on the client) — the source of truth for
 * price is still whatever's configured in Play Console, this just
 * recovers the frequency/amount label encoded in the id itself, so
 * verification doesn't need a second API call to look either up.
 */
export function parseGivingProductId(
  productId: string,
): { frequency: 'one_time' | 'weekly' | 'monthly'; amountCents: number } | null {
  const match = /^gift_(one_time|weekly|monthly)_(\d+)$/.exec(productId);
  if (!match) return null;
  return {
    frequency: match[1] as 'one_time' | 'weekly' | 'monthly',
    amountCents: Number.parseInt(match[2], 10),
  };
}
