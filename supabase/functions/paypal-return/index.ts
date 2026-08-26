// A fallback landing page -- PaypalCheckoutScreen's WebView intercepts
// navigation to this URL before it ever loads (see `_returnUrlMarker` in
// paypal_checkout_screen.dart), so this almost never actually renders.
// Exists only so the URL PayPal redirects the in-app browser to is a
// real, working page if interception is ever missed. `verify_jwt =
// false` in config.toml -- PayPal's redirect carries no Supabase JWT.
Deno.serve(
  () =>
    new Response(
      '<html><body style="font-family: sans-serif; text-align: center; padding-top: 4rem;">' +
        '<p>You can return to the app.</p></body></html>',
      { headers: { 'Content-Type': 'text/html' } },
    ),
);
