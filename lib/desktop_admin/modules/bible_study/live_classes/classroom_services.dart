import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../features/live_church/data/datasources/media_server_remote_datasource.dart';
import '../../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../../../features/live_production/data/radio_mic_broadcaster.dart';
import 'class_broadcaster.dart';
import 'live_class.dart';
import 'live_classes_providers.dart';
import 'live_classes_repository.dart';
import 'teacher_link.dart';

/// Everything the classroom reaches outside itself: this PC's cameras and
/// microphones, the relay to publish to, and the class room on the media
/// server. One seam, so the classroom can be tested without any of them.
abstract class ClassroomServices {
  Future<List<ClassCamera>> cameras();
  Future<List<RadioInput>> microphones();
  Future<({String rtmpUrl, String? wsUrl})> publishTarget(String streamKey);
  ClassMedia createMedia({required void Function(String reason) onEnded});
  Future<void> markStatus(String classId, AdminClassStatus status);
  TeacherLink createLink(
    String classId, {
    required void Function(TeacherClassState state) onState,
    required void Function(Uint8List frame) onAudio,
    required void Function() onEnded,
    // A callback's parameter; it can't be named.
    // ignore: avoid_positional_boolean_parameters
    required void Function(bool connected) onConnection,
  });
}

class LiveClassroomServices implements ClassroomServices {
  LiveClassroomServices(this._media, this._repo);

  final MediaServerRemoteDataSource _media;
  final LiveClassesRepository _repo;
  String? _token() => _repo.accessToken;

  @override
  Future<void> markStatus(String classId, AdminClassStatus status) => _repo.markStatus(classId, status);

  @override
  Future<List<ClassCamera>> cameras() => ClassBroadcaster.listCameras();

  @override
  Future<List<RadioInput>> microphones() => ClassBroadcaster.listMicrophones();

  @override
  Future<({String rtmpUrl, String? wsUrl})> publishTarget(String streamKey) async {
    final r = await _media.requestLivePublishUrl(streamKey: streamKey);
    return (rtmpUrl: r.rtmpUrl, wsUrl: r.wsUrl);
  }

  @override
  ClassMedia createMedia({required void Function(String reason) onEnded}) => ClassBroadcaster(onEnded: onEnded);

  @override
  TeacherLink createLink(
    String classId, {
    required void Function(TeacherClassState state) onState,
    required void Function(Uint8List frame) onAudio,
    required void Function() onEnded,
    // A callback's parameter; it can't be named.
    // ignore: avoid_positional_boolean_parameters
    required void Function(bool connected) onConnection,
  }) =>
      TeacherLink(
        uri: teacherClassUri(Env.mediaServerBaseUrl, classId, _token() ?? ''),
        uriBuilder: () => teacherClassUri(Env.mediaServerBaseUrl, classId, _token() ?? ''),
        onState: onState,
        onAudio: onAudio,
        onEnded: onEnded,
        onConnection: onConnection,
        token: _token,
      );
}

final Provider<ClassroomServices> classroomServicesProvider = Provider<ClassroomServices>((ref) {
  return LiveClassroomServices(ref.watch(mediaServerRemoteDataSourceProvider), ref.watch(liveClassesRepositoryProvider));
});
