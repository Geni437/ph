// Creates a PayPal order for a one-time gift (intent=CAPTURE) and inserts
// the matching `gifts` row as 'pending'. The row's status only ever moves
// to 'succeeded'/'failed' via `capture-paypal-order` (client-triggered,
// right after approval) or `paypal-webhook` (the durable backstop) --
// never from this function, since creating an order is not proof money
// moved.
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
}

interface PaypalOrder {
  id: string;
  links: { rel: string; href: string }[];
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

  const { fundId, amountCents, currency = 'usd' } = body;
  if (!fundId || !Number.isInteger(amountCents) || amountCents <= 0) {
    return errorResponse('fundId and a positive integer amountCents are required');
  }

  const admin = createAdminClient();
  const { data: fund, error: fundError } = await admin
    .from('funds')
    .select('id, name')
    .eq('id', fundId)
    .eq('is_active', true)
    .single();
  if (fundError || !fund) return errorResponse('Unknown or inactive fund', 404);

  const order = await paypalJson<PaypalOrder>('/v2/checkout/orders', {
    method: 'POST',
    body: JSON.stringify({
      intent: 'CAPTURE',
      purchase_units: [
        {
          custom_id: fundId,
          description: `${fund.name} — Gift`,
          amount: {
            currency_code: currency.toUpperCase(),
            value: centsToAmountString(amountCents),
          },
        },
      ],
      application_context: {
        brand_name: 'Kingdom Platform',
        shipping_preference: 'NO_SHIPPING',
        user_action: 'PAY_NOW',
        // Without this, PayPal defaults to a login/create-account page
        // first -- BILLING lands the payer straight on the "Pay with
        // Debit or Credit Card" guest checkout page instead.
        landing_page: 'BILLING',
        return_url: paypalReturnUrl(),
        cancel_url: paypalCancelUrl(),
      },
    }),
  });

  const approveUrl = order.links.find((l) => l.rel === 'approve')?.href;
  if (!approveUrl) return errorResponse('PayPal did not return an approval link', 500);

  const { error: insertError } = await admin.from('gifts').insert({
    user_id: user.id,
    fund_id: fundId,
    amount_cents: amountCents,
    currency,
    paypal_order_id: order.id,
    status: 'pending',
  });
  if (insertError) {
    return errorResponse(`Failed to record gift: ${insertError.message}`, 500);
  }

  return jsonResponse({ orderId: order.id, approveUrl });
});
