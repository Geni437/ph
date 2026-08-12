// Creates a Stripe PaymentIntent for a one-time gift and inserts the
// matching `gifts` row as 'pending'. The row's status only ever moves to
// 'succeeded'/'failed' via `stripe-webhook` — never from this function or
// from the client — since a webhook is the only reliable confirmation
// that money actually moved.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { createStripeClient } from '../_shared/stripe_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  fundId: string;
  amountCents: number;
  currency?: string;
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

  const stripe = createStripeClient();
  const admin = createAdminClient();

  const { data: fund, error: fundError } = await admin
    .from('funds')
    .select('id, name')
    .eq('id', fundId)
    .eq('is_active', true)
    .single();
  if (fundError || !fund) return errorResponse('Unknown or inactive fund', 404);

  const paymentIntent = await stripe.paymentIntents.create({
    amount: amountCents,
    currency,
    automatic_payment_methods: { enabled: true },
    metadata: { userId: user.id, fundId, fundName: fund.name },
  });

  const { error: insertError } = await admin.from('gifts').insert({
    user_id: user.id,
    fund_id: fundId,
    amount_cents: amountCents,
    currency,
    stripe_payment_intent_id: paymentIntent.id,
    status: 'pending',
  });
  if (insertError) {
    return errorResponse(`Failed to record gift: ${insertError.message}`, 500);
  }

  return jsonResponse({ clientSecret: paymentIntent.client_secret });
});
