// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prophetic_word_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every past declaration, newest first — "Prophetic Word" is the
/// member-facing archive of `DailyContent`'s `declaration` entries
/// (the prophetic-decree half of daily content; `verse` entries are
/// scripture and stay under "Daily Verse" on Home). Reuses
/// `churchHubRepositoryProvider.getAllDailyContent`, the same call
/// admin's "Prophetic Content" screen already makes — RLS already
/// permits any authenticated member to read every `daily_content` row
/// (see migration `00006_church_hub_rls_policies.sql`), so no new
/// backend access was needed.

@ProviderFor(propheticWord)
final propheticWordProvider = PropheticWordProvider._();

/// Every past declaration, newest first — "Prophetic Word" is the
/// member-facing archive of `DailyContent`'s `declaration` entries
/// (the prophetic-decree half of daily content; `verse` entries are
/// scripture and stay under "Daily Verse" on Home). Reuses
/// `churchHubRepositoryProvider.getAllDailyContent`, the same call
/// admin's "Prophetic Content" screen already makes — RLS already
/// permits any authenticated member to read every `daily_content` row
/// (see migration `00006_church_hub_rls_policies.sql`), so no new
/// backend access was needed.

final class PropheticWordProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DailyContent>>,
          List<DailyContent>,
          FutureOr<List<DailyContent>>
        >
    with
        $FutureModifier<List<DailyContent>>,
        $FutureProvider<List<DailyContent>> {
  /// Every past declaration, newest first — "Prophetic Word" is the
  /// member-facing archive of `DailyContent`'s `declaration` entries
  /// (the prophetic-decree half of daily content; `verse` entries are
  /// scripture and stay under "Daily Verse" on Home). Reuses
  /// `churchHubRepositoryProvider.getAllDailyContent`, the same call
  /// admin's "Prophetic Content" screen already makes — RLS already
  /// permits any authenticated member to read every `daily_content` row
  /// (see migration `00006_church_hub_rls_policies.sql`), so no new
  /// backend access was needed.
  PropheticWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'propheticWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$propheticWordHash();

  @$internal
  @override
  $FutureProviderElement<List<DailyContent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DailyContent>> create(Ref ref) {
    return propheticWord(ref);
  }
}

String _$propheticWordHash() => r'9328be9bc6bf81f646578f9308cfbe7932497bc6';
