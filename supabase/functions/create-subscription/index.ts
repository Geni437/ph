// Creates a Stripe Subscription with a dynamic `price_data` amount — no
// pre-created Stripe Price objects needed since gift amounts are
// member-chosen, not fixed catalog prices. Expects a Customer and a
// confirmed payment method already set up by `create-setup-intent` +
// `PaymentSheet` — this function only starts the billing.
import type Stripe from 'npm:stripe@17.4.0';
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { createStripeClient } from '../_shared/stripe_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  fundId: string;
  amountCents: number;
  currency?: string;
  interval: 'weekly' | 'monthly';
  customerId: string;
  paymentMethodId: string;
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

  const { fundId, amountCents, currency = 'usd', interval, customerId, paymentMethodId } = body;
  if (
    !fundId ||
    !Number.isInteger(amountCents) ||
    amountCents <= 0 ||
    !['weekly', 'monthly'].includes(interval) ||
    !customerId ||
    !paymentMethodId
  ) {
    return errorResponse(
      'fundId, a positive integer amountCents, interval, customerId, and paymentMethodId are required',
    );
  }

  const stripe = createStripeClient();
  const admin = createAdminClient();

  const { data: fund, error: fundError } = await admin
    .from('funds')
    .select('id, name')
    .eq('id', fundId)
    .eq('is_active', true)
    .single();
  if (fundError || !fund) return errorResponse('Unknown or inactive fund', 404);

  await stripe.customers.update(customerId, {
    invoice_settings: { default_payment_method: paymentMethodId },
  });

  // Subscriptions' `price_data` only accepts an existing `product` id —
  // unlike PaymentIntents, it has no inline `product_data` shorthand — so
  // a Product is created per recurring gift to carry the fund's name.
  const product = await stripe.products.create({
    name: `${fund.name} — Recurring Gift`,
  });

  const subscription = await stripe.subscriptions.create({
    customer: customerId,
    items: [
      {
        price_data: {
          currency,
          unit_amount: amountCents,
          recurring: { interval: interval === 'weekly' ? 'week' : 'month' },
          product: product.id,
        },
      },
    ],
    default_payment_method: paymentMethodId,
    metadata: { userId: user.id, fundId },
    expand: ['latest_invoice.payment_intent'],
  });

  const { error: insertError } = await admin.from('recurring_gifts').insert({
    user_id: user.id,
    fund_id: fundId,
    amount_cents: amountCents,
    currency,
    interval,
    stripe_customer_id: customerId,
    stripe_subscription_id: subscription.id,
    status: 'active',
  });
  if (insertError) {
    return errorResponse(`Failed to record recurring gift: ${insertError.message}`, 500);
  }

  // If the first invoice needs further authentication (e.g. 3-D Secure),
  // its PaymentIntent's client_secret lets the client complete that step;
  // null when the first charge succeeded outright.
  const latestInvoice = subscription.latest_invoice as Stripe.Invoice | null;
  const paymentIntent = latestInvoice?.payment_intent as Stripe.PaymentIntent | null;

  return jsonResponse({
    subscriptionId: subscription.id,
    status: subscription.status,
    clientSecret: paymentIntent?.client_secret ?? null,
  });
});
