import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_note.freezed.dart';

/// A member's own notes from one service (`service_notes`), saved so they can
/// come back to them later. [title] and [serviceDate] are copied from the
/// broadcast when the note is first saved.
@freezed
sealed class ServiceNote with _$ServiceNote {
  const factory ServiceNote({
    required String id,
    required String title,
    required String noteText,
    required DateTime updatedAt,
    String? segmentId,
    String? sermonId,
    DateTime? serviceDate,
  }) = _ServiceNote;
}
