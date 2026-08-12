// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_rsvp.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventRsvp {

 String get eventId; RsvpStatus get status; int get guestCount;
/// Create a copy of EventRsvp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventRsvpCopyWith<EventRsvp> get copyWith => _$EventRsvpCopyWithImpl<EventRsvp>(this as EventRsvp, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventRsvp&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.status, status) || other.status == status)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount));
}


@override
int get hashCode => Object.hash(runtimeType,eventId,status,guestCount);

@override
String toString() {
  return 'EventRsvp(eventId: $eventId, status: $status, guestCount: $guestCount)';
}


}

/// @nodoc
abstract mixin class $EventRsvpCopyWith<$Res>  {
  factory $EventRsvpCopyWith(EventRsvp value, $Res Function(EventRsvp) _then) = _$EventRsvpCopyWithImpl;
@useResult
$Res call({
 String eventId, RsvpStatus status, int guestCount
});




}
/// @nodoc
class _$EventRsvpCopyWithImpl<$Res>
    implements $EventRsvpCopyWith<$Res> {
  _$EventRsvpCopyWithImpl(this._self, this._then);

  final EventRsvp _self;
  final $Res Function(EventRsvp) _then;

/// Create a copy of EventRsvp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? status = null,Object? guestCount = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RsvpStatus,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [EventRsvp].
extension EventRsvpPatterns on EventRsvp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventRsvp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventRsvp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventRsvp value)  $default,){
final _that = this;
switch (_that) {
case _EventRsvp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventRsvp value)?  $default,){
final _that = this;
switch (_that) {
case _EventRsvp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  RsvpStatus status,  int guestCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventRsvp() when $default != null:
return $default(_that.eventId,_that.status,_that.guestCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  RsvpStatus status,  int guestCount)  $default,) {final _that = this;
switch (_that) {
case _EventRsvp():
return $default(_that.eventId,_that.status,_that.guestCount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  RsvpStatus status,  int guestCount)?  $default,) {final _that = this;
switch (_that) {
case _EventRsvp() when $default != null:
return $default(_that.eventId,_that.status,_that.guestCount);case _:
  return null;

}
}

}

/// @nodoc


class _EventRsvp implements EventRsvp {
  const _EventRsvp({required this.eventId, required this.status, required this.guestCount});
  

@override final  String eventId;
@override final  RsvpStatus status;
@override final  int guestCount;

/// Create a copy of EventRsvp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventRsvpCopyWith<_EventRsvp> get copyWith => __$EventRsvpCopyWithImpl<_EventRsvp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventRsvp&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.status, status) || other.status == status)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount));
}


@override
int get hashCode => Object.hash(runtimeType,eventId,status,guestCount);

@override
String toString() {
  return 'EventRsvp(eventId: $eventId, status: $status, guestCount: $guestCount)';
}


}

/// @nodoc
abstract mixin class _$EventRsvpCopyWith<$Res> implements $EventRsvpCopyWith<$Res> {
  factory _$EventRsvpCopyWith(_EventRsvp value, $Res Function(_EventRsvp) _then) = __$EventRsvpCopyWithImpl;
@override @useResult
$Res call({
 String eventId, RsvpStatus status, int guestCount
});




}
/// @nodoc
class __$EventRsvpCopyWithImpl<$Res>
    implements _$EventRsvpCopyWith<$Res> {
  __$EventRsvpCopyWithImpl(this._self, this._then);

  final _EventRsvp _self;
  final $Res Function(_EventRsvp) _then;

/// Create a copy of EventRsvp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? status = null,Object? guestCount = null,}) {
  return _then(_EventRsvp(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RsvpStatus,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
