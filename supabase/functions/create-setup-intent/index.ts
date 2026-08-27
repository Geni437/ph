// Step one of recurring giving: creates (or reuses) a Stripe Customer and
// a SetupIntent so the client can confirm a payment method via
// `PaymentSheet` in setup mode, before `create-subscription` uses the
// resulting payment method to start billing.
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { createStripeClient } from '../_shared/stripe_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

Deno.serve(async (req) => {
  if (req.method !== 'POST') return errorResponse('Method not allowed', 405);

  const user = await getAuthenticatedUser(req);
  if (!user) return errorResponse('Unauthorized', 401);

  const stripe = createStripeClient();
  const admin = createAdminClient();

  // Reuse an existing Stripe Customer for this user if one already exists
  // from a prior recurring gift, rather than creating a duplicate.
  const { data: existingRecurringGift } = await admin
    .from('recurring_gifts')
    .select('stripe_customer_id')
    .eq('user_id', user.id)
    .limit(1)
    .maybeSingle();

  let customerId = existingRecurringGift?.stripe_customer_id;
  if (!customerId) {
    const customer = await stripe.customers.create({
      email: user.email,
      metadata: { userId: user.id },
    });
    customerId = customer.id;
  }

  const setupIntent = await stripe.setupIntents.create({
    customer: customerId,
    usage: 'off_session',
  });

  return jsonResponse({
    clientSecret: setupIntent.client_secret,
    customerId,
  });
});
