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

 String get id; String get message; PrayerRequestStatus get status; DateTime get createdAt; String? get ministryId; String? get ministryName; String? get adminReply; DateTime? get repliedAt;
/// Create a copy of PrayerRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrayerRequestCopyWith<PrayerRequest> get copyWith => _$PrayerRequestCopyWithImpl<PrayerRequest>(this as PrayerRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrayerRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.ministryId, ministryId) || other.ministryId == ministryId)&&(identical(other.ministryName, ministryName) || other.ministryName == ministryName)&&(identical(other.adminReply, adminReply) || other.adminReply == adminReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,status,createdAt,ministryId,ministryName,adminReply,repliedAt);

@override
String toString() {
  return 'PrayerRequest(id: $id, message: $message, status: $status, createdAt: $createdAt, ministryId: $ministryId, ministryName: $ministryName, adminReply: $adminReply, repliedAt: $repliedAt)';
}


}

/// @nodoc
abstract mixin class $PrayerRequestCopyWith<$Res>  {
  factory $PrayerRequestCopyWith(PrayerRequest value, $Res Function(PrayerRequest) _then) = _$PrayerRequestCopyWithImpl;
@useResult
$Res call({
 String id, String message, PrayerRequestStatus status, DateTime createdAt, String? ministryId, String? ministryName, String? adminReply, DateTime? repliedAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? message = null,Object? status = null,Object? createdAt = null,Object? ministryId = freezed,Object? ministryName = freezed,Object? adminReply = freezed,Object? repliedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,ministryId: freezed == ministryId ? _self.ministryId : ministryId // ignore: cast_nullable_to_non_nullable
as String?,ministryName: freezed == ministryName ? _self.ministryName : ministryName // ignore: cast_nullable_to_non_nullable
as String?,adminReply: freezed == adminReply ? _self.adminReply : adminReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String message,  PrayerRequestStatus status,  DateTime createdAt,  String? ministryId,  String? ministryName,  String? adminReply,  DateTime? repliedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrayerRequest() when $default != null:
return $default(_that.id,_that.message,_that.status,_that.createdAt,_that.ministryId,_that.ministryName,_that.adminReply,_that.repliedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String message,  PrayerRequestStatus status,  DateTime createdAt,  String? ministryId,  String? ministryName,  String? adminReply,  DateTime? repliedAt)  $default,) {final _that = this;
switch (_that) {
case _PrayerRequest():
return $default(_that.id,_that.message,_that.status,_that.createdAt,_that.ministryId,_that.ministryName,_that.adminReply,_that.repliedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String message,  PrayerRequestStatus status,  DateTime createdAt,  String? ministryId,  String? ministryName,  String? adminReply,  DateTime? repliedAt)?  $default,) {final _that = this;
switch (_that) {
case _PrayerRequest() when $default != null:
return $default(_that.id,_that.message,_that.status,_that.createdAt,_that.ministryId,_that.ministryName,_that.adminReply,_that.repliedAt);case _:
  return null;

}
}

}

/// @nodoc


class _PrayerRequest implements PrayerRequest {
  const _PrayerRequest({required this.id, required this.message, required this.status, required this.createdAt, this.ministryId, this.ministryName, this.adminReply, this.repliedAt});
  

@override final  String id;
@override final  String message;
@override final  PrayerRequestStatus status;
@override final  DateTime createdAt;
@override final  String? ministryId;
@override final  String? ministryName;
@override final  String? adminReply;
@override final  DateTime? repliedAt;

/// Create a copy of PrayerRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrayerRequestCopyWith<_PrayerRequest> get copyWith => __$PrayerRequestCopyWithImpl<_PrayerRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrayerRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.ministryId, ministryId) || other.ministryId == ministryId)&&(identical(other.ministryName, ministryName) || other.ministryName == ministryName)&&(identical(other.adminReply, adminReply) || other.adminReply == adminReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,status,createdAt,ministryId,ministryName,adminReply,repliedAt);

@override
String toString() {
  return 'PrayerRequest(id: $id, message: $message, status: $status, createdAt: $createdAt, ministryId: $ministryId, ministryName: $ministryName, adminReply: $adminReply, repliedAt: $repliedAt)';
}


}

/// @nodoc
abstract mixin class _$PrayerRequestCopyWith<$Res> implements $PrayerRequestCopyWith<$Res> {
  factory _$PrayerRequestCopyWith(_PrayerRequest value, $Res Function(_PrayerRequest) _then) = __$PrayerRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String message, PrayerRequestStatus status, DateTime createdAt, String? ministryId, String? ministryName, String? adminReply, DateTime? repliedAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? message = null,Object? status = null,Object? createdAt = null,Object? ministryId = freezed,Object? ministryName = freezed,Object? adminReply = freezed,Object? repliedAt = freezed,}) {
  return _then(_PrayerRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,ministryId: freezed == ministryId ? _self.ministryId : ministryId // ignore: cast_nullable_to_non_nullable
as String?,ministryName: freezed == ministryName ? _self.ministryName : ministryName // ignore: cast_nullable_to_non_nullable
as String?,adminReply: freezed == adminReply ? _self.adminReply : adminReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
