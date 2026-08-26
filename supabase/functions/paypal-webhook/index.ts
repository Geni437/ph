// The durable source of truth for gift/subscription status, mirroring
// stripe-webhook.ts's role. Verifies PayPal's webhook signature via its
// own verification API (not a local HMAC check like Stripe's -- PayPal's
// webhook signing uses a rotating certificate PayPal hosts itself, so
// verification is delegated to PayPal's own endpoint rather than
// reimplemented locally). `verify_jwt = false` in config.toml -- PayPal
// calls this directly with no Supabase user JWT.
import { createAdminClient } from '../_shared/supabase_admin.ts';
import { paypalJson } from '../_shared/paypal_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const webhookId = Deno.env.get('PAYPAL_WEBHOOK_ID');
  if (!webhookId) return errorResponse('Webhook not configured', 500);

  const bodyText = await req.text();
  let webhookEvent: { event_type: string; resource: Record<string, unknown> };
  try {
    webhookEvent = JSON.parse(bodyText);
  } catch {
    return errorResponse('Invalid JSON body', 400);
  }

  const verification = await paypalJson<{ verification_status: string }>(
    '/v1/notifications/verify-webhook-signature',
    {
      method: 'POST',
      body: JSON.stringify({
        transmission_id: req.headers.get('paypal-transmission-id'),
        transmission_time: req.headers.get('paypal-transmission-time'),
        cert_url: req.headers.get('paypal-cert-url'),
        auth_algo: req.headers.get('paypal-auth-algo'),
        transmission_sig: req.headers.get('paypal-transmission-sig'),
        webhook_id: webhookId,
        webhook_event: webhookEvent,
      }),
    },
  );
  if (verification.verification_status !== 'SUCCESS') {
    return errorResponse('Invalid webhook signature', 400);
  }

  const admin = createAdminClient();

  switch (webhookEvent.event_type) {
    case 'PAYMENT.CAPTURE.COMPLETED':
    case 'PAYMENT.CAPTURE.DENIED': {
      const resource = webhookEvent.resource as {
        id: string;
        supplementary_data?: { related_ids?: { order_id?: string } };
      };
      const orderId = resource.supplementary_data?.related_ids?.order_id;
      if (!orderId) break;
      const status = webhookEvent.event_type === 'PAYMENT.CAPTURE.COMPLETED' ? 'succeeded' : 'failed';
      await admin
        .from('gifts')
        .update({ status, paypal_capture_id: resource.id })
        .eq('paypal_order_id', orderId);
      break;
    }

    case 'PAYMENT.SALE.COMPLETED': {
      const resource = webhookEvent.resource as {
        id: string;
        billing_agreement_id?: string;
        amount?: { total: string; currency: string };
      };
      const subscriptionId = resource.billing_agreement_id;
      if (!subscriptionId) break;

      const { data: recurringGift } = await admin
        .from('recurring_gifts')
        .select('id, user_id, fund_id, currency')
        .eq('paypal_subscription_id', subscriptionId)
        .single();
      if (!recurringGift) break;

      // Upsert on paypal_capture_id: PayPal can resend the same event,
      // and this keeps the handler idempotent without a separate dedupe
      // table -- same reasoning stripe-webhook.ts's invoice.paid upsert
      // uses.
      await admin.from('gifts').upsert(
        {
          user_id: recurringGift.user_id,
          fund_id: recurringGift.fund_id,
          recurring_gift_id: recurringGift.id,
          amount_cents: resource.amount
            ? Math.round(parseFloat(resource.amount.total) * 100)
            : 0,
          currency: recurringGift.currency,
          paypal_capture_id: resource.id,
          status: 'succeeded',
        },
        { onConflict: 'paypal_capture_id' },
      );
      break;
    }

    case 'BILLING.SUBSCRIPTION.CANCELLED':
    case 'BILLING.SUBSCRIPTION.SUSPENDED':
    case 'BILLING.SUBSCRIPTION.EXPIRED': {
      const resource = webhookEvent.resource as { id: string };
      await admin
        .from('recurring_gifts')
        .update({ status: 'canceled' })
        .eq('paypal_subscription_id', resource.id);
      break;
    }

    default:
      // Unhandled event types are expected -- PayPal sends many more
      // event categories than this integration cares about.
      break;
  }

  return jsonResponse({ received: true });
});
