// Captures a one-time PayPal order after the member approved it in the
// checkout WebView -- this is the actual point money moves.
// `paypal-webhook`'s PAYMENT.CAPTURE.COMPLETED event handles the same
// update idempotently as a backstop in case this call never happens
// (e.g. the app was killed right after approval).
import { createAdminClient, getAuthenticatedUser } from '../_shared/supabase_admin.ts';
import { paypalJson } from '../_shared/paypal_client.ts';
import { errorResponse, jsonResponse } from '../_shared/response.ts';

interface RequestBody {
  orderId: string;
}

interface PaypalCapture {
  status: string;
  purchase_units?: { payments?: { captures?: { id: string }[] } }[];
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
  const { orderId } = body;
  if (!orderId) return errorResponse('orderId is required');

  const admin = createAdminClient();
  const { data: gift, error: fetchError } = await admin
    .from('gifts')
    .select('id, user_id, status')
    .eq('paypal_order_id', orderId)
    .single();
  if (fetchError || !gift) return errorResponse('Gift not found', 404);
  if (gift.user_id !== user.id) return errorResponse('Forbidden', 403);
  if (gift.status === 'succeeded') return jsonResponse({ success: true });

  const capture = await paypalJson<PaypalCapture>(
    `/v2/checkout/orders/${orderId}/capture`,
    { method: 'POST' },
  );

  const captureId = capture.purchase_units?.[0]?.payments?.captures?.[0]?.id ?? null;
  const succeeded = capture.status === 'COMPLETED';

  const { error: updateError } = await admin
    .from('gifts')
    .update({ status: succeeded ? 'succeeded' : 'failed', paypal_capture_id: captureId })
    .eq('id', gift.id);
  if (updateError) {
    return errorResponse(`Failed to update gift: ${updateError.message}`, 500);
  }

  if (!succeeded) return errorResponse('PayPal capture was not completed', 402);
  return jsonResponse({ success: true });
});
