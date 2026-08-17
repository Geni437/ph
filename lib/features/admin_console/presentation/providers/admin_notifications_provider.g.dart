// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_notifications_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminNotifications)
final adminNotificationsProvider = AdminNotificationsProvider._();

final class AdminNotificationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AppNotification>>,
          List<AppNotification>,
          FutureOr<List<AppNotification>>
        >
    with
        $FutureModifier<List<AppNotification>>,
        $FutureProvider<List<AppNotification>> {
  AdminNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminNotificationsHash();

  @$internal
  @override
  $FutureProviderElement<List<AppNotification>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AppNotification>> create(Ref ref) {
    return adminNotifications(ref);
  }
}

String _$adminNotificationsHash() =>
    r'b56c63afbfa98624ec4553be4c3f8ff1ad9a689b';
