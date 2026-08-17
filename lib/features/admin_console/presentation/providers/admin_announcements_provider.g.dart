// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_announcements_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every announcement regardless of expiry — `ChurchHubRepository`'s
/// `getAnnouncements()` only returns currently-live ones for the member
/// dashboard, so the admin list uses the dedicated `getAllAnnouncements()`
/// instead.

@ProviderFor(adminAnnouncements)
final adminAnnouncementsProvider = AdminAnnouncementsProvider._();

/// Every announcement regardless of expiry — `ChurchHubRepository`'s
/// `getAnnouncements()` only returns currently-live ones for the member
/// dashboard, so the admin list uses the dedicated `getAllAnnouncements()`
/// instead.

final class AdminAnnouncementsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Announcement>>,
          List<Announcement>,
          FutureOr<List<Announcement>>
        >
    with
        $FutureModifier<List<Announcement>>,
        $FutureProvider<List<Announcement>> {
  /// Every announcement regardless of expiry — `ChurchHubRepository`'s
  /// `getAnnouncements()` only returns currently-live ones for the member
  /// dashboard, so the admin list uses the dedicated `getAllAnnouncements()`
  /// instead.
  AdminAnnouncementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminAnnouncementsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminAnnouncementsHash();

  @$internal
  @override
  $FutureProviderElement<List<Announcement>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Announcement>> create(Ref ref) {
    return adminAnnouncements(ref);
  }
}

String _$adminAnnouncementsHash() =>
    r'95a4117eef50d3b1a79ec24acd25c35703f5f5a6';
