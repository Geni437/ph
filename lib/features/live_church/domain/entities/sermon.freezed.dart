// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sermon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Sermon {

 String get id; String get title; DateTime get publishedAt; String? get description; String? get speaker; String? get series; String? get categoryId; String? get categoryName; String? get thumbnailUrl;/// YouTube video ID — on-demand watching.
 String? get videoUrl;/// Direct-playable HLS URL from the self-hosted media server — takes
/// priority over [videoUrl] when both are set, same as
/// `live_tv_segments.stream_url` takes priority over its
/// `youtube_video_id`.
 String? get hostedVideoUrl;/// Direct-playable audio file URL — "podcast" mode + downloads.
 String? get audioUrl; int? get durationSeconds; bool get isFeatured; int get viewCount; bool get isLiveRecording;
/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SermonCopyWith<Sermon> get copyWith => _$SermonCopyWithImpl<Sermon>(this as Sermon, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sermon&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.series, series) || other.series == series)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.hostedVideoUrl, hostedVideoUrl) || other.hostedVideoUrl == hostedVideoUrl)&&(identical(other.audioUrl, audioUrl) || other.audioUrl == audioUrl)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.isLiveRecording, isLiveRecording) || other.isLiveRecording == isLiveRecording));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,publishedAt,description,speaker,series,categoryId,categoryName,thumbnailUrl,videoUrl,hostedVideoUrl,audioUrl,durationSeconds,isFeatured,viewCount,isLiveRecording);

@override
String toString() {
  return 'Sermon(id: $id, title: $title, publishedAt: $publishedAt, description: $description, speaker: $speaker, series: $series, categoryId: $categoryId, categoryName: $categoryName, thumbnailUrl: $thumbnailUrl, videoUrl: $videoUrl, hostedVideoUrl: $hostedVideoUrl, audioUrl: $audioUrl, durationSeconds: $durationSeconds, isFeatured: $isFeatured, viewCount: $viewCount, isLiveRecording: $isLiveRecording)';
}


}

/// @nodoc
abstract mixin class $SermonCopyWith<$Res>  {
  factory $SermonCopyWith(Sermon value, $Res Function(Sermon) _then) = _$SermonCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime publishedAt, String? description, String? speaker, String? series, String? categoryId, String? categoryName, String? thumbnailUrl, String? videoUrl, String? hostedVideoUrl, String? audioUrl, int? durationSeconds, bool isFeatured, int viewCount, bool isLiveRecording
});




}
/// @nodoc
class _$SermonCopyWithImpl<$Res>
    implements $SermonCopyWith<$Res> {
  _$SermonCopyWithImpl(this._self, this._then);

  final Sermon _self;
  final $Res Function(Sermon) _then;

/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? publishedAt = null,Object? description = freezed,Object? speaker = freezed,Object? series = freezed,Object? categoryId = freezed,Object? categoryName = freezed,Object? thumbnailUrl = freezed,Object? videoUrl = freezed,Object? hostedVideoUrl = freezed,Object? audioUrl = freezed,Object? durationSeconds = freezed,Object? isFeatured = null,Object? viewCount = null,Object? isLiveRecording = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,speaker: freezed == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as String?,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,hostedVideoUrl: freezed == hostedVideoUrl ? _self.hostedVideoUrl : hostedVideoUrl // ignore: cast_nullable_to_non_nullable
as String?,audioUrl: freezed == audioUrl ? _self.audioUrl : audioUrl // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,isLiveRecording: null == isLiveRecording ? _self.isLiveRecording : isLiveRecording // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Sermon].
extension SermonPatterns on Sermon {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sermon value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sermon() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sermon value)  $default,){
final _that = this;
switch (_that) {
case _Sermon():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sermon value)?  $default,){
final _that = this;
switch (_that) {
case _Sermon() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime publishedAt,  String? description,  String? speaker,  String? series,  String? categoryId,  String? categoryName,  String? thumbnailUrl,  String? videoUrl,  String? hostedVideoUrl,  String? audioUrl,  int? durationSeconds,  bool isFeatured,  int viewCount,  bool isLiveRecording)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sermon() when $default != null:
return $default(_that.id,_that.title,_that.publishedAt,_that.description,_that.speaker,_that.series,_that.categoryId,_that.categoryName,_that.thumbnailUrl,_that.videoUrl,_that.hostedVideoUrl,_that.audioUrl,_that.durationSeconds,_that.isFeatured,_that.viewCount,_that.isLiveRecording);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime publishedAt,  String? description,  String? speaker,  String? series,  String? categoryId,  String? categoryName,  String? thumbnailUrl,  String? videoUrl,  String? hostedVideoUrl,  String? audioUrl,  int? durationSeconds,  bool isFeatured,  int viewCount,  bool isLiveRecording)  $default,) {final _that = this;
switch (_that) {
case _Sermon():
return $default(_that.id,_that.title,_that.publishedAt,_that.description,_that.speaker,_that.series,_that.categoryId,_that.categoryName,_that.thumbnailUrl,_that.videoUrl,_that.hostedVideoUrl,_that.audioUrl,_that.durationSeconds,_that.isFeatured,_that.viewCount,_that.isLiveRecording);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime publishedAt,  String? description,  String? speaker,  String? series,  String? categoryId,  String? categoryName,  String? thumbnailUrl,  String? videoUrl,  String? hostedVideoUrl,  String? audioUrl,  int? durationSeconds,  bool isFeatured,  int viewCount,  bool isLiveRecording)?  $default,) {final _that = this;
switch (_that) {
case _Sermon() when $default != null:
return $default(_that.id,_that.title,_that.publishedAt,_that.description,_that.speaker,_that.series,_that.categoryId,_that.categoryName,_that.thumbnailUrl,_that.videoUrl,_that.hostedVideoUrl,_that.audioUrl,_that.durationSeconds,_that.isFeatured,_that.viewCount,_that.isLiveRecording);case _:
  return null;

}
}

}

/// @nodoc


class _Sermon implements Sermon {
  const _Sermon({required this.id, required this.title, required this.publishedAt, this.description, this.speaker, this.series, this.categoryId, this.categoryName, this.thumbnailUrl, this.videoUrl, this.hostedVideoUrl, this.audioUrl, this.durationSeconds, this.isFeatured = false, this.viewCount = 0, this.isLiveRecording = false});
  

@override final  String id;
@override final  String title;
@override final  DateTime publishedAt;
@override final  String? description;
@override final  String? speaker;
@override final  String? series;
@override final  String? categoryId;
@override final  String? categoryName;
@override final  String? thumbnailUrl;
/// YouTube video ID — on-demand watching.
@override final  String? videoUrl;
/// Direct-playable HLS URL from the self-hosted media server — takes
/// priority over [videoUrl] when both are set, same as
/// `live_tv_segments.stream_url` takes priority over its
/// `youtube_video_id`.
@override final  String? hostedVideoUrl;
/// Direct-playable audio file URL — "podcast" mode + downloads.
@override final  String? audioUrl;
@override final  int? durationSeconds;
@override@JsonKey() final  bool isFeatured;
@override@JsonKey() final  int viewCount;
@override@JsonKey() final  bool isLiveRecording;

/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SermonCopyWith<_Sermon> get copyWith => __$SermonCopyWithImpl<_Sermon>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sermon&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.series, series) || other.series == series)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.hostedVideoUrl, hostedVideoUrl) || other.hostedVideoUrl == hostedVideoUrl)&&(identical(other.audioUrl, audioUrl) || other.audioUrl == audioUrl)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.viewCount, viewCount) || other.viewCount == viewCount)&&(identical(other.isLiveRecording, isLiveRecording) || other.isLiveRecording == isLiveRecording));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,publishedAt,description,speaker,series,categoryId,categoryName,thumbnailUrl,videoUrl,hostedVideoUrl,audioUrl,durationSeconds,isFeatured,viewCount,isLiveRecording);

@override
String toString() {
  return 'Sermon(id: $id, title: $title, publishedAt: $publishedAt, description: $description, speaker: $speaker, series: $series, categoryId: $categoryId, categoryName: $categoryName, thumbnailUrl: $thumbnailUrl, videoUrl: $videoUrl, hostedVideoUrl: $hostedVideoUrl, audioUrl: $audioUrl, durationSeconds: $durationSeconds, isFeatured: $isFeatured, viewCount: $viewCount, isLiveRecording: $isLiveRecording)';
}


}

/// @nodoc
abstract mixin class _$SermonCopyWith<$Res> implements $SermonCopyWith<$Res> {
  factory _$SermonCopyWith(_Sermon value, $Res Function(_Sermon) _then) = __$SermonCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime publishedAt, String? description, String? speaker, String? series, String? categoryId, String? categoryName, String? thumbnailUrl, String? videoUrl, String? hostedVideoUrl, String? audioUrl, int? durationSeconds, bool isFeatured, int viewCount, bool isLiveRecording
});




}
/// @nodoc
class __$SermonCopyWithImpl<$Res>
    implements _$SermonCopyWith<$Res> {
  __$SermonCopyWithImpl(this._self, this._then);

  final _Sermon _self;
  final $Res Function(_Sermon) _then;

/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? publishedAt = null,Object? description = freezed,Object? speaker = freezed,Object? series = freezed,Object? categoryId = freezed,Object? categoryName = freezed,Object? thumbnailUrl = freezed,Object? videoUrl = freezed,Object? hostedVideoUrl = freezed,Object? audioUrl = freezed,Object? durationSeconds = freezed,Object? isFeatured = null,Object? viewCount = null,Object? isLiveRecording = null,}) {
  return _then(_Sermon(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,speaker: freezed == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as String?,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,hostedVideoUrl: freezed == hostedVideoUrl ? _self.hostedVideoUrl : hostedVideoUrl // ignore: cast_nullable_to_non_nullable
as String?,audioUrl: freezed == audioUrl ? _self.audioUrl : audioUrl // ignore: cast_nullable_to_non_nullable
as String?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,viewCount: null == viewCount ? _self.viewCount : viewCount // ignore: cast_nullable_to_non_nullable
as int,isLiveRecording: null == isLiveRecording ? _self.isLiveRecording : isLiveRecording // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
