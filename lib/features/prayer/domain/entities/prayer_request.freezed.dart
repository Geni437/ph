// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prayer_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrayerRequest {

 String get id; String get message; DateTime get createdAt; bool get isAnonymous; bool get shareOnWall; bool get wallHidden; PrayerStatus get status; String? get adminReply; DateTime? get repliedAt; DateTime? get answeredAt; int get prayedCount;
/// Create a copy of PrayerRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrayerRequestCopyWith<PrayerRequest> get copyWith => _$PrayerRequestCopyWithImpl<PrayerRequest>(this as PrayerRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrayerRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isAnonymous, isAnonymous) || other.isAnonymous == isAnonymous)&&(identical(other.shareOnWall, shareOnWall) || other.shareOnWall == shareOnWall)&&(identical(other.wallHidden, wallHidden) || other.wallHidden == wallHidden)&&(identical(other.status, status) || other.status == status)&&(identical(other.adminReply, adminReply) || other.adminReply == adminReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt)&&(identical(other.prayedCount, prayedCount) || other.prayedCount == prayedCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,createdAt,isAnonymous,shareOnWall,wallHidden,status,adminReply,repliedAt,answeredAt,prayedCount);

@override
String toString() {
  return 'PrayerRequest(id: $id, message: $message, createdAt: $createdAt, isAnonymous: $isAnonymous, shareOnWall: $shareOnWall, wallHidden: $wallHidden, status: $status, adminReply: $adminReply, repliedAt: $repliedAt, answeredAt: $answeredAt, prayedCount: $prayedCount)';
}


}

/// @nodoc
abstract mixin class $PrayerRequestCopyWith<$Res>  {
  factory $PrayerRequestCopyWith(PrayerRequest value, $Res Function(PrayerRequest) _then) = _$PrayerRequestCopyWithImpl;
@useResult
$Res call({
 String id, String message, DateTime createdAt, bool isAnonymous, bool shareOnWall, bool wallHidden, PrayerStatus status, String? adminReply, DateTime? repliedAt, DateTime? answeredAt, int prayedCount
});




}
/// @nodoc
class _$PrayerRequestCopyWithImpl<$Res>
    implements $PrayerRequestCopyWith<$Res> {
  _$PrayerRequestCopyWithImpl(this._self, this._then);

  final PrayerRequest _self;
  final $Res Function(PrayerRequest) _then;

/// Create a copy of PrayerRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? message = null,Object? createdAt = null,Object? isAnonymous = null,Object? shareOnWall = null,Object? wallHidden = null,Object? status = null,Object? adminReply = freezed,Object? repliedAt = freezed,Object? answeredAt = freezed,Object? prayedCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isAnonymous: null == isAnonymous ? _self.isAnonymous : isAnonymous // ignore: cast_nullable_to_non_nullable
as bool,shareOnWall: null == shareOnWall ? _self.shareOnWall : shareOnWall // ignore: cast_nullable_to_non_nullable
as bool,wallHidden: null == wallHidden ? _self.wallHidden : wallHidden // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerStatus,adminReply: freezed == adminReply ? _self.adminReply : adminReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,prayedCount: null == prayedCount ? _self.prayedCount : prayedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PrayerRequest].
extension PrayerRequestPatterns on PrayerRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrayerRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrayerRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrayerRequest value)  $default,){
final _that = this;
switch (_that) {
case _PrayerRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrayerRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PrayerRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String message,  DateTime createdAt,  bool isAnonymous,  bool shareOnWall,  bool wallHidden,  PrayerStatus status,  String? adminReply,  DateTime? repliedAt,  DateTime? answeredAt,  int prayedCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrayerRequest() when $default != null:
return $default(_that.id,_that.message,_that.createdAt,_that.isAnonymous,_that.shareOnWall,_that.wallHidden,_that.status,_that.adminReply,_that.repliedAt,_that.answeredAt,_that.prayedCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String message,  DateTime createdAt,  bool isAnonymous,  bool shareOnWall,  bool wallHidden,  PrayerStatus status,  String? adminReply,  DateTime? repliedAt,  DateTime? answeredAt,  int prayedCount)  $default,) {final _that = this;
switch (_that) {
case _PrayerRequest():
return $default(_that.id,_that.message,_that.createdAt,_that.isAnonymous,_that.shareOnWall,_that.wallHidden,_that.status,_that.adminReply,_that.repliedAt,_that.answeredAt,_that.prayedCount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String message,  DateTime createdAt,  bool isAnonymous,  bool shareOnWall,  bool wallHidden,  PrayerStatus status,  String? adminReply,  DateTime? repliedAt,  DateTime? answeredAt,  int prayedCount)?  $default,) {final _that = this;
switch (_that) {
case _PrayerRequest() when $default != null:
return $default(_that.id,_that.message,_that.createdAt,_that.isAnonymous,_that.shareOnWall,_that.wallHidden,_that.status,_that.adminReply,_that.repliedAt,_that.answeredAt,_that.prayedCount);case _:
  return null;

}
}

}

/// @nodoc


class _PrayerRequest implements PrayerRequest {
  const _PrayerRequest({required this.id, required this.message, required this.createdAt, this.isAnonymous = false, this.shareOnWall = false, this.wallHidden = false, this.status = PrayerStatus.pending, this.adminReply, this.repliedAt, this.answeredAt, this.prayedCount = 0});
  

@override final  String id;
@override final  String message;
@override final  DateTime createdAt;
@override@JsonKey() final  bool isAnonymous;
@override@JsonKey() final  bool shareOnWall;
@override@JsonKey() final  bool wallHidden;
@override@JsonKey() final  PrayerStatus status;
@override final  String? adminReply;
@override final  DateTime? repliedAt;
@override final  DateTime? answeredAt;
@override@JsonKey() final  int prayedCount;

/// Create a copy of PrayerRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrayerRequestCopyWith<_PrayerRequest> get copyWith => __$PrayerRequestCopyWithImpl<_PrayerRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrayerRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isAnonymous, isAnonymous) || other.isAnonymous == isAnonymous)&&(identical(other.shareOnWall, shareOnWall) || other.shareOnWall == shareOnWall)&&(identical(other.wallHidden, wallHidden) || other.wallHidden == wallHidden)&&(identical(other.status, status) || other.status == status)&&(identical(other.adminReply, adminReply) || other.adminReply == adminReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt)&&(identical(other.prayedCount, prayedCount) || other.prayedCount == prayedCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,createdAt,isAnonymous,shareOnWall,wallHidden,status,adminReply,repliedAt,answeredAt,prayedCount);

@override
String toString() {
  return 'PrayerRequest(id: $id, message: $message, createdAt: $createdAt, isAnonymous: $isAnonymous, shareOnWall: $shareOnWall, wallHidden: $wallHidden, status: $status, adminReply: $adminReply, repliedAt: $repliedAt, answeredAt: $answeredAt, prayedCount: $prayedCount)';
}


}

/// @nodoc
abstract mixin class _$PrayerRequestCopyWith<$Res> implements $PrayerRequestCopyWith<$Res> {
  factory _$PrayerRequestCopyWith(_PrayerRequest value, $Res Function(_PrayerRequest) _then) = __$PrayerRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String message, DateTime createdAt, bool isAnonymous, bool shareOnWall, bool wallHidden, PrayerStatus status, String? adminReply, DateTime? repliedAt, DateTime? answeredAt, int prayedCount
});




}
/// @nodoc
class __$PrayerRequestCopyWithImpl<$Res>
    implements _$PrayerRequestCopyWith<$Res> {
  __$PrayerRequestCopyWithImpl(this._self, this._then);

  final _PrayerRequest _self;
  final $Res Function(_PrayerRequest) _then;

/// Create a copy of PrayerRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? message = null,Object? createdAt = null,Object? isAnonymous = null,Object? shareOnWall = null,Object? wallHidden = null,Object? status = null,Object? adminReply = freezed,Object? repliedAt = freezed,Object? answeredAt = freezed,Object? prayedCount = null,}) {
  return _then(_PrayerRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isAnonymous: null == isAnonymous ? _self.isAnonymous : isAnonymous // ignore: cast_nullable_to_non_nullable
as bool,shareOnWall: null == shareOnWall ? _self.shareOnWall : shareOnWall // ignore: cast_nullable_to_non_nullable
as bool,wallHidden: null == wallHidden ? _self.wallHidden : wallHidden // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerStatus,adminReply: freezed == adminReply ? _self.adminReply : adminReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,prayedCount: null == prayedCount ? _self.prayedCount : prayedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
