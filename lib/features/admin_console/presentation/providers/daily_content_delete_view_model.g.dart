// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_content_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DailyContentDeleteViewModel)
final dailyContentDeleteViewModelProvider =
    DailyContentDeleteViewModelFamily._();

final class DailyContentDeleteViewModelProvider
    extends $NotifierProvider<DailyContentDeleteViewModel, AsyncValue<void>> {
  DailyContentDeleteViewModelProvider._({
    required DailyContentDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'dailyContentDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dailyContentDeleteViewModelHash();

  @override
  String toString() {
    return r'dailyContentDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DailyContentDeleteViewModel create() => DailyContentDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DailyContentDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dailyContentDeleteViewModelHash() =>
    r'48b0a0837f27e7cf260f3b15c9593b457b0e3594';

final class DailyContentDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          DailyContentDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  DailyContentDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'dailyContentDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DailyContentDeleteViewModelProvider call(String contentId) =>
      DailyContentDeleteViewModelProvider._(argument: contentId, from: this);

  @override
  String toString() => r'dailyContentDeleteViewModelProvider';
}

abstract class _$DailyContentDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get contentId => _$args;

  AsyncValue<void> build(String contentId);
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
