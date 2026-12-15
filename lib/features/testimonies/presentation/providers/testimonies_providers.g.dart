// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'testimonies_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Published testimonies, newest first (Home shows the first five).

@ProviderFor(publishedTestimonies)
final publishedTestimoniesProvider = PublishedTestimoniesProvider._();

/// Published testimonies, newest first (Home shows the first five).

final class PublishedTestimoniesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Testimony>>,
          List<Testimony>,
          FutureOr<List<Testimony>>
        >
    with $FutureModifier<List<Testimony>>, $FutureProvider<List<Testimony>> {
  /// Published testimonies, newest first (Home shows the first five).
  PublishedTestimoniesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'publishedTestimoniesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$publishedTestimoniesHash();

  @$internal
  @override
  $FutureProviderElement<List<Testimony>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Testimony>> create(Ref ref) {
    return publishedTestimonies(ref);
  }
}

String _$publishedTestimoniesHash() =>
    r'b6b6773af9d5c8ad3278ea7f44e45002098d8011';

/// One testimony with its counts and the member's reaction.

@ProviderFor(testimonyDetail)
final testimonyDetailProvider = TestimonyDetailFamily._();

/// One testimony with its counts and the member's reaction.

final class TestimonyDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<Testimony?>,
          Testimony?,
          FutureOr<Testimony?>
        >
    with $FutureModifier<Testimony?>, $FutureProvider<Testimony?> {
  /// One testimony with its counts and the member's reaction.
  TestimonyDetailProvider._({
    required TestimonyDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'testimonyDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$testimonyDetailHash();

  @override
  String toString() {
    return r'testimonyDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Testimony?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Testimony?> create(Ref ref) {
    final argument = this.argument as String;
    return testimonyDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TestimonyDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$testimonyDetailHash() => r'a5b4322c3a1e481fae3e4ca39b04ab36881c0e14';

/// One testimony with its counts and the member's reaction.

final class TestimonyDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Testimony?>, String> {
  TestimonyDetailFamily._()
    : super(
        retry: null,
        name: r'testimonyDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One testimony with its counts and the member's reaction.

  TestimonyDetailProvider call(String testimonyId) =>
      TestimonyDetailProvider._(argument: testimonyId, from: this);

  @override
  String toString() => r'testimonyDetailProvider';
}

/// Every testimony, drafts included — the admin Testimonies page.

@ProviderFor(adminTestimonies)
final adminTestimoniesProvider = AdminTestimoniesProvider._();

/// Every testimony, drafts included — the admin Testimonies page.

final class AdminTestimoniesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Testimony>>,
          List<Testimony>,
          FutureOr<List<Testimony>>
        >
    with $FutureModifier<List<Testimony>>, $FutureProvider<List<Testimony>> {
  /// Every testimony, drafts included — the admin Testimonies page.
  AdminTestimoniesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminTestimoniesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminTestimoniesHash();

  @$internal
  @override
  $FutureProviderElement<List<Testimony>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Testimony>> create(Ref ref) {
    return adminTestimonies(ref);
  }
}

String _$adminTestimoniesHash() => r'ee8094cc7b776179fefa6fc941e62adc96b5d606';
