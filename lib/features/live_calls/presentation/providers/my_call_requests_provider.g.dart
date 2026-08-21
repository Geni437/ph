// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_call_requests_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in member's own requests, every status — the My Calls
/// screen partitions by [CallRequestX.stage] client-side.

@ProviderFor(myCallRequests)
final myCallRequestsProvider = MyCallRequestsFamily._();

/// The signed-in member's own requests, every status — the My Calls
/// screen partitions by [CallRequestX.stage] client-side.

final class MyCallRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CallRequest>>,
          List<CallRequest>,
          FutureOr<List<CallRequest>>
        >
    with
        $FutureModifier<List<CallRequest>>,
        $FutureProvider<List<CallRequest>> {
  /// The signed-in member's own requests, every status — the My Calls
  /// screen partitions by [CallRequestX.stage] client-side.
  MyCallRequestsProvider._({
    required MyCallRequestsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myCallRequestsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myCallRequestsHash();

  @override
  String toString() {
    return r'myCallRequestsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CallRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CallRequest>> create(Ref ref) {
    final argument = this.argument as String;
    return myCallRequests(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyCallRequestsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myCallRequestsHash() => r'e8504a968beb7ee869072158160bcc43f757df0f';

/// The signed-in member's own requests, every status — the My Calls
/// screen partitions by [CallRequestX.stage] client-side.

final class MyCallRequestsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CallRequest>>, String> {
  MyCallRequestsFamily._()
    : super(
        retry: null,
        name: r'myCallRequestsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in member's own requests, every status — the My Calls
  /// screen partitions by [CallRequestX.stage] client-side.

  MyCallRequestsProvider call(String userId) =>
      MyCallRequestsProvider._(argument: userId, from: this);

  @override
  String toString() => r'myCallRequestsProvider';
}
