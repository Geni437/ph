// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_service_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in member's id, or null for a guest. Guests can read the chat;
/// posting and notes need an account.

@ProviderFor(signedInUserId)
final signedInUserIdProvider = SignedInUserIdProvider._();

/// The signed-in member's id, or null for a guest. Guests can read the chat;
/// posting and notes need an account.

final class SignedInUserIdProvider extends $FunctionalProvider<String?, String?, String?> with $Provider<String?> {
  /// The signed-in member's id, or null for a guest. Guests can read the chat;
  /// posting and notes need an account.
  SignedInUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signedInUserIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signedInUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return signedInUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$signedInUserIdHash() => r'2a66be57ca79de49a8f4d2e6f3f4974c49ab50e0';

/// A service's live chat, oldest first, updated as people post.

@ProviderFor(liveChat)
final liveChatProvider = LiveChatFamily._();

/// A service's live chat, oldest first, updated as people post.

final class LiveChatProvider
    extends $FunctionalProvider<AsyncValue<List<LiveChatMessage>>, List<LiveChatMessage>, Stream<List<LiveChatMessage>>>
    with $FutureModifier<List<LiveChatMessage>>, $StreamProvider<List<LiveChatMessage>> {
  /// A service's live chat, oldest first, updated as people post.
  LiveChatProvider._({
    required LiveChatFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveChatProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveChatHash();

  @override
  String toString() {
    return r'liveChatProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<LiveChatMessage>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LiveChatMessage>> create(Ref ref) {
    final argument = this.argument as String;
    return liveChat(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveChatProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveChatHash() => r'd6094e0bade59d230e8dbd4d151ff886d37fb1ab';

/// A service's live chat, oldest first, updated as people post.

final class LiveChatFamily extends $Family with $FunctionalFamilyOverride<Stream<List<LiveChatMessage>>, String> {
  LiveChatFamily._()
    : super(
        retry: null,
        name: r'liveChatProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A service's live chat, oldest first, updated as people post.

  LiveChatProvider call(String segmentId) => LiveChatProvider._(argument: segmentId, from: this);

  @override
  String toString() => r'liveChatProvider';
}

/// The signed-in member's note for one service, or null if they haven't
/// written one yet.

@ProviderFor(serviceNoteForSegment)
final serviceNoteForSegmentProvider = ServiceNoteForSegmentFamily._();

/// The signed-in member's note for one service, or null if they haven't
/// written one yet.

final class ServiceNoteForSegmentProvider
    extends $FunctionalProvider<AsyncValue<ServiceNote?>, ServiceNote?, FutureOr<ServiceNote?>>
    with $FutureModifier<ServiceNote?>, $FutureProvider<ServiceNote?> {
  /// The signed-in member's note for one service, or null if they haven't
  /// written one yet.
  ServiceNoteForSegmentProvider._({
    required ServiceNoteForSegmentFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'serviceNoteForSegmentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serviceNoteForSegmentHash();

  @override
  String toString() {
    return r'serviceNoteForSegmentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ServiceNote?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ServiceNote?> create(Ref ref) {
    final argument = this.argument as String;
    return serviceNoteForSegment(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ServiceNoteForSegmentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serviceNoteForSegmentHash() => r'c1ff324d41ba95e860a51db62f857db04ca967f5';

/// The signed-in member's note for one service, or null if they haven't
/// written one yet.

final class ServiceNoteForSegmentFamily extends $Family with $FunctionalFamilyOverride<FutureOr<ServiceNote?>, String> {
  ServiceNoteForSegmentFamily._()
    : super(
        retry: null,
        name: r'serviceNoteForSegmentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in member's note for one service, or null if they haven't
  /// written one yet.

  ServiceNoteForSegmentProvider call(String segmentId) =>
      ServiceNoteForSegmentProvider._(argument: segmentId, from: this);

  @override
  String toString() => r'serviceNoteForSegmentProvider';
}

/// Every service note the signed-in member has written, newest first.

@ProviderFor(myServiceNotes)
final myServiceNotesProvider = MyServiceNotesProvider._();

/// Every service note the signed-in member has written, newest first.

final class MyServiceNotesProvider
    extends $FunctionalProvider<AsyncValue<List<ServiceNote>>, List<ServiceNote>, FutureOr<List<ServiceNote>>>
    with $FutureModifier<List<ServiceNote>>, $FutureProvider<List<ServiceNote>> {
  /// Every service note the signed-in member has written, newest first.
  MyServiceNotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myServiceNotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myServiceNotesHash();

  @$internal
  @override
  $FutureProviderElement<List<ServiceNote>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ServiceNote>> create(Ref ref) {
    return myServiceNotes(ref);
  }
}

String _$myServiceNotesHash() => r'cca3534386ebf5f99e389d36eab9ca9d509509c6';
