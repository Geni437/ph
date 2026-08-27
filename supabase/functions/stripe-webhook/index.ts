// The single source of truth for gift/subscription status. Verifies
// Stripe's signature (not a Supabase JWT — this endpoint has
// `verify_jwt = false` in config.toml, since Stripe calls it directly).
import Stripe from 'npm:stripe@17.4.0';
import { createAdminClient } from '../_shared/supabase_admin.ts';
import { createStripeClient } from '../_shared/stripe_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const signature = req.headers.get('Stripe-Signature');
  const webhookSecret = Deno.env.get('STRIPE_WEBHOOK_SECRET');
  if (!signature || !webhookSecret) return errorResponse('Missing signature', 400);

  const stripe = createStripeClient();
  const body = await req.text();

  let event: Stripe.Event;
  try {
    event = await stripe.webhooks.constructEventAsync(
      body,
      signature,
      webhookSecret,
      undefined,
      Stripe.createSubtleCryptoProvider(),
    );
  } catch (err) {
    return errorResponse(`Invalid signature: ${(err as Error).message}`, 400);
  }

  const admin = createAdminClient();

  switch (event.type) {
    case 'payment_intent.succeeded':
    case 'payment_intent.payment_failed': {
      const paymentIntent = event.data.object as Stripe.PaymentIntent;
      const status = event.type === 'payment_intent.succeeded' ? 'succeeded' : 'failed';
      await admin
        .from('gifts')
        .update({ status })
        .eq('stripe_payment_intent_id', paymentIntent.id);
      break;
    }

    case 'invoice.paid':
    case 'invoice.payment_failed': {
      const invoice = event.data.object as Stripe.Invoice;
      const subscriptionId = typeof invoice.subscription === 'string' ? invoice.subscription : invoice.subscription?.id;
      if (!subscriptionId) break;

      const { data: recurringGift } = await admin
        .from('recurring_gifts')
        .select('id, user_id, fund_id, currency')
        .eq('stripe_subscription_id', subscriptionId)
        .single();
      if (!recurringGift) break;

      const status = event.type === 'invoice.paid' ? 'succeeded' : 'failed';
      // Upsert on stripe_invoice_id: Stripe can resend the same event, and
      // this keeps the handler idempotent without a separate dedupe table.
      await admin.from('gifts').upsert(
        {
          user_id: recurringGift.user_id,
          fund_id: recurringGift.fund_id,
          recurring_gift_id: recurringGift.id,
          amount_cents: invoice.amount_paid || invoice.amount_due,
          currency: recurringGift.currency,
          stripe_invoice_id: invoice.id,
          status,
        },
        { onConflict: 'stripe_invoice_id' },
      );
      break;
    }

    case 'customer.subscription.deleted': {
      const subscription = event.data.object as Stripe.Subscription;
      await admin
        .from('recurring_gifts')
        .update({ status: 'canceled' })
        .eq('stripe_subscription_id', subscription.id);
      break;
    }

    default:
      // Unhandled event types are expected — Stripe sends many more event
      // categories than this integration cares about.
      break;
  }

  return jsonResponse({ received: true });
});
