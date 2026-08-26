// Verifies a subscription is actually ACTIVE on PayPal's side before
// recording it -- the member's own return-URL redirect isn't proof by
// itself, only PayPal's own subscription status is. Decodes the gift's
// details back out of `custom_id`, set by create-paypal-subscription.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { paypalJson } from '../_shared/paypal_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  subscriptionId: string;
}

interface PaypalSubscription {
  id: string;
  status: string;
  custom_id?: string;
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
  const { subscriptionId } = body;
  if (!subscriptionId) return errorResponse('subscriptionId is required');

  const subscription = await paypalJson<PaypalSubscription>(
    `/v1/billing/subscriptions/${subscriptionId}`,
  );

  if (subscription.status !== 'ACTIVE') {
    return errorResponse(`Subscription is not active (status: ${subscription.status})`, 402);
  }

  const [customUserId, fundId, amountCentsRaw, currency, interval] =
    (subscription.custom_id ?? '').split(':');
  const amountCents = Number.parseInt(amountCentsRaw, 10);
  if (
    customUserId !== user.id ||
    !fundId ||
    !Number.isInteger(amountCents) ||
    !currency ||
    !['weekly', 'monthly'].includes(interval)
  ) {
    return errorResponse('Forbidden', 403);
  }

  const admin = createAdminClient();
  const { error: upsertError } = await admin.from('recurring_gifts').upsert(
    {
      user_id: user.id,
      fund_id: fundId,
      amount_cents: amountCents,
      currency,
      interval,
      paypal_subscription_id: subscription.id,
      status: 'active',
    },
    { onConflict: 'paypal_subscription_id' },
  );
  if (upsertError) {
    return errorResponse(`Failed to record recurring gift: ${upsertError.message}`, 500);
  }

  return jsonResponse({ success: true });
});
