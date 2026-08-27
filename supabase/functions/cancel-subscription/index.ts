// Cancels a member's own recurring gift immediately (not at period end —
// simplest, most predictable behavior for a "stop my recurring gift"
// action). `customer.subscription.deleted` also updates `recurring_gifts`
// independently, so this stays correct even if Stripe's dashboard is used
// to cancel instead of this function.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { createStripeClient } from '../_shared/stripe_client.ts';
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
    .select('id, user_id, stripe_subscription_id, status')
    .eq('id', recurringGiftId)
    .single();

  if (fetchError || !recurringGift) return errorResponse('Recurring gift not found', 404);
  if (recurringGift.user_id !== user.id) return errorResponse('Forbidden', 403);
  if (recurringGift.status === 'canceled') return jsonResponse({ success: true });

  const stripe = createStripeClient();
  await stripe.subscriptions.cancel(recurringGift.stripe_subscription_id);

  const { error: updateError } = await admin
    .from('recurring_gifts')
    .update({ status: 'canceled' })
    .eq('id', recurringGiftId);
  if (updateError) {
    return errorResponse(`Failed to update recurring gift: ${updateError.message}`, 500);
  }

  return jsonResponse({ success: true });
});
