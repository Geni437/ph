import 'package:freezed_annotation/freezed_annotation.dart';

import 'dream_mood.dart';

part 'admin_dream_entry.freezed.dart';

/// The admin-facing view of one shared entry, joined with the
/// requester's profile. Never includes `userId` directly — an admin
/// acts on this via [id] alone, the same reasoning `AdminPrayerRequest`
/// used in Phase 7.
@freezed
sealed class AdminDreamEntry with _$AdminDreamEntry {
  const factory AdminDreamEntry({
    required String id,
    required String requesterName,
    required String description,
    required DateTime dreamDate,
    required DateTime createdAt,
    String? title,
    DreamMood? mood,
    String? tagName,
    String? interpretationReply,
  }) = _AdminDreamEntry;
}
