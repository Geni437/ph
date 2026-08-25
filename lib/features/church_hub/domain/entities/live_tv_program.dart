import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_tv_program.freezed.dart';

/// One slot in Live TV's weekly program guide. [startTime]/[endTime] are
/// raw Postgres `time` strings (e.g. `"09:00:00"`), same shape as
/// `ServiceTime.startTime` — formatting happens at the presentation
/// layer. [isLive] marks this slot as a live broadcast (tied to
/// whatever `LiveStreamStatus` is actually playing when the slot's time
/// arrives) rather than pre-scheduled/on-demand content — the two are
/// deliberately not linked by a foreign key, since a live slot doesn't
/// point at any specific piece of content ahead of time.
@freezed
sealed class LiveTvProgram with _$LiveTvProgram {
  const factory LiveTvProgram({
    required String id,
    required String title,
    required int dayOfWeek,
    required String startTime,
    String? endTime,
    @Default(false) bool isLive,
    String? description,
    @Default(true) bool isActive,
    @Default(0) int sortOrder,
  }) = _LiveTvProgram;
}
