// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prayer_wall_post.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrayerWallPost {

 String get id; String get message; DateTime get createdAt; PrayerStatus get status; String? get displayName; int get prayedCount; bool get iPrayed; bool get isMine;
/// Create a copy of PrayerWallPost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrayerWallPostCopyWith<PrayerWallPost> get copyWith => _$PrayerWallPostCopyWithImpl<PrayerWallPost>(this as PrayerWallPost, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrayerWallPost&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.prayedCount, prayedCount) || other.prayedCount == prayedCount)&&(identical(other.iPrayed, iPrayed) || other.iPrayed == iPrayed)&&(identical(other.isMine, isMine) || other.isMine == isMine));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,createdAt,status,displayName,prayedCount,iPrayed,isMine);

@override
String toString() {
  return 'PrayerWallPost(id: $id, message: $message, createdAt: $createdAt, status: $status, displayName: $displayName, prayedCount: $prayedCount, iPrayed: $iPrayed, isMine: $isMine)';
}


}

/// @nodoc
abstract mixin class $PrayerWallPostCopyWith<$Res>  {
  factory $PrayerWallPostCopyWith(PrayerWallPost value, $Res Function(PrayerWallPost) _then) = _$PrayerWallPostCopyWithImpl;
@useResult
$Res call({
 String id, String message, DateTime createdAt, PrayerStatus status, String? displayName, int prayedCount, bool iPrayed, bool isMine
});




}
/// @nodoc
class _$PrayerWallPostCopyWithImpl<$Res>
    implements $PrayerWallPostCopyWith<$Res> {
  _$PrayerWallPostCopyWithImpl(this._self, this._then);

  final PrayerWallPost _self;
  final $Res Function(PrayerWallPost) _then;

/// Create a copy of PrayerWallPost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? message = null,Object? createdAt = null,Object? status = null,Object? displayName = freezed,Object? prayedCount = null,Object? iPrayed = null,Object? isMine = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerStatus,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,prayedCount: null == prayedCount ? _self.prayedCount : prayedCount // ignore: cast_nullable_to_non_nullable
as int,iPrayed: null == iPrayed ? _self.iPrayed : iPrayed // ignore: cast_nullable_to_non_nullable
as bool,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PrayerWallPost].
extension PrayerWallPostPatterns on PrayerWallPost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrayerWallPost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrayerWallPost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrayerWallPost value)  $default,){
final _that = this;
switch (_that) {
case _PrayerWallPost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrayerWallPost value)?  $default,){
final _that = this;
switch (_that) {
case _PrayerWallPost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String message,  DateTime createdAt,  PrayerStatus status,  String? displayName,  int prayedCount,  bool iPrayed,  bool isMine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrayerWallPost() when $default != null:
return $default(_that.id,_that.message,_that.createdAt,_that.status,_that.displayName,_that.prayedCount,_that.iPrayed,_that.isMine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String message,  DateTime createdAt,  PrayerStatus status,  String? displayName,  int prayedCount,  bool iPrayed,  bool isMine)  $default,) {final _that = this;
switch (_that) {
case _PrayerWallPost():
return $default(_that.id,_that.message,_that.createdAt,_that.status,_that.displayName,_that.prayedCount,_that.iPrayed,_that.isMine);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String message,  DateTime createdAt,  PrayerStatus status,  String? displayName,  int prayedCount,  bool iPrayed,  bool isMine)?  $default,) {final _that = this;
switch (_that) {
case _PrayerWallPost() when $default != null:
return $default(_that.id,_that.message,_that.createdAt,_that.status,_that.displayName,_that.prayedCount,_that.iPrayed,_that.isMine);case _:
  return null;

}
}

}

/// @nodoc


class _PrayerWallPost implements PrayerWallPost {
  const _PrayerWallPost({required this.id, required this.message, required this.createdAt, this.status = PrayerStatus.pending, this.displayName, this.prayedCount = 0, this.iPrayed = false, this.isMine = false});
  

@override final  String id;
@override final  String message;
@override final  DateTime createdAt;
@override@JsonKey() final  PrayerStatus status;
@override final  String? displayName;
@override@JsonKey() final  int prayedCount;
@override@JsonKey() final  bool iPrayed;
@override@JsonKey() final  bool isMine;

/// Create a copy of PrayerWallPost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrayerWallPostCopyWith<_PrayerWallPost> get copyWith => __$PrayerWallPostCopyWithImpl<_PrayerWallPost>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrayerWallPost&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.prayedCount, prayedCount) || other.prayedCount == prayedCount)&&(identical(other.iPrayed, iPrayed) || other.iPrayed == iPrayed)&&(identical(other.isMine, isMine) || other.isMine == isMine));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,createdAt,status,displayName,prayedCount,iPrayed,isMine);

@override
String toString() {
  return 'PrayerWallPost(id: $id, message: $message, createdAt: $createdAt, status: $status, displayName: $displayName, prayedCount: $prayedCount, iPrayed: $iPrayed, isMine: $isMine)';
}


}

/// @nodoc
abstract mixin class _$PrayerWallPostCopyWith<$Res> implements $PrayerWallPostCopyWith<$Res> {
  factory _$PrayerWallPostCopyWith(_PrayerWallPost value, $Res Function(_PrayerWallPost) _then) = __$PrayerWallPostCopyWithImpl;
@override @useResult
$Res call({
 String id, String message, DateTime createdAt, PrayerStatus status, String? displayName, int prayedCount, bool iPrayed, bool isMine
});




}
/// @nodoc
class __$PrayerWallPostCopyWithImpl<$Res>
    implements _$PrayerWallPostCopyWith<$Res> {
  __$PrayerWallPostCopyWithImpl(this._self, this._then);

  final _PrayerWallPost _self;
  final $Res Function(_PrayerWallPost) _then;

/// Create a copy of PrayerWallPost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? message = null,Object? createdAt = null,Object? status = null,Object? displayName = freezed,Object? prayedCount = null,Object? iPrayed = null,Object? isMine = null,}) {
  return _then(_PrayerWallPost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerStatus,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,prayedCount: null == prayedCount ? _self.prayedCount : prayedCount // ignore: cast_nullable_to_non_nullable
as int,iPrayed: null == iPrayed ? _self.iPrayed : iPrayed // ignore: cast_nullable_to_non_nullable
as bool,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
