import 'package:freezed_annotation/freezed_annotation.dart';

part 'testimony.freezed.dart';

/// How a member responds to a testimony: one reaction each.
enum ReactionKind {
  heart('heart'),
  thumbsUp('thumbs_up')
  ;

  const ReactionKind(this.dbValue);

  final String dbValue;

  static ReactionKind? fromDb(String? value) => switch (value) {
    'heart' => heart,
    'thumbs_up' => thumbsUp,
    _ => null,
  };
}

const int maxTestimonyStory = 4000;
const int maxTestimonyTitle = 200;

/// A testimony the church shared, with its reaction counts.
@freezed
sealed class Testimony with _$Testimony {
  const Testimony._();

  const factory Testimony({
    required String id,
    required String title,
    required String story,
    required DateTime createdAt,
    String? imageUrl,
    @Default(true) bool isPublished,
    @Default(0) int hearts,
    @Default(0) int thumbs,
    ReactionKind? myReaction,
  }) = _Testimony;

  /// The same testimony after the member's reaction becomes [next]
  /// (null = taken back): the old count goes down, the new one up.
  Testimony withReaction(ReactionKind? next) {
    int h = hearts;
    int t = thumbs;
    if (myReaction == ReactionKind.heart) h--;
    if (myReaction == ReactionKind.thumbsUp) t--;
    if (next == ReactionKind.heart) h++;
    if (next == ReactionKind.thumbsUp) t++;
    return copyWith(hearts: h < 0 ? 0 : h, thumbs: t < 0 ? 0 : t, myReaction: next);
  }
}

/// What staff fill in to post or edit a testimony.
class TestimonyDraft {
  const TestimonyDraft({required this.title, required this.story, this.id, this.imageUrl, this.isPublished = false});

  factory TestimonyDraft.fromTestimony(Testimony t) =>
      TestimonyDraft(id: t.id, title: t.title, story: t.story, imageUrl: t.imageUrl, isPublished: t.isPublished);

  final String? id;
  final String title;
  final String story;
  final String? imageUrl;
  final bool isPublished;
}
