// Google Play Real-time Developer Notifications, pushed by Google Cloud
// Pub/Sub. Records every renewal of a weekly/monthly gift as its own gift,
// keeps recurring_gifts.status in step with Google, and marks refunded
// charges. Setup: supabase/functions/README.md ("Renewals").
//
// Pub/Sub can't send a Supabase sign-in, so this function is deployed with
// verify_jwt off and checks a shared secret in its URL instead
// (?token=<RTDN_SHARED_SECRET>). Nothing in a notification is trusted on its
// own: a charge is recorded only after Google's API confirms it.
//
// Reply 2xx when a message is handled or deliberately ignored; anything
// else makes Pub/Sub deliver it again later.
import { createAdminClient } from '../_shared/supabase_admin.ts';
import { googlePlayJson } from '../_shared/google_play_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

// https://developer.android.com/google/play/billing/rtdn-reference
const RECOVERED = 1;
const RENEWED = 2;
const CANCELED = 3;
const ON_HOLD = 5;
const RESTARTED = 7;
const PAUSED = 10;
const REVOKED = 12;
const EXPIRED = 13;

interface DeveloperNotification {
  packageName?: string;
  subscriptionNotification?: {
    notificationType: number;
    purchaseToken: string;
    subscriptionId: string;
  };
  voidedPurchaseNotification?: {
    purchaseToken: string;
    orderId: string;
    productType: number;
  };
  testNotification?: unknown;
}

interface SubscriptionPurchase {
  paymentState?: number; // 1 = received, 2 = free trial
  orderId?: string;
}

function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const secret = Deno.env.get('RTDN_SHARED_SECRET');
  if (!secret) return errorResponse('Notifications are not configured', 503);
  const token = new URL(req.url).searchParams.get('token') ?? '';
  if (!timingSafeEqual(token, secret)) return errorResponse('Forbidden', 403);

  let notification: DeveloperNotification;
  try {
    const envelope = await req.json();
    notification = JSON.parse(atob(envelope.message.data));
  } catch {
    // Malformed: acknowledge so Pub/Sub doesn't redeliver it forever.
    return jsonResponse({ ignored: 'unreadable message' });
  }

  const packageName = Deno.env.get('GOOGLE_PLAY_PACKAGE_NAME');
  if (notification.packageName && notification.packageName !== packageName) {
    return jsonResponse({ ignored: 'other app' });
  }
  if (notification.testNotification) return jsonResponse({ ok: 'test' });

  const admin = createAdminClient();

  const voided = notification.voidedPurchaseNotification;
  if (voided) {
    const { error } = await admin
      .from('gifts')
      .update({ status: 'refunded' })
      .eq('store_order_id', voided.orderId || voided.purchaseToken);
    if (error) return errorResponse(`Failed to mark refund: ${error.message}`, 500);
    return jsonResponse({ ok: 'refund recorded' });
  }

  const sub = notification.subscriptionNotification;
  if (!sub) return jsonResponse({ ignored: 'not a subscription notification' });

  const { data: recurring, error: findError } = await admin
    .from('recurring_gifts')
    .select('id, user_id, fund_id, amount_cents, currency, store_product_id, status')
    .eq('store_purchase_token', sub.purchaseToken)
    .maybeSingle();
  if (findError) return errorResponse(`Failed to find recurring gift: ${findError.message}`, 500);
  // Not recorded yet: the member's app records the first charge itself
  // (verify-google-purchase), and later renewals will find it.
  if (!recurring) return jsonResponse({ ignored: 'unknown subscription' });

  const setStatus = async (status: 'active' | 'paused' | 'canceled') => {
    if (recurring.status === status) return null;
    const { error } = await admin.from('recurring_gifts').update({ status }).eq('id', recurring.id);
    return error;
  };

  switch (sub.notificationType) {
    case RENEWED:
    case RECOVERED:
    case RESTARTED: {
      const purchase = await googlePlayJson<SubscriptionPurchase>(
        `/purchases/subscriptions/${sub.subscriptionId}/tokens/${sub.purchaseToken}`,
      );
      const paid = purchase.paymentState === 1 || purchase.paymentState === 2;
      if (paid && purchase.orderId) {
        // Upsert on the order id: a redelivered notification records nothing twice.
        const { error } = await admin.from('gifts').upsert(
          {
            user_id: recurring.user_id,
            fund_id: recurring.fund_id,
            recurring_gift_id: recurring.id,
            amount_cents: recurring.amount_cents,
            currency: recurring.currency,
            store_platform: 'google',
            store_product_id: recurring.store_product_id,
            store_purchase_token: sub.purchaseToken,
            store_order_id: purchase.orderId,
            status: 'succeeded',
          },
          { onConflict: 'store_order_id' },
        );
        if (error) return errorResponse(`Failed to record renewal: ${error.message}`, 500);
      }
      const error = await setStatus('active');
      if (error) return errorResponse(error.message, 500);
      return jsonResponse({ ok: paid ? 'renewal recorded' : 'not paid yet' });
    }
    case ON_HOLD:
    case PAUSED: {
      const error = await setStatus('paused');
      if (error) return errorResponse(error.message, 500);
      return jsonResponse({ ok: 'paused' });
    }
    case CANCELED:
    case REVOKED:
    case EXPIRED: {
      const error = await setStatus('canceled');
      if (error) return errorResponse(error.message, 500);
      return jsonResponse({ ok: 'canceled' });
    }
    default:
      return jsonResponse({ ignored: `type ${sub.notificationType}` });
  }
});
