// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sermon_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by sermon id, so one row's delete can show a loading
/// state without freezing every other row's delete button too.

@ProviderFor(SermonDeleteViewModel)
final sermonDeleteViewModelProvider = SermonDeleteViewModelFamily._();

/// Family-keyed by sermon id, so one row's delete can show a loading
/// state without freezing every other row's delete button too.
final class SermonDeleteViewModelProvider
    extends $NotifierProvider<SermonDeleteViewModel, AsyncValue<void>> {
  /// Family-keyed by sermon id, so one row's delete can show a loading
  /// state without freezing every other row's delete button too.
  SermonDeleteViewModelProvider._({
    required SermonDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sermonDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sermonDeleteViewModelHash();

  @override
  String toString() {
    return r'sermonDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SermonDeleteViewModel create() => SermonDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SermonDeleteViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sermonDeleteViewModelHash() =>
    r'7733dcf1a70e4aaff661aa550ca3426f6126581a';

/// Family-keyed by sermon id, so one row's delete can show a loading
/// state without freezing every other row's delete button too.

final class SermonDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          SermonDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  SermonDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'sermonDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by sermon id, so one row's delete can show a loading
  /// state without freezing every other row's delete button too.

  SermonDeleteViewModelProvider call(String sermonId) =>
      SermonDeleteViewModelProvider._(argument: sermonId, from: this);

  @override
  String toString() => r'sermonDeleteViewModelProvider';
}

/// Family-keyed by sermon id, so one row's delete can show a loading
/// state without freezing every other row's delete button too.

abstract class _$SermonDeleteViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get sermonId => _$args;

  AsyncValue<void> build(String sermonId);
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
