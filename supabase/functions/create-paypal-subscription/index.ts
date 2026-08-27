// Creates a PayPal billing Plan scoped to this exact (fund, amount,
// interval) combination -- gift amounts are member-chosen, not a fixed
// catalog, so a Product+Plan pair is created fresh per recurring gift
// rather than reused, mirroring create-subscription.ts's dynamic Stripe
// Product creation. The Subscription itself starts APPROVAL_PENDING; no
// `recurring_gifts` row is inserted here -- confirm-paypal-subscription
// inserts it once the member has actually approved. The gift's own
// details are encoded into `custom_id` (colon-delimited, well under
// PayPal's 127-char limit) rather than re-fetched from the Plan at
// confirm time, since confirm-paypal-subscription has no other way to
// know which member/fund/amount this subscription belongs to.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import {
  centsToAmountString,
  paypalCancelUrl,
  paypalJson,
  paypalReturnUrl,
} from '../_shared/paypal_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  fundId: string;
  amountCents: number;
  currency?: string;
  interval: 'weekly' | 'monthly';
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

  const { fundId, amountCents, currency = 'usd', interval } = body;
  if (
    !fundId ||
    !Number.isInteger(amountCents) ||
    amountCents <= 0 ||
    !['weekly', 'monthly'].includes(interval)
  ) {
    return errorResponse('fundId, a positive integer amountCents, and interval are required');
  }

  const admin = createAdminClient();
  const { data: fund, error: fundError } = await admin
    .from('funds')
    .select('id, name')
    .eq('id', fundId)
    .eq('is_active', true)
    .single();
  if (fundError || !fund) return errorResponse('Unknown or inactive fund', 404);

  const product = await paypalJson<{ id: string }>('/v1/catalogs/products', {
    method: 'POST',
    body: JSON.stringify({
      name: `${fund.name} — Recurring Gift`,
      type: 'SERVICE',
      category: 'CHARITY',
    }),
  });

  const plan = await paypalJson<{ id: string }>('/v1/billing/plans', {
    method: 'POST',
    body: JSON.stringify({
      product_id: product.id,
      name: `${fund.name} — ${interval}`,
      billing_cycles: [
        {
          frequency: {
            interval_unit: interval === 'weekly' ? 'WEEK' : 'MONTH',
            interval_count: 1,
          },
          tenure_type: 'REGULAR',
          sequence: 1,
          total_cycles: 0,
          pricing_scheme: {
            fixed_price: {
              value: centsToAmountString(amountCents),
              currency_code: currency.toUpperCase(),
            },
          },
        },
      ],
      payment_preferences: {
        auto_bill_outstanding: true,
        payment_failure_threshold: 3,
      },
    }),
  });

  const subscription = await paypalJson<{ id: string; links: { rel: string; href: string }[] }>(
    '/v1/billing/subscriptions',
    {
      method: 'POST',
      body: JSON.stringify({
        plan_id: plan.id,
        custom_id: `${user.id}:${fundId}:${amountCents}:${currency}:${interval}`,
        application_context: {
          brand_name: 'Kingdom Platform',
          shipping_preference: 'NO_SHIPPING',
          user_action: 'SUBSCRIBE_NOW',
          // See create-paypal-order.ts -- same guest-checkout landing
          // page preference. Recurring billing still generally needs a
          // PayPal account behind the card (see README's Known
          // Limitations note) but this keeps the two flows consistent
          // and helps in the cases PayPal does allow it.
          landing_page: 'BILLING',
          return_url: paypalReturnUrl(),
          cancel_url: paypalCancelUrl(),
        },
      }),
    },
  );

  const approveUrl = subscription.links.find((l) => l.rel === 'approve')?.href;
  if (!approveUrl) return errorResponse('PayPal did not return an approval link', 500);

  return jsonResponse({ subscriptionId: subscription.id, approveUrl });
});
