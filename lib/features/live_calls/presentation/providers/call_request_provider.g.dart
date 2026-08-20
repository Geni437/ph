// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_request_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One request by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending the
/// call), same polling convention `call_session_controller` uses.

@ProviderFor(callRequest)
final callRequestProvider = CallRequestFamily._();

/// One request by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending the
/// call), same polling convention `call_session_controller` uses.

final class CallRequestProvider
    extends
        $FunctionalProvider<
          AsyncValue<CallRequest>,
          CallRequest,
          FutureOr<CallRequest>
        >
    with $FutureModifier<CallRequest>, $FutureProvider<CallRequest> {
  /// One request by id, family-keyed — the detail and in-call screens
  /// re-fetch this to notice status changes (e.g. the host ending the
  /// call), same polling convention `call_session_controller` uses.
  CallRequestProvider._({
    required CallRequestFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'callRequestProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$callRequestHash();

  @override
  String toString() {
    return r'callRequestProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<CallRequest> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CallRequest> create(Ref ref) {
    final argument = this.argument as String;
    return callRequest(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CallRequestProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$callRequestHash() => r'e971b3bef4afe3a7b5df5f473dced61f3e96a7ec';

/// One request by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending the
/// call), same polling convention `call_session_controller` uses.

final class CallRequestFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CallRequest>, String> {
  CallRequestFamily._()
    : super(
        retry: null,
        name: r'callRequestProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One request by id, family-keyed — the detail and in-call screens
  /// re-fetch this to notice status changes (e.g. the host ending the
  /// call), same polling convention `call_session_controller` uses.

  CallRequestProvider call(String requestId) =>
      CallRequestProvider._(argument: requestId, from: this);

  @override
  String toString() => r'callRequestProvider';
}
