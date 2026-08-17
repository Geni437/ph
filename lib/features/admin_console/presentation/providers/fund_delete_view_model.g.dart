// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FundDeleteViewModel)
final fundDeleteViewModelProvider = FundDeleteViewModelFamily._();

final class FundDeleteViewModelProvider
    extends $NotifierProvider<FundDeleteViewModel, AsyncValue<void>> {
  FundDeleteViewModelProvider._({
    required FundDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fundDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fundDeleteViewModelHash();

  @override
  String toString() {
    return r'fundDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FundDeleteViewModel create() => FundDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FundDeleteViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fundDeleteViewModelHash() =>
    r'2f796fbeaaccbae64ab3d63bf44b4702c7c7af2b';

final class FundDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          FundDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  FundDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'fundDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FundDeleteViewModelProvider call(String fundId) =>
      FundDeleteViewModelProvider._(argument: fundId, from: this);

  @override
  String toString() => r'fundDeleteViewModelProvider';
}

abstract class _$FundDeleteViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get fundId => _$args;

  AsyncValue<void> build(String fundId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
