import 'package:freezed_annotation/freezed_annotation.dart';

part 'paypal_checkout.freezed.dart';

/// [id] is a PayPal order id for a one-time gift, or a subscription id
/// for a recurring one — the client doesn't need to tell which, it just
/// carries whichever id back to the matching capture/confirm Edge
/// Function once [approveUrl] has been approved in the checkout WebView.
@freezed
sealed class PaypalCheckout with _$PaypalCheckout {
  const factory PaypalCheckout({
    required String id,
    required String approveUrl,
  }) = _PaypalCheckout;
}
