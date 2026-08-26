// Thin PayPal REST API v2 client. Mirrors stripe_client.ts's "one place
// owns the raw credentials" shape, but PayPal has no maintained
// Deno-native SDK, so this wraps `fetch` directly against PayPal's REST
// API instead of an `npm:` package import.

const PAYPAL_ENV = (Deno.env.get('PAYPAL_ENV') ?? 'sandbox').toLowerCase();
const PAYPAL_API_BASE = PAYPAL_ENV === 'live'
  ? 'https://api-m.paypal.com'
  : 'https://api-m.sandbox.paypal.com';

let cachedToken: { value: string; expiresAt: number } | null = null;

async function getAccessToken(): Promise<string> {
  if (cachedToken && cachedToken.expiresAt > Date.now()) return cachedToken.value;

  const clientId = Deno.env.get('PAYPAL_CLIENT_ID')!;
  const clientSecret = Deno.env.get('PAYPAL_CLIENT_SECRET')!;
  const credentials = btoa(`${clientId}:${clientSecret}`);

  const response = await fetch(`${PAYPAL_API_BASE}/v1/oauth2/token`, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${credentials}`,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: 'grant_type=client_credentials',
  });
  if (!response.ok) {
    throw new Error(`PayPal auth failed: ${response.status} ${await response.text()}`);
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

export async function paypalFetch(path: string, init: RequestInit = {}): Promise<Response> {
  const token = await getAccessToken();
  const headers = new Headers(init.headers);
  headers.set('Authorization', `Bearer ${token}`);
  if (init.body && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }
  return fetch(`${PAYPAL_API_BASE}${path}`, { ...init, headers });
}

/** Throws with PayPal's own error body if the response wasn't OK. */
export async function paypalJson<T>(path: string, init: RequestInit = {}): Promise<T> {
  const response = await paypalFetch(path, init);
  const text = await response.text();
  if (!response.ok) {
    throw new Error(`PayPal API error (${response.status}) on ${path}: ${text}`);
  }
  return text ? (JSON.parse(text) as T) : ({} as T);
}

// PaypalCheckoutScreen's WebView intercepts navigation to these paths
// before they ever load -- they only need to be real, working https URLs
// PayPal is willing to redirect the in-app browser to.
export function paypalReturnUrl(): string {
  return `${Deno.env.get('SUPABASE_URL')}/functions/v1/paypal-return`;
}

export function paypalCancelUrl(): string {
  return `${Deno.env.get('SUPABASE_URL')}/functions/v1/paypal-cancel`;
}

/** Converts integer cents to PayPal's required decimal-string amount format. */
export function centsToAmountString(amountCents: number): string {
  return (amountCents / 100).toFixed(2);
}
