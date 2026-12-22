// Awaken Reach: send one message to many people on WhatsApp through the
// official Cloud API, using the church's approved one-parameter template.
//
//   POST {action:'status'}                 -> {configured}
//   POST {action:'send', clientId, items:[{e164,body}]} -> {jobId}, then sends in the background
//        (the same clientId again returns the same job: a retry never sends twice)
//   POST {action:'resume', jobId}          -> marks messages stuck in 'sending' as
//        failed ("Not sure it sent", never re-sent), then carries on with the queue
//
// Only follow-up team members and admins may send (it costs money). Each
// message is claimed with reach_wa_claim, which marks it 'sending' as it
// picks it, so a retry or an overlapping run never sends one twice.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';
import { cleanBody, clientIdOf, isConfigured, templatePayload } from '../_shared/reach_wa_core.ts';

declare const EdgeRuntime: { waitUntil(p: Promise<unknown>): void };

const RUN_MS = 120_000; // then hand over to a fresh run
const GAP_MS = 100;
const MAX_ITEMS = 2000;
const E164 = /^\+\d{8,15}$/;
const STUCK_AFTER = '5 minutes'; // one message takes seconds; a dead run leaves 'sending'

const env = (k: string) => Deno.env.get(k);
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

function waEnv(): Record<string, string | undefined> {
  return {
    WA_TOKEN: env('WA_TOKEN'),
    WA_PHONE_NUMBER_ID: env('WA_PHONE_NUMBER_ID'),
    WA_TEMPLATE_NAME: env('WA_TEMPLATE_NAME'),
    WA_TEMPLATE_LANG: env('WA_TEMPLATE_LANG'),
    WA_APP_SECRET: env('WA_APP_SECRET'),
    WA_VERIFY_TOKEN: env('WA_VERIFY_TOKEN'),
  };
}

/** The caller may send if `is_follow_up_member()` says so under their own JWT. */
async function isMember(req: Request): Promise<boolean> {
  const client = createClient(env('SUPABASE_URL')!, env('SUPABASE_ANON_KEY')!, {
    global: { headers: { Authorization: req.headers.get('Authorization')! } },
  });
  const { data, error } = await client.rpc('is_follow_up_member');
  return !error && data === true;
}

function isServiceCall(req: Request): boolean {
  const key = env('SUPABASE_SERVICE_ROLE_KEY');
  return !!key && req.headers.get('Authorization') === `Bearer ${key}`;
}

async function sendOne(to: string, body: string, e: Record<string, string | undefined>) {
  try {
    const res = await fetch(`https://graph.facebook.com/v21.0/${e.WA_PHONE_NUMBER_ID}/messages`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${e.WA_TOKEN}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(templatePayload(to, body, e.WA_TEMPLATE_NAME!, e.WA_TEMPLATE_LANG!)),
    });
    const json = await res.json().catch(() => ({}));
    const wamid = json?.messages?.[0]?.id;
    if (res.ok && typeof wamid === 'string') return { wamid };
    return { error: String(json?.error?.message ?? `WhatsApp said ${res.status}`) };
  } catch (_) {
    return { error: 'No answer from WhatsApp' };
  }
}

async function processJob(jobId: string) {
  const started = Date.now();
  const admin = createAdminClient();
  const e = waEnv();
  while (Date.now() - started < RUN_MS) {
    const { data, error } = await admin.rpc('reach_wa_claim', { job: jobId });
    if (error) {
      console.error('reach-wa-send claim', error.message);
      return;
    }
    const msg = (data as { id: number; e164: string; body: string }[] | null)?.[0];
    if (!msg) {
      await admin.from('reach_wa_jobs').update({ state: 'done' }).eq('id', jobId);
      return;
    }
    const r = await sendOne(msg.e164, msg.body, e);
    await admin
      .from('reach_wa_messages')
      .update(r.wamid ? { state: 'sent', wamid: r.wamid } : { state: 'failed', error: r.error })
      .eq('id', msg.id)
      .eq('state', 'sending');
    await sleep(GAP_MS);
  }
  // Out of time for this run: start a fresh one for the rest.
  await fetch(`${env('SUPABASE_URL')}/functions/v1/reach-wa-send`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${env('SUPABASE_SERVICE_ROLE_KEY')}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ action: 'resume', jobId }),
  }).catch((err) => console.error('reach-wa-send resume', String(err)));
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);
  const input = await req.json().catch(() => null);
  const action = input?.action;

  if (action === 'resume' && isServiceCall(req)) {
    if (typeof input.jobId !== 'string') return errorResponse('jobId required');
    EdgeRuntime.waitUntil(processJob(input.jobId));
    return jsonResponse({ ok: true });
  }

  const user = await getAuthenticatedUser(req);
  if (!user) return errorResponse('Unauthorized', 401);

  if (action === 'status') return jsonResponse({ configured: isConfigured(waEnv()) });

  if (!(await isMember(req))) return errorResponse('Not on the follow-up team', 403);
  if (!isConfigured(waEnv())) return errorResponse('not_configured', 409);
  const admin = createAdminClient();

  if (action === 'send') {
    const raw = Array.isArray(input.items) ? input.items : null;
    if (!raw || raw.length === 0) return errorResponse('No one to send to');
    if (raw.length > MAX_ITEMS) return errorResponse(`At most ${MAX_ITEMS} people at once`);
    const seen = new Set<string>();
    const items: { e164: string; body: string }[] = [];
    for (const it of raw) {
      const e164 = String(it?.e164 ?? '');
      const body = cleanBody(String(it?.body ?? ''));
      if (!E164.test(e164) || !body || seen.has(e164)) continue;
      seen.add(e164);
      items.push({ e164, body });
    }
    if (items.length === 0) return errorResponse('No valid numbers');
    const clientId = clientIdOf(input);
    const earlier = async () => {
      if (!clientId) return null;
      const { data } = await admin
        .from('reach_wa_jobs')
        .select('id, created_by')
        .eq('client_id', clientId)
        .maybeSingle();
      return data && data.created_by === user.id ? (data.id as string) : null;
    };
    const again = await earlier();
    if (again) return jsonResponse({ jobId: again });
    const { data: job, error: jobErr } = await admin
      .from('reach_wa_jobs')
      .insert({ created_by: user.id, total: items.length, client_id: clientId })
      .select('id')
      .single();
    if (jobErr) {
      // Two copies of one retry racing: the other one made the job.
      const raced = jobErr.code === '23505' ? await earlier() : null;
      if (raced) return jsonResponse({ jobId: raced });
      console.error('reach-wa-send job', jobErr.message);
      return errorResponse('Could not start the send', 500);
    }
    for (let i = 0; i < items.length; i += 500) {
      const { error } = await admin
        .from('reach_wa_messages')
        .insert(items.slice(i, i + 500).map((it) => ({ job_id: job.id, ...it })));
      if (error) {
        await admin.from('reach_wa_jobs').delete().eq('id', job.id);
        console.error('reach-wa-send messages', error.message);
        return errorResponse('Could not start the send', 500);
      }
    }
    EdgeRuntime.waitUntil(processJob(job.id));
    return jsonResponse({ jobId: job.id });
  }

  if (action === 'resume') {
    if (typeof input.jobId !== 'string') return errorResponse('jobId required');
    const { data: job } = await admin
      .from('reach_wa_jobs')
      .select('created_by')
      .eq('id', input.jobId)
      .maybeSingle();
    if (!job) return errorResponse('No such send', 404);
    const { data: me } = await admin.from('profiles').select('role').eq('id', user.id).maybeSingle();
    if (job.created_by !== user.id && me?.role !== 'admin') return errorResponse('Forbidden', 403);
    const { error: stuckErr } = await admin.rpc('reach_wa_fail_stuck', {
      job: input.jobId,
      older_than: STUCK_AFTER,
    });
    if (stuckErr) console.error('reach-wa-send stuck', stuckErr.message);
    await admin.from('reach_wa_jobs').update({ state: 'running' }).eq('id', input.jobId);
    EdgeRuntime.waitUntil(processJob(input.jobId));
    return jsonResponse({ ok: true });
  }

  return errorResponse('Unknown action');
});
