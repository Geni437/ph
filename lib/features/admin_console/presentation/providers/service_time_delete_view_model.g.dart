// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_time_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ServiceTimeDeleteViewModel)
final serviceTimeDeleteViewModelProvider = ServiceTimeDeleteViewModelFamily._();

final class ServiceTimeDeleteViewModelProvider
    extends $NotifierProvider<ServiceTimeDeleteViewModel, AsyncValue<void>> {
  ServiceTimeDeleteViewModelProvider._({
    required ServiceTimeDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'serviceTimeDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serviceTimeDeleteViewModelHash();

  @override
  String toString() {
    return r'serviceTimeDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ServiceTimeDeleteViewModel create() => ServiceTimeDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ServiceTimeDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serviceTimeDeleteViewModelHash() =>
    r'cd2b9892370e56db17a0cae4eeecbfe71c9ae69b';

final class ServiceTimeDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ServiceTimeDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  ServiceTimeDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'serviceTimeDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ServiceTimeDeleteViewModelProvider call(String serviceTimeId) =>
      ServiceTimeDeleteViewModelProvider._(argument: serviceTimeId, from: this);

  @override
  String toString() => r'serviceTimeDeleteViewModelProvider';
}

abstract class _$ServiceTimeDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get serviceTimeId => _$args;

  AsyncValue<void> build(String serviceTimeId);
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
