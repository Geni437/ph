// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by announcement id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.

@ProviderFor(AnnouncementDeleteViewModel)
final announcementDeleteViewModelProvider =
    AnnouncementDeleteViewModelFamily._();

/// Family-keyed by announcement id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.
final class AnnouncementDeleteViewModelProvider
    extends $NotifierProvider<AnnouncementDeleteViewModel, AsyncValue<void>> {
  /// Family-keyed by announcement id, so one row's delete can show a
  /// loading state without freezing every other row's delete button too.
  AnnouncementDeleteViewModelProvider._({
    required AnnouncementDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'announcementDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$announcementDeleteViewModelHash();

  @override
  String toString() {
    return r'announcementDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AnnouncementDeleteViewModel create() => AnnouncementDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AnnouncementDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$announcementDeleteViewModelHash() =>
    r'8240645354c4cb44199cd33fcddcbd6004917dca';

/// Family-keyed by announcement id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.

final class AnnouncementDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          AnnouncementDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  AnnouncementDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'announcementDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by announcement id, so one row's delete can show a
  /// loading state without freezing every other row's delete button too.

  AnnouncementDeleteViewModelProvider call(String announcementId) =>
      AnnouncementDeleteViewModelProvider._(
        argument: announcementId,
        from: this,
      );

  @override
  String toString() => r'announcementDeleteViewModelProvider';
}

/// Family-keyed by announcement id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.

abstract class _$AnnouncementDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get announcementId => _$args;

  AsyncValue<void> build(String announcementId);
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
