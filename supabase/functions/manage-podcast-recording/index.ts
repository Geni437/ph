// Starts/stops Agora Cloud Recording for a Live Podcast session and, on
// stop, publishes the recording as a new `sermons` row (`audio_url` =
// the recording, `is_live_recording = true`) so it joins the existing
// sermons/podcasts list — reusing that table rather than a parallel one.
//
// This is genuinely separate infrastructure from `mint-agora-token`:
// Cloud Recording authenticates with HTTP Basic Auth using an Agora
// *Customer ID/Secret* pair (from the Agora Console's RESTful API
// section — not the App ID/Certificate used for RTC join tokens), and
// it writes the recording to a customer-owned cloud storage bucket
// Agora supports directly (Amazon S3, Alibaba Cloud, Tencent Cloud,
// Qiniu, Microsoft Azure, or Google Cloud Storage — not Supabase
// Storage, which Agora Cloud Recording cannot write to directly).
//
// Required secrets before this actually works (none of these exist yet
// — `start` fails clearly with "Cloud Recording is not configured" until
// they're set):
//   AGORA_APP_ID, AGORA_APP_CERTIFICATE       (already used by mint-agora-token)
//   AGORA_CUSTOMER_ID, AGORA_CUSTOMER_SECRET  (Cloud Recording REST auth)
//   AGORA_RECORDING_STORAGE_VENDOR            (Agora's numeric vendor code, e.g. "1" for Amazon S3)
//   AGORA_RECORDING_STORAGE_REGION            (Agora's numeric region code for that vendor)
//   AGORA_RECORDING_STORAGE_BUCKET
//   AGORA_RECORDING_STORAGE_ACCESS_KEY
//   AGORA_RECORDING_STORAGE_SECRET_KEY
import { RtcTokenBuilder, RtcRole } from 'npm:agora-token@2';
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  action: 'start' | 'stop';
  sessionId: string;
}

// A fixed, dedicated numeric UID for the recording bot — distinct from
// any real member's Agora identity, which all join via string user
// accounts (see mint-agora-token). Cloud Recording requires a numeric
// UID, not a user account.
const RECORDING_BOT_UID = '999999';
const TOKEN_TTL_SECONDS = 60 * 60 * 6; // covers a long broadcast without a refresh flow.

function agoraAuthHeader(): string | null {
  const customerId = Deno.env.get('AGORA_CUSTOMER_ID');
  const customerSecret = Deno.env.get('AGORA_CUSTOMER_SECRET');
  if (!customerId || !customerSecret) return null;
  return `Basic ${btoa(`${customerId}:${customerSecret}`)}`;
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const user = await getAuthenticatedUser(req);
  if (!user) return errorResponse('Unauthorized', 401);

  const admin = createAdminClient();
  const { data: callerProfile } = await admin
    .from('profiles')
    .select('role')
    .eq('id', user.id)
    .maybeSingle();
  if (callerProfile?.role !== 'admin') return errorResponse('Forbidden', 403);

  let body: RequestBody;
  try {
    body = await req.json();
  } catch {
    return errorResponse('Invalid JSON body');
  }
  const { action, sessionId } = body;
  if (action !== 'start' && action !== 'stop') {
    return errorResponse('action must be "start" or "stop"');
  }
  if (!sessionId) return errorResponse('sessionId is required');

  const { data: session, error: sessionError } = await admin
    .from('live_podcast_sessions')
    .select('id, host_id, title, channel_name, status, recording_resource_id, recording_sid')
    .eq('id', sessionId)
    .maybeSingle();
  if (sessionError) return errorResponse(sessionError.message, 500);
  if (!session) return errorResponse('Podcast session not found', 404);

  const appId = Deno.env.get('AGORA_APP_ID');
  const appCertificate = Deno.env.get('AGORA_APP_CERTIFICATE');
  if (!appId || !appCertificate) return errorResponse('Agora is not configured', 500);

  const authHeader = agoraAuthHeader();
  if (!authHeader) return errorResponse('Cloud Recording is not configured', 500);

  if (action === 'start') {
    if (session.status === 'live') return errorResponse('This session is already live', 409);

    const vendor = Deno.env.get('AGORA_RECORDING_STORAGE_VENDOR');
    const region = Deno.env.get('AGORA_RECORDING_STORAGE_REGION');
    const bucket = Deno.env.get('AGORA_RECORDING_STORAGE_BUCKET');
    const accessKey = Deno.env.get('AGORA_RECORDING_STORAGE_ACCESS_KEY');
    const secretKey = Deno.env.get('AGORA_RECORDING_STORAGE_SECRET_KEY');
    if (!vendor || !region || !bucket || !accessKey || !secretKey) {
      return errorResponse('Cloud Recording storage is not configured', 500);
    }

    const recordingToken = RtcTokenBuilder.buildTokenWithUid(
      appId,
      appCertificate,
      session.channel_name,
      Number(RECORDING_BOT_UID),
      RtcRole.SUBSCRIBER,
      TOKEN_TTL_SECONDS,
      TOKEN_TTL_SECONDS,
    );

    const acquireResponse = await fetch(
      `https://api.agora.io/v1/apps/${appId}/cloud_recording/acquire`,
      {
        method: 'POST',
        headers: { Authorization: authHeader, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          cname: session.channel_name,
          uid: RECORDING_BOT_UID,
          clientRequest: { resourceExpiredHour: 24, scene: 0 },
        }),
      },
    );
    if (!acquireResponse.ok) {
      return errorResponse(`Cloud Recording acquire failed: ${await acquireResponse.text()}`, 502);
    }
    const { resourceId } = await acquireResponse.json();

    const startResponse = await fetch(
      `https://api.agora.io/v1/apps/${appId}/cloud_recording/resourceid/${resourceId}/mode/mix/start`,
      {
        method: 'POST',
        headers: { Authorization: authHeader, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          cname: session.channel_name,
          uid: RECORDING_BOT_UID,
          clientRequest: {
            token: recordingToken,
            recordingConfig: { channelType: 1, streamTypes: 0, audioProfile: 1 }, // streamTypes 0 = audio-only.
            storageConfig: {
              vendor: Number(vendor),
              region: Number(region),
              bucket,
              accessKey,
              secretKey,
              fileNamePrefix: ['podcasts', session.id],
            },
          },
        }),
      },
    );
    if (!startResponse.ok) {
      return errorResponse(`Cloud Recording start failed: ${await startResponse.text()}`, 502);
    }
    const { sid } = await startResponse.json();

    const { error: updateError } = await admin
      .from('live_podcast_sessions')
      .update({
        status: 'live',
        started_at: new Date().toISOString(),
        recording_resource_id: resourceId,
        recording_sid: sid,
      })
      .eq('id', session.id);
    if (updateError) return errorResponse(updateError.message, 500);

    return jsonResponse({ status: 'live' });
  }

  // action === 'stop'
  if (session.status !== 'live') return errorResponse('This session is not live', 409);
  if (!session.recording_resource_id || !session.recording_sid) {
    return errorResponse('This session has no active recording to stop', 409);
  }

  const stopResponse = await fetch(
    `https://api.agora.io/v1/apps/${appId}/cloud_recording/resourceid/${session.recording_resource_id}/sid/${session.recording_sid}/mode/mix/stop`,
    {
      method: 'POST',
      headers: { Authorization: authHeader, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        cname: session.channel_name,
        uid: RECORDING_BOT_UID,
        clientRequest: {},
      }),
    },
  );
  if (!stopResponse.ok) {
    return errorResponse(`Cloud Recording stop failed: ${await stopResponse.text()}`, 502);
  }
  const stopBody = await stopResponse.json();
  const fileList: Array<{ fileName: string }> | undefined =
    stopBody?.serverResponse?.fileList;
  const recordedFileName = fileList?.[0]?.fileName;

  let publishedSermonId: string | null = null;
  if (recordedFileName) {
    const bucket = Deno.env.get('AGORA_RECORDING_STORAGE_BUCKET');
    const region = Deno.env.get('AGORA_RECORDING_STORAGE_REGION');
    // Assumes an S3-compatible bucket URL shape — the vendor/region
    // numeric codes map to Agora's own vendor list, not AWS region
    // strings, so this is a reasonable default rather than a guaranteed
    // fit for every configured vendor; adjust if a non-S3 vendor is used.
    const audioUrl = `https://${bucket}.s3.amazonaws.com/${recordedFileName}`;

    const { data: sermon, error: sermonError } = await admin
      .from('sermons')
      .insert({
        title: session.title,
        audio_url: audioUrl,
        is_live_recording: true,
        published_at: new Date().toISOString(),
      })
      .select('id')
      .single();
    if (sermonError) return errorResponse(sermonError.message, 500);
    publishedSermonId = sermon.id;
    void region; // reserved for a future non-S3 URL-shape branch.
  }

  const { error: updateError } = await admin
    .from('live_podcast_sessions')
    .update({
      status: 'ended',
      ended_at: new Date().toISOString(),
      published_sermon_id: publishedSermonId,
    })
    .eq('id', session.id);
  if (updateError) return errorResponse(updateError.message, 500);

  return jsonResponse({ status: 'ended', publishedSermonId });
});
