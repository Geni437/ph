import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/paypal_checkout.dart';

/// PayPal has no in-app native equivalent of Stripe's `PaymentSheet` —
/// approval happens on a PayPal-hosted page. This screen just shows that
/// page in a `WebView` and watches for the return/cancel redirect PayPal
/// sends once the member finishes, without ever letting either page
/// actually load — `onNavigationRequest` intercepts it before the
/// request goes out. Pops `true` on approval, `false` on cancel or if
/// the member closes the screen manually.
class PaypalCheckoutScreen extends StatefulWidget {
  const PaypalCheckoutScreen({required this.checkout, super.key});

  final PaypalCheckout checkout;

  @override
  State<PaypalCheckoutScreen> createState() => _PaypalCheckoutScreenState();
}

/// Must match the `return_url`/`cancel_url` paths the
/// `create-paypal-order`/`create-paypal-subscription` Edge Functions set
/// in `application_context` — see `supabase/functions/_shared/paypal_client.ts`.
const String _returnUrlMarker = '/paypal-return';
const String _cancelUrlMarker = '/paypal-cancel';

class _PaypalCheckoutScreenState extends State<PaypalCheckoutScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _resolved = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(
      _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),
          onNavigationRequest: (request) {
            if (request.url.contains(_returnUrlMarker)) {
              _resolve(true);
              return NavigationDecision.prevent;
            }
            if (request.url.contains(_cancelUrlMarker)) {
              _resolve(false);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      ),
    );
    unawaited(_controller.loadRequest(Uri.parse(widget.checkout.approveUrl)));
  }

  void _resolve(bool approved) {
    if (_resolved) return;
    _resolved = true;
    Navigator.of(context).pop(approved);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _resolve(false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PayPal Checkout'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _resolve(false),
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.md),
                child: LinearProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
