// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CallRequest {

 String get id; String get requesterId; String get requesterName; DateTime get preferredTime; String get reason; CallRequestStatus get status; String? get requesterAvatarUrl; String? get assignedAdminId; String? get assignedAdminName; DateTime? get scheduledTime; DateTime? get previousScheduledTime; DateTime? get callStartedAt; DateTime? get callEndedAt;
/// Create a copy of CallRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CallRequestCopyWith<CallRequest> get copyWith => _$CallRequestCopyWithImpl<CallRequest>(this as CallRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CallRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.requesterId, requesterId) || other.requesterId == requesterId)&&(identical(other.requesterName, requesterName) || other.requesterName == requesterName)&&(identical(other.preferredTime, preferredTime) || other.preferredTime == preferredTime)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status)&&(identical(other.requesterAvatarUrl, requesterAvatarUrl) || other.requesterAvatarUrl == requesterAvatarUrl)&&(identical(other.assignedAdminId, assignedAdminId) || other.assignedAdminId == assignedAdminId)&&(identical(other.assignedAdminName, assignedAdminName) || other.assignedAdminName == assignedAdminName)&&(identical(other.scheduledTime, scheduledTime) || other.scheduledTime == scheduledTime)&&(identical(other.previousScheduledTime, previousScheduledTime) || other.previousScheduledTime == previousScheduledTime)&&(identical(other.callStartedAt, callStartedAt) || other.callStartedAt == callStartedAt)&&(identical(other.callEndedAt, callEndedAt) || other.callEndedAt == callEndedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,requesterId,requesterName,preferredTime,reason,status,requesterAvatarUrl,assignedAdminId,assignedAdminName,scheduledTime,previousScheduledTime,callStartedAt,callEndedAt);

@override
String toString() {
  return 'CallRequest(id: $id, requesterId: $requesterId, requesterName: $requesterName, preferredTime: $preferredTime, reason: $reason, status: $status, requesterAvatarUrl: $requesterAvatarUrl, assignedAdminId: $assignedAdminId, assignedAdminName: $assignedAdminName, scheduledTime: $scheduledTime, previousScheduledTime: $previousScheduledTime, callStartedAt: $callStartedAt, callEndedAt: $callEndedAt)';
}


}

/// @nodoc
abstract mixin class $CallRequestCopyWith<$Res>  {
  factory $CallRequestCopyWith(CallRequest value, $Res Function(CallRequest) _then) = _$CallRequestCopyWithImpl;
@useResult
$Res call({
 String id, String requesterId, String requesterName, DateTime preferredTime, String reason, CallRequestStatus status, String? requesterAvatarUrl, String? assignedAdminId, String? assignedAdminName, DateTime? scheduledTime, DateTime? previousScheduledTime, DateTime? callStartedAt, DateTime? callEndedAt
});




}
/// @nodoc
class _$CallRequestCopyWithImpl<$Res>
    implements $CallRequestCopyWith<$Res> {
  _$CallRequestCopyWithImpl(this._self, this._then);

  final CallRequest _self;
  final $Res Function(CallRequest) _then;

/// Create a copy of CallRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? requesterId = null,Object? requesterName = null,Object? preferredTime = null,Object? reason = null,Object? status = null,Object? requesterAvatarUrl = freezed,Object? assignedAdminId = freezed,Object? assignedAdminName = freezed,Object? scheduledTime = freezed,Object? previousScheduledTime = freezed,Object? callStartedAt = freezed,Object? callEndedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,requesterId: null == requesterId ? _self.requesterId : requesterId // ignore: cast_nullable_to_non_nullable
as String,requesterName: null == requesterName ? _self.requesterName : requesterName // ignore: cast_nullable_to_non_nullable
as String,preferredTime: null == preferredTime ? _self.preferredTime : preferredTime // ignore: cast_nullable_to_non_nullable
as DateTime,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CallRequestStatus,requesterAvatarUrl: freezed == requesterAvatarUrl ? _self.requesterAvatarUrl : requesterAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,assignedAdminId: freezed == assignedAdminId ? _self.assignedAdminId : assignedAdminId // ignore: cast_nullable_to_non_nullable
as String?,assignedAdminName: freezed == assignedAdminName ? _self.assignedAdminName : assignedAdminName // ignore: cast_nullable_to_non_nullable
as String?,scheduledTime: freezed == scheduledTime ? _self.scheduledTime : scheduledTime // ignore: cast_nullable_to_non_nullable
as DateTime?,previousScheduledTime: freezed == previousScheduledTime ? _self.previousScheduledTime : previousScheduledTime // ignore: cast_nullable_to_non_nullable
as DateTime?,callStartedAt: freezed == callStartedAt ? _self.callStartedAt : callStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,callEndedAt: freezed == callEndedAt ? _self.callEndedAt : callEndedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CallRequest].
extension CallRequestPatterns on CallRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CallRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CallRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CallRequest value)  $default,){
final _that = this;
switch (_that) {
case _CallRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CallRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CallRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String requesterId,  String requesterName,  DateTime preferredTime,  String reason,  CallRequestStatus status,  String? requesterAvatarUrl,  String? assignedAdminId,  String? assignedAdminName,  DateTime? scheduledTime,  DateTime? previousScheduledTime,  DateTime? callStartedAt,  DateTime? callEndedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CallRequest() when $default != null:
return $default(_that.id,_that.requesterId,_that.requesterName,_that.preferredTime,_that.reason,_that.status,_that.requesterAvatarUrl,_that.assignedAdminId,_that.assignedAdminName,_that.scheduledTime,_that.previousScheduledTime,_that.callStartedAt,_that.callEndedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String requesterId,  String requesterName,  DateTime preferredTime,  String reason,  CallRequestStatus status,  String? requesterAvatarUrl,  String? assignedAdminId,  String? assignedAdminName,  DateTime? scheduledTime,  DateTime? previousScheduledTime,  DateTime? callStartedAt,  DateTime? callEndedAt)  $default,) {final _that = this;
switch (_that) {
case _CallRequest():
return $default(_that.id,_that.requesterId,_that.requesterName,_that.preferredTime,_that.reason,_that.status,_that.requesterAvatarUrl,_that.assignedAdminId,_that.assignedAdminName,_that.scheduledTime,_that.previousScheduledTime,_that.callStartedAt,_that.callEndedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String requesterId,  String requesterName,  DateTime preferredTime,  String reason,  CallRequestStatus status,  String? requesterAvatarUrl,  String? assignedAdminId,  String? assignedAdminName,  DateTime? scheduledTime,  DateTime? previousScheduledTime,  DateTime? callStartedAt,  DateTime? callEndedAt)?  $default,) {final _that = this;
switch (_that) {
case _CallRequest() when $default != null:
return $default(_that.id,_that.requesterId,_that.requesterName,_that.preferredTime,_that.reason,_that.status,_that.requesterAvatarUrl,_that.assignedAdminId,_that.assignedAdminName,_that.scheduledTime,_that.previousScheduledTime,_that.callStartedAt,_that.callEndedAt);case _:
  return null;

}
}

}

/// @nodoc


class _CallRequest implements CallRequest {
  const _CallRequest({required this.id, required this.requesterId, required this.requesterName, required this.preferredTime, required this.reason, required this.status, this.requesterAvatarUrl, this.assignedAdminId, this.assignedAdminName, this.scheduledTime, this.previousScheduledTime, this.callStartedAt, this.callEndedAt});
  

@override final  String id;
@override final  String requesterId;
@override final  String requesterName;
@override final  DateTime preferredTime;
@override final  String reason;
@override final  CallRequestStatus status;
@override final  String? requesterAvatarUrl;
@override final  String? assignedAdminId;
@override final  String? assignedAdminName;
@override final  DateTime? scheduledTime;
@override final  DateTime? previousScheduledTime;
@override final  DateTime? callStartedAt;
@override final  DateTime? callEndedAt;

/// Create a copy of CallRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CallRequestCopyWith<_CallRequest> get copyWith => __$CallRequestCopyWithImpl<_CallRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CallRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.requesterId, requesterId) || other.requesterId == requesterId)&&(identical(other.requesterName, requesterName) || other.requesterName == requesterName)&&(identical(other.preferredTime, preferredTime) || other.preferredTime == preferredTime)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status)&&(identical(other.requesterAvatarUrl, requesterAvatarUrl) || other.requesterAvatarUrl == requesterAvatarUrl)&&(identical(other.assignedAdminId, assignedAdminId) || other.assignedAdminId == assignedAdminId)&&(identical(other.assignedAdminName, assignedAdminName) || other.assignedAdminName == assignedAdminName)&&(identical(other.scheduledTime, scheduledTime) || other.scheduledTime == scheduledTime)&&(identical(other.previousScheduledTime, previousScheduledTime) || other.previousScheduledTime == previousScheduledTime)&&(identical(other.callStartedAt, callStartedAt) || other.callStartedAt == callStartedAt)&&(identical(other.callEndedAt, callEndedAt) || other.callEndedAt == callEndedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,requesterId,requesterName,preferredTime,reason,status,requesterAvatarUrl,assignedAdminId,assignedAdminName,scheduledTime,previousScheduledTime,callStartedAt,callEndedAt);

@override
String toString() {
  return 'CallRequest(id: $id, requesterId: $requesterId, requesterName: $requesterName, preferredTime: $preferredTime, reason: $reason, status: $status, requesterAvatarUrl: $requesterAvatarUrl, assignedAdminId: $assignedAdminId, assignedAdminName: $assignedAdminName, scheduledTime: $scheduledTime, previousScheduledTime: $previousScheduledTime, callStartedAt: $callStartedAt, callEndedAt: $callEndedAt)';
}


}

/// @nodoc
abstract mixin class _$CallRequestCopyWith<$Res> implements $CallRequestCopyWith<$Res> {
  factory _$CallRequestCopyWith(_CallRequest value, $Res Function(_CallRequest) _then) = __$CallRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String requesterId, String requesterName, DateTime preferredTime, String reason, CallRequestStatus status, String? requesterAvatarUrl, String? assignedAdminId, String? assignedAdminName, DateTime? scheduledTime, DateTime? previousScheduledTime, DateTime? callStartedAt, DateTime? callEndedAt
});




}
/// @nodoc
class __$CallRequestCopyWithImpl<$Res>
    implements _$CallRequestCopyWith<$Res> {
  __$CallRequestCopyWithImpl(this._self, this._then);

  final _CallRequest _self;
  final $Res Function(_CallRequest) _then;

/// Create a copy of CallRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? requesterId = null,Object? requesterName = null,Object? preferredTime = null,Object? reason = null,Object? status = null,Object? requesterAvatarUrl = freezed,Object? assignedAdminId = freezed,Object? assignedAdminName = freezed,Object? scheduledTime = freezed,Object? previousScheduledTime = freezed,Object? callStartedAt = freezed,Object? callEndedAt = freezed,}) {
  return _then(_CallRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,requesterId: null == requesterId ? _self.requesterId : requesterId // ignore: cast_nullable_to_non_nullable
as String,requesterName: null == requesterName ? _self.requesterName : requesterName // ignore: cast_nullable_to_non_nullable
as String,preferredTime: null == preferredTime ? _self.preferredTime : preferredTime // ignore: cast_nullable_to_non_nullable
as DateTime,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CallRequestStatus,requesterAvatarUrl: freezed == requesterAvatarUrl ? _self.requesterAvatarUrl : requesterAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,assignedAdminId: freezed == assignedAdminId ? _self.assignedAdminId : assignedAdminId // ignore: cast_nullable_to_non_nullable
as String?,assignedAdminName: freezed == assignedAdminName ? _self.assignedAdminName : assignedAdminName // ignore: cast_nullable_to_non_nullable
as String?,scheduledTime: freezed == scheduledTime ? _self.scheduledTime : scheduledTime // ignore: cast_nullable_to_non_nullable
as DateTime?,previousScheduledTime: freezed == previousScheduledTime ? _self.previousScheduledTime : previousScheduledTime // ignore: cast_nullable_to_non_nullable
as DateTime?,callStartedAt: freezed == callStartedAt ? _self.callStartedAt : callStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,callEndedAt: freezed == callEndedAt ? _self.callEndedAt : callEndedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
