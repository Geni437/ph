// See paypal-return/index.ts -- same fallback-landing-page reasoning,
// for the cancel path instead.
Deno.serve(
  () =>
    new Response(
      '<html><body style="font-family: sans-serif; text-align: center; padding-top: 4rem;">' +
        '<p>Checkout canceled. You can return to the app.</p></body></html>',
      { headers: { 'Content-Type': 'text/html' } },
    ),
);
