// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_prayer_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminPrayerRequest {

 String get id; String get message; bool get isAnonymous; PrayerRequestStatus get status; DateTime get createdAt; String? get requesterName; String? get ministryId; String? get ministryName; String? get adminReply;
/// Create a copy of AdminPrayerRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminPrayerRequestCopyWith<AdminPrayerRequest> get copyWith => _$AdminPrayerRequestCopyWithImpl<AdminPrayerRequest>(this as AdminPrayerRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminPrayerRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.isAnonymous, isAnonymous) || other.isAnonymous == isAnonymous)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.requesterName, requesterName) || other.requesterName == requesterName)&&(identical(other.ministryId, ministryId) || other.ministryId == ministryId)&&(identical(other.ministryName, ministryName) || other.ministryName == ministryName)&&(identical(other.adminReply, adminReply) || other.adminReply == adminReply));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,isAnonymous,status,createdAt,requesterName,ministryId,ministryName,adminReply);

@override
String toString() {
  return 'AdminPrayerRequest(id: $id, message: $message, isAnonymous: $isAnonymous, status: $status, createdAt: $createdAt, requesterName: $requesterName, ministryId: $ministryId, ministryName: $ministryName, adminReply: $adminReply)';
}


}

/// @nodoc
abstract mixin class $AdminPrayerRequestCopyWith<$Res>  {
  factory $AdminPrayerRequestCopyWith(AdminPrayerRequest value, $Res Function(AdminPrayerRequest) _then) = _$AdminPrayerRequestCopyWithImpl;
@useResult
$Res call({
 String id, String message, bool isAnonymous, PrayerRequestStatus status, DateTime createdAt, String? requesterName, String? ministryId, String? ministryName, String? adminReply
});




}
/// @nodoc
class _$AdminPrayerRequestCopyWithImpl<$Res>
    implements $AdminPrayerRequestCopyWith<$Res> {
  _$AdminPrayerRequestCopyWithImpl(this._self, this._then);

  final AdminPrayerRequest _self;
  final $Res Function(AdminPrayerRequest) _then;

/// Create a copy of AdminPrayerRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? message = null,Object? isAnonymous = null,Object? status = null,Object? createdAt = null,Object? requesterName = freezed,Object? ministryId = freezed,Object? ministryName = freezed,Object? adminReply = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,isAnonymous: null == isAnonymous ? _self.isAnonymous : isAnonymous // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,requesterName: freezed == requesterName ? _self.requesterName : requesterName // ignore: cast_nullable_to_non_nullable
as String?,ministryId: freezed == ministryId ? _self.ministryId : ministryId // ignore: cast_nullable_to_non_nullable
as String?,ministryName: freezed == ministryName ? _self.ministryName : ministryName // ignore: cast_nullable_to_non_nullable
as String?,adminReply: freezed == adminReply ? _self.adminReply : adminReply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminPrayerRequest].
extension AdminPrayerRequestPatterns on AdminPrayerRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminPrayerRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminPrayerRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminPrayerRequest value)  $default,){
final _that = this;
switch (_that) {
case _AdminPrayerRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminPrayerRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AdminPrayerRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String message,  bool isAnonymous,  PrayerRequestStatus status,  DateTime createdAt,  String? requesterName,  String? ministryId,  String? ministryName,  String? adminReply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminPrayerRequest() when $default != null:
return $default(_that.id,_that.message,_that.isAnonymous,_that.status,_that.createdAt,_that.requesterName,_that.ministryId,_that.ministryName,_that.adminReply);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String message,  bool isAnonymous,  PrayerRequestStatus status,  DateTime createdAt,  String? requesterName,  String? ministryId,  String? ministryName,  String? adminReply)  $default,) {final _that = this;
switch (_that) {
case _AdminPrayerRequest():
return $default(_that.id,_that.message,_that.isAnonymous,_that.status,_that.createdAt,_that.requesterName,_that.ministryId,_that.ministryName,_that.adminReply);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String message,  bool isAnonymous,  PrayerRequestStatus status,  DateTime createdAt,  String? requesterName,  String? ministryId,  String? ministryName,  String? adminReply)?  $default,) {final _that = this;
switch (_that) {
case _AdminPrayerRequest() when $default != null:
return $default(_that.id,_that.message,_that.isAnonymous,_that.status,_that.createdAt,_that.requesterName,_that.ministryId,_that.ministryName,_that.adminReply);case _:
  return null;

}
}

}

/// @nodoc


class _AdminPrayerRequest implements AdminPrayerRequest {
  const _AdminPrayerRequest({required this.id, required this.message, required this.isAnonymous, required this.status, required this.createdAt, this.requesterName, this.ministryId, this.ministryName, this.adminReply});
  

@override final  String id;
@override final  String message;
@override final  bool isAnonymous;
@override final  PrayerRequestStatus status;
@override final  DateTime createdAt;
@override final  String? requesterName;
@override final  String? ministryId;
@override final  String? ministryName;
@override final  String? adminReply;

/// Create a copy of AdminPrayerRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminPrayerRequestCopyWith<_AdminPrayerRequest> get copyWith => __$AdminPrayerRequestCopyWithImpl<_AdminPrayerRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminPrayerRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.isAnonymous, isAnonymous) || other.isAnonymous == isAnonymous)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.requesterName, requesterName) || other.requesterName == requesterName)&&(identical(other.ministryId, ministryId) || other.ministryId == ministryId)&&(identical(other.ministryName, ministryName) || other.ministryName == ministryName)&&(identical(other.adminReply, adminReply) || other.adminReply == adminReply));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,isAnonymous,status,createdAt,requesterName,ministryId,ministryName,adminReply);

@override
String toString() {
  return 'AdminPrayerRequest(id: $id, message: $message, isAnonymous: $isAnonymous, status: $status, createdAt: $createdAt, requesterName: $requesterName, ministryId: $ministryId, ministryName: $ministryName, adminReply: $adminReply)';
}


}

/// @nodoc
abstract mixin class _$AdminPrayerRequestCopyWith<$Res> implements $AdminPrayerRequestCopyWith<$Res> {
  factory _$AdminPrayerRequestCopyWith(_AdminPrayerRequest value, $Res Function(_AdminPrayerRequest) _then) = __$AdminPrayerRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String message, bool isAnonymous, PrayerRequestStatus status, DateTime createdAt, String? requesterName, String? ministryId, String? ministryName, String? adminReply
});




}
/// @nodoc
class __$AdminPrayerRequestCopyWithImpl<$Res>
    implements _$AdminPrayerRequestCopyWith<$Res> {
  __$AdminPrayerRequestCopyWithImpl(this._self, this._then);

  final _AdminPrayerRequest _self;
  final $Res Function(_AdminPrayerRequest) _then;

/// Create a copy of AdminPrayerRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? message = null,Object? isAnonymous = null,Object? status = null,Object? createdAt = null,Object? requesterName = freezed,Object? ministryId = freezed,Object? ministryName = freezed,Object? adminReply = freezed,}) {
  return _then(_AdminPrayerRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,isAnonymous: null == isAnonymous ? _self.isAnonymous : isAnonymous // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PrayerRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,requesterName: freezed == requesterName ? _self.requesterName : requesterName // ignore: cast_nullable_to_non_nullable
as String?,ministryId: freezed == ministryId ? _self.ministryId : ministryId // ignore: cast_nullable_to_non_nullable
as String?,ministryName: freezed == ministryName ? _self.ministryName : ministryName // ignore: cast_nullable_to_non_nullable
as String?,adminReply: freezed == adminReply ? _self.adminReply : adminReply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
