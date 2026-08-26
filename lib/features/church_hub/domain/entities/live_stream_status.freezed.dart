// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_stream_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveStreamStatus {

 bool get isLive; String? get title; String? get thumbnailUrl; String? get youtubeVideoId; String? get streamUrl;
/// Create a copy of LiveStreamStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveStreamStatusCopyWith<LiveStreamStatus> get copyWith => _$LiveStreamStatusCopyWithImpl<LiveStreamStatus>(this as LiveStreamStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveStreamStatus&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.title, title) || other.title == title)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.youtubeVideoId, youtubeVideoId) || other.youtubeVideoId == youtubeVideoId)&&(identical(other.streamUrl, streamUrl) || other.streamUrl == streamUrl));
}


@override
int get hashCode => Object.hash(runtimeType,isLive,title,thumbnailUrl,youtubeVideoId,streamUrl);

@override
String toString() {
  return 'LiveStreamStatus(isLive: $isLive, title: $title, thumbnailUrl: $thumbnailUrl, youtubeVideoId: $youtubeVideoId, streamUrl: $streamUrl)';
}


}

/// @nodoc
abstract mixin class $LiveStreamStatusCopyWith<$Res>  {
  factory $LiveStreamStatusCopyWith(LiveStreamStatus value, $Res Function(LiveStreamStatus) _then) = _$LiveStreamStatusCopyWithImpl;
@useResult
$Res call({
 bool isLive, String? title, String? thumbnailUrl, String? youtubeVideoId, String? streamUrl
});




}
/// @nodoc
class _$LiveStreamStatusCopyWithImpl<$Res>
    implements $LiveStreamStatusCopyWith<$Res> {
  _$LiveStreamStatusCopyWithImpl(this._self, this._then);

  final LiveStreamStatus _self;
  final $Res Function(LiveStreamStatus) _then;

/// Create a copy of LiveStreamStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isLive = null,Object? title = freezed,Object? thumbnailUrl = freezed,Object? youtubeVideoId = freezed,Object? streamUrl = freezed,}) {
  return _then(_self.copyWith(
isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,youtubeVideoId: freezed == youtubeVideoId ? _self.youtubeVideoId : youtubeVideoId // ignore: cast_nullable_to_non_nullable
as String?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveStreamStatus].
extension LiveStreamStatusPatterns on LiveStreamStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveStreamStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveStreamStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveStreamStatus value)  $default,){
final _that = this;
switch (_that) {
case _LiveStreamStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveStreamStatus value)?  $default,){
final _that = this;
switch (_that) {
case _LiveStreamStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isLive,  String? title,  String? thumbnailUrl,  String? youtubeVideoId,  String? streamUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveStreamStatus() when $default != null:
return $default(_that.isLive,_that.title,_that.thumbnailUrl,_that.youtubeVideoId,_that.streamUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isLive,  String? title,  String? thumbnailUrl,  String? youtubeVideoId,  String? streamUrl)  $default,) {final _that = this;
switch (_that) {
case _LiveStreamStatus():
return $default(_that.isLive,_that.title,_that.thumbnailUrl,_that.youtubeVideoId,_that.streamUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isLive,  String? title,  String? thumbnailUrl,  String? youtubeVideoId,  String? streamUrl)?  $default,) {final _that = this;
switch (_that) {
case _LiveStreamStatus() when $default != null:
return $default(_that.isLive,_that.title,_that.thumbnailUrl,_that.youtubeVideoId,_that.streamUrl);case _:
  return null;

}
}

}

/// @nodoc


class _LiveStreamStatus implements LiveStreamStatus {
  const _LiveStreamStatus({required this.isLive, this.title, this.thumbnailUrl, this.youtubeVideoId, this.streamUrl});
  

@override final  bool isLive;
@override final  String? title;
@override final  String? thumbnailUrl;
@override final  String? youtubeVideoId;
@override final  String? streamUrl;

/// Create a copy of LiveStreamStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveStreamStatusCopyWith<_LiveStreamStatus> get copyWith => __$LiveStreamStatusCopyWithImpl<_LiveStreamStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveStreamStatus&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.title, title) || other.title == title)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.youtubeVideoId, youtubeVideoId) || other.youtubeVideoId == youtubeVideoId)&&(identical(other.streamUrl, streamUrl) || other.streamUrl == streamUrl));
}


@override
int get hashCode => Object.hash(runtimeType,isLive,title,thumbnailUrl,youtubeVideoId,streamUrl);

@override
String toString() {
  return 'LiveStreamStatus(isLive: $isLive, title: $title, thumbnailUrl: $thumbnailUrl, youtubeVideoId: $youtubeVideoId, streamUrl: $streamUrl)';
}


}

/// @nodoc
abstract mixin class _$LiveStreamStatusCopyWith<$Res> implements $LiveStreamStatusCopyWith<$Res> {
  factory _$LiveStreamStatusCopyWith(_LiveStreamStatus value, $Res Function(_LiveStreamStatus) _then) = __$LiveStreamStatusCopyWithImpl;
@override @useResult
$Res call({
 bool isLive, String? title, String? thumbnailUrl, String? youtubeVideoId, String? streamUrl
});




}
/// @nodoc
class __$LiveStreamStatusCopyWithImpl<$Res>
    implements _$LiveStreamStatusCopyWith<$Res> {
  __$LiveStreamStatusCopyWithImpl(this._self, this._then);

  final _LiveStreamStatus _self;
  final $Res Function(_LiveStreamStatus) _then;

/// Create a copy of LiveStreamStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isLive = null,Object? title = freezed,Object? thumbnailUrl = freezed,Object? youtubeVideoId = freezed,Object? streamUrl = freezed,}) {
  return _then(_LiveStreamStatus(
isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,youtubeVideoId: freezed == youtubeVideoId ? _self.youtubeVideoId : youtubeVideoId // ignore: cast_nullable_to_non_nullable
as String?,streamUrl: freezed == streamUrl ? _self.streamUrl : streamUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
