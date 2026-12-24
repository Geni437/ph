// Awaken Reach WhatsApp: pure logic shared by reach-wa-send and
// reach-wa-webhook. No Deno or npm imports, so `node --test` can run it.

export const WA_SECRETS = [
  'WA_TOKEN',
  'WA_PHONE_NUMBER_ID',
  'WA_TEMPLATE_NAME',
  'WA_TEMPLATE_LANG',
  'WA_APP_SECRET',
  'WA_VERIFY_TOKEN',
] as const;

export const MAX_BODY = 1000;

export type WaState = 'queued' | 'sending' | 'sent' | 'delivered' | 'read' | 'failed';

export interface StatusUpdate {
  wamid: string;
  state: 'sent' | 'delivered' | 'read' | 'failed';
  error?: string;
}

/** The Cloud API request for the approved one-parameter template. */
/** Meta's own sample, used only for testing: fixed wording, no fill-in. */
const NO_FILL_IN = new Set(['hello_world']);

export function templatePayload(to: string, body: string, template: string, lang: string) {
  return {
    messaging_product: 'whatsapp',
    to: to.replace(/\D/g, ''),
    type: 'template',
    template: {
      name: template,
      language: { code: lang },
      ...(NO_FILL_IN.has(template)
        ? {}
        : { components: [{ type: 'body', parameters: [{ type: 'text', text: body }] }] }),
    },
  };
}

/**
 * Template parameters may not hold line breaks, tabs or 4+ spaces in a row.
 * Flattens them and caps the length (the app does the same first).
 */
export function cleanBody(s: string): string {
  const flat = s.replace(/[\n\r\t]+/g, ' ').replace(/ {2,}/g, ' ').trim();
  return Array.from(flat).slice(0, MAX_BODY).join('');
}

export function isConfigured(env: Record<string, string | undefined>): boolean {
  return WA_SECRETS.every((k) => (env[k] ?? '').trim() !== '');
}

const RANK: Record<string, number> = { queued: 0, sending: 1, sent: 2, delivered: 3, read: 4 };

/** Webhook updates arrive out of order: never step back; failed only replaces sent. */
export function canMove(from: string, to: string): boolean {
  if (to === 'failed') return from === 'sent' || from === 'sending' || from === 'queued';
  if (from === 'failed') return false;
  return (RANK[to] ?? -1) > (RANK[from] ?? -1);
}

/** Message status changes in a Meta webhook body. Anything else is ignored. */
export function statusUpdates(hook: unknown): StatusUpdate[] {
  const out: StatusUpdate[] = [];
  const entries = (hook as { entry?: unknown[] } | null)?.entry;
  if (!Array.isArray(entries)) return out;
  for (const entry of entries) {
    const changes = (entry as { changes?: unknown[] })?.changes;
    if (!Array.isArray(changes)) continue;
    for (const change of changes) {
      const statuses = (change as { value?: { statuses?: unknown[] } })?.value?.statuses;
      if (!Array.isArray(statuses)) continue;
      for (const st of statuses) {
        const s = st as { id?: string; status?: string; errors?: { title?: string; message?: string }[] };
        if (typeof s?.id !== 'string') continue;
        if (s.status === 'sent' || s.status === 'delivered' || s.status === 'read') {
          out.push({ wamid: s.id, state: s.status });
        } else if (s.status === 'failed') {
          const e = s.errors?.[0];
          out.push({ wamid: s.id, state: 'failed', error: e?.title ?? e?.message ?? 'Failed' });
        }
      }
    }
  }
  return out;
}

/** Checks Meta's `X-Hub-Signature-256: sha256=<hex>` header, in constant time. */
export async function verifySignature(
  rawBody: string,
  header: string | null,
  appSecret: string,
): Promise<boolean> {
  if (!header || !header.startsWith('sha256=') || !appSecret) return false;
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(appSecret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const mac = new Uint8Array(await crypto.subtle.sign('HMAC', key, enc.encode(rawBody)));
  const want = Array.from(mac, (b) => b.toString(16).padStart(2, '0')).join('');
  const got = header.slice('sha256='.length).toLowerCase();
  if (got.length !== want.length) return false;
  let diff = 0;
  for (let i = 0; i < want.length; i++) diff |= want.charCodeAt(i) ^ got.charCodeAt(i);
  return diff === 0;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * The app's id for one send, reused when it retries after a lost reply, so
 * the server can hand back the job it already made instead of a second one.
 */
export function clientIdOf(input: unknown): string | null {
  const v = (input as { clientId?: unknown } | null)?.clientId;
  return typeof v === 'string' && UUID.test(v) ? v.toLowerCase() : null;
}
