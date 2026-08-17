// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_focus_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PrayerFocusDeleteViewModel)
final prayerFocusDeleteViewModelProvider = PrayerFocusDeleteViewModelFamily._();

final class PrayerFocusDeleteViewModelProvider
    extends $NotifierProvider<PrayerFocusDeleteViewModel, AsyncValue<void>> {
  PrayerFocusDeleteViewModelProvider._({
    required PrayerFocusDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'prayerFocusDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$prayerFocusDeleteViewModelHash();

  @override
  String toString() {
    return r'prayerFocusDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PrayerFocusDeleteViewModel create() => PrayerFocusDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PrayerFocusDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$prayerFocusDeleteViewModelHash() =>
    r'7149395456ab9c16466426953f89e215fb25ebec';

final class PrayerFocusDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          PrayerFocusDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  PrayerFocusDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'prayerFocusDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PrayerFocusDeleteViewModelProvider call(String focusId) =>
      PrayerFocusDeleteViewModelProvider._(argument: focusId, from: this);

  @override
  String toString() => r'prayerFocusDeleteViewModelProvider';
}

abstract class _$PrayerFocusDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get focusId => _$args;

  AsyncValue<void> build(String focusId);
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
