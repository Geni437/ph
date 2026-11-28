// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_tv_segment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveTvSegment {

 String get id; bool get isLive; String? get title; String? get thumbnailUrl; String? get youtubeVideoId; String? get streamUrl; DateTime? get startedAt; DateTime? get endedAt;
/// Create a copy of LiveTvSegment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveTvSegmentCopyWith<LiveTvSegment> get copyWith => _$LiveTvSegmentCopyWithImpl<LiveTvSegment>(this as LiveTvSegment, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveTvSegment&&(identical(other.id, id) || other.id == id)&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.title, title) || other.title == title)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.youtubeVideoId, youtubeVideoId) || other.youtubeVideoId == youtubeVideoId)&&(identical(other.streamUrl, streamUrl) || other.streamUrl == streamUrl)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,isLive,title,thumbnailUrl,youtubeVideoId,streamUrl,startedAt,endedAt);

@override
String toString() {
  return 'LiveTvSegment(id: $id, isLive: $isLive, title: $title, thumbnailUrl: $thumbnailUrl, youtubeVideoId: $youtubeVideoId, streamUrl: $streamUrl, startedAt: $startedAt, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class $LiveTvSegmentCopyWith<$Res>  {
  factory $LiveTvSegmentCopyWith(LiveTvSegment value, $Res Function(LiveTvSegment) _then) = _$LiveTvSegmentCopyWithImpl;
@useResult
$Res call({
 String id, bool isLive, String? title, String? thumbnailUrl, String? youtubeVideoId, String? streamUrl, DateTime? startedAt, DateTime? endedAt
});




}
/// @nodoc
class _$LiveTvSegmentCopyWithImpl<$Res>
    implements $LiveTvSegmentCopyWith<$Res> {
  _$LiveTvSegmentCopyWithImpl(this._self, this._then);

  final LiveTvSegment _self;
  final $Res Function(LiveTvSegment) _then;

/// Create a copy of LiveTvSegment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? isLive = null,Object? title = freezed,Object? thumbnailUrl = freezed,Object? youtubeVideoId = freezed,Object? streamUrl = freezed,Object? startedAt = freezed,Object? endedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,youtubeVideoId: freezed == youtubeVideoId ? _self.youtubeVideoId : youtubeVideoId // ignore: cast_nullable_to_non_nullable
as String?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveTvSegment].
extension LiveTvSegmentPatterns on LiveTvSegment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveTvSegment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveTvSegment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveTvSegment value)  $default,){
final _that = this;
switch (_that) {
case _LiveTvSegment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveTvSegment value)?  $default,){
final _that = this;
switch (_that) {
case _LiveTvSegment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool isLive,  String? title,  String? thumbnailUrl,  String? youtubeVideoId,  String? streamUrl,  DateTime? startedAt,  DateTime? endedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveTvSegment() when $default != null:
return $default(_that.id,_that.isLive,_that.title,_that.thumbnailUrl,_that.youtubeVideoId,_that.streamUrl,_that.startedAt,_that.endedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool isLive,  String? title,  String? thumbnailUrl,  String? youtubeVideoId,  String? streamUrl,  DateTime? startedAt,  DateTime? endedAt)  $default,) {final _that = this;
switch (_that) {
case _LiveTvSegment():
return $default(_that.id,_that.isLive,_that.title,_that.thumbnailUrl,_that.youtubeVideoId,_that.streamUrl,_that.startedAt,_that.endedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool isLive,  String? title,  String? thumbnailUrl,  String? youtubeVideoId,  String? streamUrl,  DateTime? startedAt,  DateTime? endedAt)?  $default,) {final _that = this;
switch (_that) {
case _LiveTvSegment() when $default != null:
return $default(_that.id,_that.isLive,_that.title,_that.thumbnailUrl,_that.youtubeVideoId,_that.streamUrl,_that.startedAt,_that.endedAt);case _:
  return null;

}
}

}

/// @nodoc


class _LiveTvSegment implements LiveTvSegment {
  const _LiveTvSegment({required this.id, required this.isLive, this.title, this.thumbnailUrl, this.youtubeVideoId, this.streamUrl, this.startedAt, this.endedAt});
  

@override final  String id;
@override final  bool isLive;
@override final  String? title;
@override final  String? thumbnailUrl;
@override final  String? youtubeVideoId;
@override final  String? streamUrl;
@override final  DateTime? startedAt;
@override final  DateTime? endedAt;

/// Create a copy of LiveTvSegment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveTvSegmentCopyWith<_LiveTvSegment> get copyWith => __$LiveTvSegmentCopyWithImpl<_LiveTvSegment>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveTvSegment&&(identical(other.id, id) || other.id == id)&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.title, title) || other.title == title)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.youtubeVideoId, youtubeVideoId) || other.youtubeVideoId == youtubeVideoId)&&(identical(other.streamUrl, streamUrl) || other.streamUrl == streamUrl)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,isLive,title,thumbnailUrl,youtubeVideoId,streamUrl,startedAt,endedAt);

@override
String toString() {
  return 'LiveTvSegment(id: $id, isLive: $isLive, title: $title, thumbnailUrl: $thumbnailUrl, youtubeVideoId: $youtubeVideoId, streamUrl: $streamUrl, startedAt: $startedAt, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class _$LiveTvSegmentCopyWith<$Res> implements $LiveTvSegmentCopyWith<$Res> {
  factory _$LiveTvSegmentCopyWith(_LiveTvSegment value, $Res Function(_LiveTvSegment) _then) = __$LiveTvSegmentCopyWithImpl;
@override @useResult
$Res call({
 String id, bool isLive, String? title, String? thumbnailUrl, String? youtubeVideoId, String? streamUrl, DateTime? startedAt, DateTime? endedAt
});




}
/// @nodoc
class __$LiveTvSegmentCopyWithImpl<$Res>
    implements _$LiveTvSegmentCopyWith<$Res> {
  __$LiveTvSegmentCopyWithImpl(this._self, this._then);

  final _LiveTvSegment _self;
  final $Res Function(_LiveTvSegment) _then;

/// Create a copy of LiveTvSegment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? isLive = null,Object? title = freezed,Object? thumbnailUrl = freezed,Object? youtubeVideoId = freezed,Object? streamUrl = freezed,Object? startedAt = freezed,Object? endedAt = freezed,}) {
  return _then(_LiveTvSegment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,youtubeVideoId: freezed == youtubeVideoId ? _self.youtubeVideoId : youtubeVideoId // ignore: cast_nullable_to_non_nullable
as String?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
