// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_attendee.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventAttendee {

 String get rsvpId; String get userId; String get name; RsvpStatus get status; DateTime get answeredAt; String? get email; String? get phone; int get guestCount; bool get attended;
/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventAttendeeCopyWith<EventAttendee> get copyWith => _$EventAttendeeCopyWithImpl<EventAttendee>(this as EventAttendee, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventAttendee&&(identical(other.rsvpId, rsvpId) || other.rsvpId == rsvpId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount)&&(identical(other.attended, attended) || other.attended == attended));
}


@override
int get hashCode => Object.hash(runtimeType,rsvpId,userId,name,status,answeredAt,email,phone,guestCount,attended);

@override
String toString() {
  return 'EventAttendee(rsvpId: $rsvpId, userId: $userId, name: $name, status: $status, answeredAt: $answeredAt, email: $email, phone: $phone, guestCount: $guestCount, attended: $attended)';
}


}

/// @nodoc
abstract mixin class $EventAttendeeCopyWith<$Res>  {
  factory $EventAttendeeCopyWith(EventAttendee value, $Res Function(EventAttendee) _then) = _$EventAttendeeCopyWithImpl;
@useResult
$Res call({
 String rsvpId, String userId, String name, RsvpStatus status, DateTime answeredAt, String? email, String? phone, int guestCount, bool attended
});




}
/// @nodoc
class _$EventAttendeeCopyWithImpl<$Res>
    implements $EventAttendeeCopyWith<$Res> {
  _$EventAttendeeCopyWithImpl(this._self, this._then);

  final EventAttendee _self;
  final $Res Function(EventAttendee) _then;

/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rsvpId = null,Object? userId = null,Object? name = null,Object? status = null,Object? answeredAt = null,Object? email = freezed,Object? phone = freezed,Object? guestCount = null,Object? attended = null,}) {
  return _then(_self.copyWith(
rsvpId: null == rsvpId ? _self.rsvpId : rsvpId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RsvpStatus,answeredAt: null == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,attended: null == attended ? _self.attended : attended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventAttendee].
extension EventAttendeePatterns on EventAttendee {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventAttendee value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventAttendee value)  $default,){
final _that = this;
switch (_that) {
case _EventAttendee():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventAttendee value)?  $default,){
final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String rsvpId,  String userId,  String name,  RsvpStatus status,  DateTime answeredAt,  String? email,  String? phone,  int guestCount,  bool attended)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
return $default(_that.rsvpId,_that.userId,_that.name,_that.status,_that.answeredAt,_that.email,_that.phone,_that.guestCount,_that.attended);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String rsvpId,  String userId,  String name,  RsvpStatus status,  DateTime answeredAt,  String? email,  String? phone,  int guestCount,  bool attended)  $default,) {final _that = this;
switch (_that) {
case _EventAttendee():
return $default(_that.rsvpId,_that.userId,_that.name,_that.status,_that.answeredAt,_that.email,_that.phone,_that.guestCount,_that.attended);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String rsvpId,  String userId,  String name,  RsvpStatus status,  DateTime answeredAt,  String? email,  String? phone,  int guestCount,  bool attended)?  $default,) {final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
return $default(_that.rsvpId,_that.userId,_that.name,_that.status,_that.answeredAt,_that.email,_that.phone,_that.guestCount,_that.attended);case _:
  return null;

}
}

}

/// @nodoc


class _EventAttendee implements EventAttendee {
  const _EventAttendee({required this.rsvpId, required this.userId, required this.name, required this.status, required this.answeredAt, this.email, this.phone, this.guestCount = 0, this.attended = false});
  

@override final  String rsvpId;
@override final  String userId;
@override final  String name;
@override final  RsvpStatus status;
@override final  DateTime answeredAt;
@override final  String? email;
@override final  String? phone;
@override@JsonKey() final  int guestCount;
@override@JsonKey() final  bool attended;

/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventAttendeeCopyWith<_EventAttendee> get copyWith => __$EventAttendeeCopyWithImpl<_EventAttendee>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventAttendee&&(identical(other.rsvpId, rsvpId) || other.rsvpId == rsvpId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount)&&(identical(other.attended, attended) || other.attended == attended));
}


@override
int get hashCode => Object.hash(runtimeType,rsvpId,userId,name,status,answeredAt,email,phone,guestCount,attended);

@override
String toString() {
  return 'EventAttendee(rsvpId: $rsvpId, userId: $userId, name: $name, status: $status, answeredAt: $answeredAt, email: $email, phone: $phone, guestCount: $guestCount, attended: $attended)';
}


}

/// @nodoc
abstract mixin class _$EventAttendeeCopyWith<$Res> implements $EventAttendeeCopyWith<$Res> {
  factory _$EventAttendeeCopyWith(_EventAttendee value, $Res Function(_EventAttendee) _then) = __$EventAttendeeCopyWithImpl;
@override @useResult
$Res call({
 String rsvpId, String userId, String name, RsvpStatus status, DateTime answeredAt, String? email, String? phone, int guestCount, bool attended
});




}
/// @nodoc
class __$EventAttendeeCopyWithImpl<$Res>
    implements _$EventAttendeeCopyWith<$Res> {
  __$EventAttendeeCopyWithImpl(this._self, this._then);

  final _EventAttendee _self;
  final $Res Function(_EventAttendee) _then;

/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rsvpId = null,Object? userId = null,Object? name = null,Object? status = null,Object? answeredAt = null,Object? email = freezed,Object? phone = freezed,Object? guestCount = null,Object? attended = null,}) {
  return _then(_EventAttendee(
rsvpId: null == rsvpId ? _self.rsvpId : rsvpId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RsvpStatus,answeredAt: null == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,attended: null == attended ? _self.attended : attended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
