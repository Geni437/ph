// Verifies a Google Play purchase server-side before recording it — the
// client reporting `PurchaseStatus.purchased` is not itself proof money
// moved, only Google's own purchase record is. Acknowledges the purchase
// too (required within 3 days or Google auto-refunds it), and is safe to
// call more than once for the same purchase (idempotent).
//
// Responses the app relies on: 401 sign in again; 402 Google hasn't
// confirmed payment (try later); 400/403/404/409 can never succeed for this
// purchase (the app stops retrying it).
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
  orderId?: string;
  obfuscatedExternalAccountId?: string;
}

interface SubscriptionPurchase {
  paymentState?: number; // 1 = received, 2 = free trial are both "paid"
  acknowledgementState: number;
  orderId?: string;
  obfuscatedExternalAccountId?: string;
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
  if (isSubscription !== (parsed.frequency !== 'one_time')) {
    return errorResponse('isSubscription does not match the product', 400);
  }

  const admin = createAdminClient();
  // A fund switched off after the member paid still gets the gift: the
  // money has been taken. Only a fund that doesn't exist is refused.
  const { data: fund, error: fundError } = await admin
    .from('funds')
    .select('id')
    .eq('id', fundId)
    .maybeSingle();
  if (fundError) return errorResponse(`Failed to look up fund: ${fundError.message}`, 500);
  if (!fund) return errorResponse('Unknown fund', 404);

  // A purchase belongs to whoever recorded it first (the buyer's own app
  // does so seconds after paying); nobody else can re-file it as theirs.
  for (const table of ['gifts', 'recurring_gifts']) {
    const { data: owner, error: ownerError } = await admin
      .from(table)
      .select('user_id')
      .eq('store_purchase_token', purchaseToken)
      .limit(1)
      .maybeSingle();
    if (ownerError) return errorResponse(`Failed to check purchase: ${ownerError.message}`, 500);
    if (owner && owner.user_id !== user.id) {
      return errorResponse('This purchase belongs to another member', 409);
    }
  }

  const path = isSubscription
    ? `/purchases/subscriptions/${productId}/tokens/${purchaseToken}`
    : `/purchases/products/${productId}/tokens/${purchaseToken}`;
  let purchase: ProductPurchase | SubscriptionPurchase;
  try {
    purchase = await googlePlayJson<ProductPurchase | SubscriptionPurchase>(path);
  } catch (error) {
    // Google answers 400/404 for a token it doesn't know for this product.
    const message = String(error);
    const unknown = /\((400|404|410)\)/.test(message);
    return errorResponse(message, unknown ? 404 : 502);
  }

  const paid = isSubscription
    ? [1, 2].includes((purchase as SubscriptionPurchase).paymentState ?? -1)
    : (purchase as ProductPurchase).purchaseState === 0;
  if (!paid) return errorResponse('Google has not confirmed this payment', 402);

  // The app stores the fund with the purchase (Play's obfuscated account
  // id), so the fund asked for here must be the one the member chose.
  if (purchase.obfuscatedExternalAccountId && purchase.obfuscatedExternalAccountId !== fundId) {
    return errorResponse('The fund does not match this purchase', 403);
  }

  if (purchase.acknowledgementState === 0) {
    await googlePlayJson(`${path}:acknowledge`, { method: 'POST' });
  }

  // License-test purchases can come without an order id.
  const orderId = purchase.orderId || purchaseToken;
  const gift = {
    user_id: user.id,
    fund_id: fundId,
    amount_cents: parsed.amountCents,
    currency: 'usd',
    store_platform: 'google',
    store_product_id: productId,
    store_purchase_token: purchaseToken,
    store_order_id: orderId,
    status: 'succeeded',
  };

  if (isSubscription) {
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
      return errorResponse(`Failed to record recurring gift: ${upsertError?.message}`, 500);
    }

    // The charge Google reports now (the first one, unless this is a late
    // confirmation); later renewals arrive through google-play-notifications.
    const { error: giftError } = await admin
      .from('gifts')
      .upsert({ ...gift, recurring_gift_id: recurringGift.id }, { onConflict: 'store_order_id' });
    if (giftError) return errorResponse(`Failed to record gift: ${giftError.message}`, 500);

    return jsonResponse({ success: true });
  }

  const { error: insertError } = await admin
    .from('gifts')
    .upsert(gift, { onConflict: 'store_order_id' });
  if (insertError) {
    return errorResponse(`Failed to record gift: ${insertError.message}`, 500);
  }

  return jsonResponse({ success: true });
});
