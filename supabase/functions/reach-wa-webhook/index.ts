// Awaken Reach: Meta's WhatsApp webhook. Deployed with --no-verify-jwt;
// requests are trusted only with a valid X-Hub-Signature-256.
//   GET  ?hub.mode=subscribe&hub.verify_token=…&hub.challenge=…  (Meta's setup check)
//   POST message status changes -> reach_wa_messages.state, never stepping back
import { createAdminClient } from '../_shared/supabase_admin.ts';
import { canMove, statusUpdates, verifySignature } from '../_shared/reach_wa_core.ts';

Deno.serve(async (req) => {
  const verifyToken = Deno.env.get('WA_VERIFY_TOKEN') ?? '';
  const appSecret = Deno.env.get('WA_APP_SECRET') ?? '';

  if (req.method === 'GET') {
    const q = new URL(req.url).searchParams;
    if (verifyToken && q.get('hub.mode') === 'subscribe' && q.get('hub.verify_token') === verifyToken) {
      return new Response(q.get('hub.challenge') ?? '', { status: 200 });
    }
    return new Response('Forbidden', { status: 403 });
  }
  if (req.method !== 'POST') return new Response('Method not allowed', { status: 405 });

  const raw = await req.text();
  if (!(await verifySignature(raw, req.headers.get('X-Hub-Signature-256'), appSecret))) {
    return new Response('Bad signature', { status: 401 });
  }
  let hook: unknown = null;
  try {
    hook = JSON.parse(raw);
  } catch (_) {
    return new Response('ok', { status: 200 });
  }

  const admin = createAdminClient();
  for (const u of statusUpdates(hook)) {
    const { data: row } = await admin
      .from('reach_wa_messages')
      .select('id, state')
      .eq('wamid', u.wamid)
      .maybeSingle();
    if (!row || !canMove(row.state, u.state)) continue;
    await admin
      .from('reach_wa_messages')
      .update(u.state === 'failed' ? { state: 'failed', error: u.error ?? 'Failed' } : { state: u.state })
      .eq('id', row.id)
      .eq('state', row.state);
  }
  // Always 200 once signed, or Meta retries the same batch.
  return new Response('ok', { status: 200 });
});
