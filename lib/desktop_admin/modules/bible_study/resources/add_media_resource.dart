import 'bible_study_resource.dart';
import 'resources_repository.dart';

/// A new audio or video resource and its upload, which runs on after the
/// form closes.
class MediaResourceAdd {
  const MediaResourceAdd(this.resource, this.upload);
  final BibleStudyResource resource;
  final Future<void> upload;
}

/// Makes the media item, then the resource row pointing at it, then uploads
/// the file into that item. The row exists before any bytes go, so an upload
/// the app resumes after a restart still lands on it (the Prayer Watch app
/// says "Still being prepared" until it does). A row that can't be saved
/// removes its media item; an upload that fails for good removes both.
/// [keepOnError] says which upload errors leave things to resume (a pause).
Future<MediaResourceAdd> addMediaResource({
  required ResourcesRepository repo,
  required Future<String> Function(String title) createItem,
  required Future<void> Function(String itemId) uploadInto,
  required Future<void> Function(String itemId) deleteItem,
  required bool Function(Object error) keepOnError,
  required String mediaBase,
  required String courseId,
  required ResourceKind kind,
  required String title,
  required int sortOrder,
  String? lessonId,
}) async {
  final String itemId = await createItem(title);
  final BibleStudyResource resource;
  try {
    resource = await repo.create(
      courseId: courseId,
      lessonId: lessonId,
      kind: kind,
      title: title,
      // The app plays by media_id; this is the item's public record.
      url: '$mediaBase/api/media/$itemId',
      mediaId: itemId,
      sortOrder: sortOrder,
    );
  } on Object {
    await deleteItem(itemId).catchError((Object _) {});
    rethrow;
  }
  final Future<void> upload = uploadInto(itemId).catchError((Object e, StackTrace st) async {
    if (!keepOnError(e)) await repo.delete(resource).catchError((Object _) {});
    Error.throwWithStackTrace(e, st);
  });
  return MediaResourceAdd(resource, upload);
}
