// Verifies a Google Play purchase server-side before recording it — the
// client reporting `PurchaseStatus.purchased` is not itself proof money
// moved, only Google's own purchase record is. Acknowledges the purchase
// too (required within 3 days or Google auto-refunds it), and is safe to
// call more than once for the same purchase (idempotent).
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { googlePlayJson, parseGivingProductId } from '../_shared/google_play_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  productId: string;
  purchaseToken: string;
  fundId: string;
  isSubscription: boolean;
}

interface ProductPurchase {
  purchaseState: number; // 0 = purchased, 1 = canceled, 2 = pending
  acknowledgementState: number; // 0 = not acknowledged, 1 = acknowledged
}

interface SubscriptionPurchase {
  paymentState?: number; // 1 = received, 2 = free trial are both "paid"
  acknowledgementState: number;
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

  const { productId, purchaseToken, fundId, isSubscription } = body;
  if (!productId || !purchaseToken || !fundId) {
    return errorResponse('productId, purchaseToken, and fundId are required');
  }

  const parsed = parseGivingProductId(productId);
  if (!parsed) return errorResponse('Unknown product id', 400);

  const admin = createAdminClient();
  const { data: fund, error: fundError } = await admin
    .from('funds')
    .select('id')
    .eq('id', fundId)
    .eq('is_active', true)
    .single();
  if (fundError || !fund) return errorResponse('Unknown or inactive fund', 404);

  if (isSubscription) {
    const subscription = await googlePlayJson<SubscriptionPurchase>(
      `/purchases/subscriptions/${productId}/tokens/${purchaseToken}`,
    );
    const paid = subscription.paymentState === 1 || subscription.paymentState === 2;
    if (!paid) return errorResponse('Subscription is not in a paid state', 402);

    if (subscription.acknowledgementState === 0) {
      await googlePlayJson(
        `/purchases/subscriptions/${productId}/tokens/${purchaseToken}:acknowledge`,
        { method: 'POST' },
      );
    }

    const { data: recurringGift, error: upsertError } = await admin
      .from('recurring_gifts')
      .upsert(
        {
          user_id: user.id,
          fund_id: fundId,
          amount_cents: parsed.amountCents,
          currency: 'usd',
          interval: parsed.frequency,
          store_platform: 'google',
          store_product_id: productId,
          store_purchase_token: purchaseToken,
          status: 'active',
        },
        { onConflict: 'store_purchase_token' },
      )
      .select('id')
      .single();
    if (upsertError || !recurringGift) {
      return errorResponse(
        `Failed to record recurring gift: ${upsertError?.message}`,
        500,
      );
    }

    // The first charge of this subscription. Every renewal after this
    // one needs Real-time Developer Notifications wired up to produce a
    // new `gifts` row automatically -- not yet built, see README.
    await admin.from('gifts').upsert(
      {
        user_id: user.id,
        fund_id: fundId,
        recurring_gift_id: recurringGift.id,
        amount_cents: parsed.amountCents,
        currency: 'usd',
        store_platform: 'google',
        store_product_id: productId,
        store_purchase_token: purchaseToken,
        status: 'succeeded',
      },
      { onConflict: 'store_purchase_token' },
    );

    return jsonResponse({ success: true });
  }

  const purchase = await googlePlayJson<ProductPurchase>(
    `/purchases/products/${productId}/tokens/${purchaseToken}`,
  );
  if (purchase.purchaseState !== 0) {
    return errorResponse('Purchase was not completed', 402);
  }

  if (purchase.acknowledgementState === 0) {
    await googlePlayJson(
      `/purchases/products/${productId}/tokens/${purchaseToken}:acknowledge`,
      { method: 'POST' },
    );
  }

  const { error: insertError } = await admin.from('gifts').upsert(
    {
      user_id: user.id,
      fund_id: fundId,
      amount_cents: parsed.amountCents,
      currency: 'usd',
      store_platform: 'google',
      store_product_id: productId,
      store_purchase_token: purchaseToken,
      status: 'succeeded',
    },
    { onConflict: 'store_purchase_token' },
  );
  if (insertError) {
    return errorResponse(`Failed to record gift: ${insertError.message}`, 500);
  }

  return jsonResponse({ success: true });
});
