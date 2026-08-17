// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by notification id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.

@ProviderFor(NotificationDeleteViewModel)
final notificationDeleteViewModelProvider =
    NotificationDeleteViewModelFamily._();

/// Family-keyed by notification id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.
final class NotificationDeleteViewModelProvider
    extends $NotifierProvider<NotificationDeleteViewModel, AsyncValue<void>> {
  /// Family-keyed by notification id, so one row's delete can show a
  /// loading state without freezing every other row's delete button too.
  NotificationDeleteViewModelProvider._({
    required NotificationDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'notificationDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$notificationDeleteViewModelHash();

  @override
  String toString() {
    return r'notificationDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  NotificationDeleteViewModel create() => NotificationDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notificationDeleteViewModelHash() =>
    r'ab7686479ae17340df290476a2b409ec704b85f8';

/// Family-keyed by notification id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.

final class NotificationDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          NotificationDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  NotificationDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'notificationDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by notification id, so one row's delete can show a
  /// loading state without freezing every other row's delete button too.

  NotificationDeleteViewModelProvider call(String notificationId) =>
      NotificationDeleteViewModelProvider._(
        argument: notificationId,
        from: this,
      );

  @override
  String toString() => r'notificationDeleteViewModelProvider';
}

/// Family-keyed by notification id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.

abstract class _$NotificationDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get notificationId => _$args;

  AsyncValue<void> build(String notificationId);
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
