// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_call_participant.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupCallParticipant {

 String get userId; String get displayName; GroupCallParticipantStatus get status; String? get avatarUrl;
/// Create a copy of GroupCallParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCallParticipantCopyWith<GroupCallParticipant> get copyWith => _$GroupCallParticipantCopyWithImpl<GroupCallParticipant>(this as GroupCallParticipant, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupCallParticipant&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.status, status) || other.status == status)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,userId,displayName,status,avatarUrl);

@override
String toString() {
  return 'GroupCallParticipant(userId: $userId, displayName: $displayName, status: $status, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class $GroupCallParticipantCopyWith<$Res>  {
  factory $GroupCallParticipantCopyWith(GroupCallParticipant value, $Res Function(GroupCallParticipant) _then) = _$GroupCallParticipantCopyWithImpl;
@useResult
$Res call({
 String userId, String displayName, GroupCallParticipantStatus status, String? avatarUrl
});




}
/// @nodoc
class _$GroupCallParticipantCopyWithImpl<$Res>
    implements $GroupCallParticipantCopyWith<$Res> {
  _$GroupCallParticipantCopyWithImpl(this._self, this._then);

  final GroupCallParticipant _self;
  final $Res Function(GroupCallParticipant) _then;

/// Create a copy of GroupCallParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? displayName = null,Object? status = null,Object? avatarUrl = freezed,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupCallParticipantStatus,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupCallParticipant].
extension GroupCallParticipantPatterns on GroupCallParticipant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupCallParticipant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupCallParticipant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupCallParticipant value)  $default,){
final _that = this;
switch (_that) {
case _GroupCallParticipant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupCallParticipant value)?  $default,){
final _that = this;
switch (_that) {
case _GroupCallParticipant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String displayName,  GroupCallParticipantStatus status,  String? avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupCallParticipant() when $default != null:
return $default(_that.userId,_that.displayName,_that.status,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String displayName,  GroupCallParticipantStatus status,  String? avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _GroupCallParticipant():
return $default(_that.userId,_that.displayName,_that.status,_that.avatarUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String displayName,  GroupCallParticipantStatus status,  String? avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _GroupCallParticipant() when $default != null:
return $default(_that.userId,_that.displayName,_that.status,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc


class _GroupCallParticipant implements GroupCallParticipant {
  const _GroupCallParticipant({required this.userId, required this.displayName, required this.status, this.avatarUrl});
  

@override final  String userId;
@override final  String displayName;
@override final  GroupCallParticipantStatus status;
@override final  String? avatarUrl;

/// Create a copy of GroupCallParticipant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupCallParticipantCopyWith<_GroupCallParticipant> get copyWith => __$GroupCallParticipantCopyWithImpl<_GroupCallParticipant>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupCallParticipant&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.status, status) || other.status == status)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,userId,displayName,status,avatarUrl);

@override
String toString() {
  return 'GroupCallParticipant(userId: $userId, displayName: $displayName, status: $status, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$GroupCallParticipantCopyWith<$Res> implements $GroupCallParticipantCopyWith<$Res> {
  factory _$GroupCallParticipantCopyWith(_GroupCallParticipant value, $Res Function(_GroupCallParticipant) _then) = __$GroupCallParticipantCopyWithImpl;
@override @useResult
$Res call({
 String userId, String displayName, GroupCallParticipantStatus status, String? avatarUrl
});




}
/// @nodoc
class __$GroupCallParticipantCopyWithImpl<$Res>
    implements _$GroupCallParticipantCopyWith<$Res> {
  __$GroupCallParticipantCopyWithImpl(this._self, this._then);

  final _GroupCallParticipant _self;
  final $Res Function(_GroupCallParticipant) _then;

/// Create a copy of GroupCallParticipant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? displayName = null,Object? status = null,Object? avatarUrl = freezed,}) {
  return _then(_GroupCallParticipant(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupCallParticipantStatus,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
