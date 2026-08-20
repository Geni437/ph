// Mints a short-lived Agora RTC join token. The App Certificate is a
// secret that must never ship client-side, so every join goes through
// here — this function is also the actual authorization boundary for who
// may enter a given call's room, deliberately stricter than the
// dashboard's admin-wide RLS visibility on `call_requests`/`group_calls`
// (any admin can see a request on the dashboard; only the assigned admin
// or the requester may mint a token to join that specific room).
import { RtcRole, RtcTokenBuilder } from 'npm:agora-token@2';
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  callType: '1on1' | 'group';
  callId: string;
}

const TOKEN_TTL_SECONDS = 60 * 60 * 4; // 4 hours — generous enough to cover a long pastoral call or session without needing a refresh flow yet.

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const user = await getAuthenticatedUser(req);
  if (!user) return errorResponse('Unauthorized', 401);

  let body: RequestBody;
  try {
    body = await req.json();
  } catch {
    return errorResponse('Invalid JSON body');
  }

  const { callType, callId } = body;
  if (callType !== '1on1' && callType !== 'group') {
    return errorResponse('callType must be "1on1" or "group"');
  }
  if (!callId) return errorResponse('callId is required');

  const admin = createAdminClient();

  let channelName: string;

  if (callType === '1on1') {
    const { data: call, error } = await admin
      .from('call_requests')
      .select('id, requester_id, assigned_admin_id, status, call_ended_at')
      .eq('id', callId)
      .maybeSingle();
    if (error) return errorResponse(error.message, 500);
    if (!call) return errorResponse('Call request not found', 404);
    if (call.status !== 'approved') return errorResponse('This call has not been approved yet', 403);
    if (user.id !== call.requester_id && user.id !== call.assigned_admin_id) {
      return errorResponse('You are not part of this call', 403);
    }
    if (call.call_ended_at) return errorResponse('This call has already ended', 409);

    channelName = `1on1-${call.id}`;
  } else {
    const { data: session, error } = await admin
      .from('group_calls')
      .select('id, status, call_ended_at')
      .eq('id', callId)
      .maybeSingle();
    if (error) return errorResponse(error.message, 500);
    if (!session) return errorResponse('Group session not found', 404);
    if (session.status === 'cancelled') return errorResponse('This session was cancelled', 403);
    if (session.call_ended_at) return errorResponse('This session has already ended', 409);

    const { data: callerProfile } = await admin
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .maybeSingle();
    const isHostAdmin = callerProfile?.role === 'admin';

    if (!isHostAdmin) {
      const { data: participant, error: participantError } = await admin
        .from('group_call_participants')
        .select('status')
        .eq('group_call_id', session.id)
        .eq('user_id', user.id)
        .maybeSingle();
      if (participantError) return errorResponse(participantError.message, 500);
      if (participant?.status !== 'approved') {
        return errorResponse('You are not an approved participant of this session', 403);
      }
    }

    channelName = `group-${session.id}`;
  }

  const appId = Deno.env.get('AGORA_APP_ID');
  const appCertificate = Deno.env.get('AGORA_APP_CERTIFICATE');
  if (!appId || !appCertificate) return errorResponse('Agora is not configured', 500);

  const token = RtcTokenBuilder.buildTokenWithUserAccount(
    appId,
    appCertificate,
    channelName,
    user.id,
    RtcRole.PUBLISHER,
    TOKEN_TTL_SECONDS,
    TOKEN_TTL_SECONDS,
  );

  return jsonResponse({ token, channelName });
});
