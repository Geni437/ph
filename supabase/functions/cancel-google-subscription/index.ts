// Cancels a member's own recurring gift. Google Play's cancel endpoint
// stops auto-renewal at the end of the current billing period -- it
// does not revoke access or refund immediately, the same "cancel, don't
// refund" semantics the old Stripe cancel-subscription function used.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { googlePlayJson } from '../_shared/google_play_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  recurringGiftId: string;
}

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

  const { recurringGiftId } = body;
  if (!recurringGiftId) return errorResponse('recurringGiftId is required');

  const admin = createAdminClient();
  const { data: recurringGift, error: fetchError } = await admin
    .from('recurring_gifts')
    .select('id, user_id, store_product_id, store_purchase_token, status')
    .eq('id', recurringGiftId)
    .single();

  if (fetchError || !recurringGift) return errorResponse('Recurring gift not found', 404);
  if (recurringGift.user_id !== user.id) return errorResponse('Forbidden', 403);
  if (recurringGift.status === 'canceled') return jsonResponse({ success: true });

  await googlePlayJson(
    `/purchases/subscriptions/${recurringGift.store_product_id}/tokens/${recurringGift.store_purchase_token}:cancel`,
    { method: 'POST' },
  );

  const { error: updateError } = await admin
    .from('recurring_gifts')
    .update({ status: 'canceled' })
    .eq('id', recurringGiftId);
  if (updateError) {
    return errorResponse(`Failed to update recurring gift: ${updateError.message}`, 500);
  }

  return jsonResponse({ success: true });
});
