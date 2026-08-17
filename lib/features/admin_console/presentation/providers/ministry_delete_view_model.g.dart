// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministry_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MinistryDeleteViewModel)
final ministryDeleteViewModelProvider = MinistryDeleteViewModelFamily._();

final class MinistryDeleteViewModelProvider
    extends $NotifierProvider<MinistryDeleteViewModel, AsyncValue<void>> {
  MinistryDeleteViewModelProvider._({
    required MinistryDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'ministryDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ministryDeleteViewModelHash();

  @override
  String toString() {
    return r'ministryDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MinistryDeleteViewModel create() => MinistryDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MinistryDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ministryDeleteViewModelHash() =>
    r'ef3d6b5c74acada421bf529ae8a394dbf37cbc48';

final class MinistryDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          MinistryDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  MinistryDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'ministryDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MinistryDeleteViewModelProvider call(String ministryId) =>
      MinistryDeleteViewModelProvider._(argument: ministryId, from: this);

  @override
  String toString() => r'ministryDeleteViewModelProvider';
}

abstract class _$MinistryDeleteViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get ministryId => _$args;

  AsyncValue<void> build(String ministryId);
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
