// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'featured_sermon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeaturedSermon {

 String get id; String get title; DateTime get publishedAt; String? get speaker; String? get series; String? get thumbnailUrl;
/// Create a copy of FeaturedSermon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeaturedSermonCopyWith<FeaturedSermon> get copyWith => _$FeaturedSermonCopyWithImpl<FeaturedSermon>(this as FeaturedSermon, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeaturedSermon&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.series, series) || other.series == series)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,publishedAt,speaker,series,thumbnailUrl);

@override
String toString() {
  return 'FeaturedSermon(id: $id, title: $title, publishedAt: $publishedAt, speaker: $speaker, series: $series, thumbnailUrl: $thumbnailUrl)';
}


}

/// @nodoc
abstract mixin class $FeaturedSermonCopyWith<$Res>  {
  factory $FeaturedSermonCopyWith(FeaturedSermon value, $Res Function(FeaturedSermon) _then) = _$FeaturedSermonCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime publishedAt, String? speaker, String? series, String? thumbnailUrl
});




}
/// @nodoc
class _$FeaturedSermonCopyWithImpl<$Res>
    implements $FeaturedSermonCopyWith<$Res> {
  _$FeaturedSermonCopyWithImpl(this._self, this._then);

  final FeaturedSermon _self;
  final $Res Function(FeaturedSermon) _then;

/// Create a copy of FeaturedSermon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? publishedAt = null,Object? speaker = freezed,Object? series = freezed,Object? thumbnailUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,speaker: freezed == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as String?,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeaturedSermon].
extension FeaturedSermonPatterns on FeaturedSermon {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeaturedSermon value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeaturedSermon() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeaturedSermon value)  $default,){
final _that = this;
switch (_that) {
case _FeaturedSermon():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeaturedSermon value)?  $default,){
final _that = this;
switch (_that) {
case _FeaturedSermon() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime publishedAt,  String? speaker,  String? series,  String? thumbnailUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeaturedSermon() when $default != null:
return $default(_that.id,_that.title,_that.publishedAt,_that.speaker,_that.series,_that.thumbnailUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime publishedAt,  String? speaker,  String? series,  String? thumbnailUrl)  $default,) {final _that = this;
switch (_that) {
case _FeaturedSermon():
return $default(_that.id,_that.title,_that.publishedAt,_that.speaker,_that.series,_that.thumbnailUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime publishedAt,  String? speaker,  String? series,  String? thumbnailUrl)?  $default,) {final _that = this;
switch (_that) {
case _FeaturedSermon() when $default != null:
return $default(_that.id,_that.title,_that.publishedAt,_that.speaker,_that.series,_that.thumbnailUrl);case _:
  return null;

}
}

}

/// @nodoc


class _FeaturedSermon implements FeaturedSermon {
  const _FeaturedSermon({required this.id, required this.title, required this.publishedAt, this.speaker, this.series, this.thumbnailUrl});
  

@override final  String id;
@override final  String title;
@override final  DateTime publishedAt;
@override final  String? speaker;
@override final  String? series;
@override final  String? thumbnailUrl;

/// Create a copy of FeaturedSermon
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeaturedSermonCopyWith<_FeaturedSermon> get copyWith => __$FeaturedSermonCopyWithImpl<_FeaturedSermon>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeaturedSermon&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.series, series) || other.series == series)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,publishedAt,speaker,series,thumbnailUrl);

@override
String toString() {
  return 'FeaturedSermon(id: $id, title: $title, publishedAt: $publishedAt, speaker: $speaker, series: $series, thumbnailUrl: $thumbnailUrl)';
}


}

/// @nodoc
abstract mixin class _$FeaturedSermonCopyWith<$Res> implements $FeaturedSermonCopyWith<$Res> {
  factory _$FeaturedSermonCopyWith(_FeaturedSermon value, $Res Function(_FeaturedSermon) _then) = __$FeaturedSermonCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime publishedAt, String? speaker, String? series, String? thumbnailUrl
});




}
/// @nodoc
class __$FeaturedSermonCopyWithImpl<$Res>
    implements _$FeaturedSermonCopyWith<$Res> {
  __$FeaturedSermonCopyWithImpl(this._self, this._then);

  final _FeaturedSermon _self;
  final $Res Function(_FeaturedSermon) _then;

/// Create a copy of FeaturedSermon
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? publishedAt = null,Object? speaker = freezed,Object? series = freezed,Object? thumbnailUrl = freezed,}) {
  return _then(_FeaturedSermon(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,speaker: freezed == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as String?,series: freezed == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
