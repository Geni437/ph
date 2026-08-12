// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ministry_membership.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MinistryMembership {

 String get ministryId; MembershipStatus get status;
/// Create a copy of MinistryMembership
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MinistryMembershipCopyWith<MinistryMembership> get copyWith => _$MinistryMembershipCopyWithImpl<MinistryMembership>(this as MinistryMembership, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MinistryMembership&&(identical(other.ministryId, ministryId) || other.ministryId == ministryId)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,ministryId,status);

@override
String toString() {
  return 'MinistryMembership(ministryId: $ministryId, status: $status)';
}


}

/// @nodoc
abstract mixin class $MinistryMembershipCopyWith<$Res>  {
  factory $MinistryMembershipCopyWith(MinistryMembership value, $Res Function(MinistryMembership) _then) = _$MinistryMembershipCopyWithImpl;
@useResult
$Res call({
 String ministryId, MembershipStatus status
});




}
/// @nodoc
class _$MinistryMembershipCopyWithImpl<$Res>
    implements $MinistryMembershipCopyWith<$Res> {
  _$MinistryMembershipCopyWithImpl(this._self, this._then);

  final MinistryMembership _self;
  final $Res Function(MinistryMembership) _then;

/// Create a copy of MinistryMembership
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ministryId = null,Object? status = null,}) {
  return _then(_self.copyWith(
ministryId: null == ministryId ? _self.ministryId : ministryId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MembershipStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [MinistryMembership].
extension MinistryMembershipPatterns on MinistryMembership {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MinistryMembership value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MinistryMembership() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MinistryMembership value)  $default,){
final _that = this;
switch (_that) {
case _MinistryMembership():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MinistryMembership value)?  $default,){
final _that = this;
switch (_that) {
case _MinistryMembership() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ministryId,  MembershipStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MinistryMembership() when $default != null:
return $default(_that.ministryId,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ministryId,  MembershipStatus status)  $default,) {final _that = this;
switch (_that) {
case _MinistryMembership():
return $default(_that.ministryId,_that.status);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ministryId,  MembershipStatus status)?  $default,) {final _that = this;
switch (_that) {
case _MinistryMembership() when $default != null:
return $default(_that.ministryId,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _MinistryMembership implements MinistryMembership {
  const _MinistryMembership({required this.ministryId, required this.status});
  

@override final  String ministryId;
@override final  MembershipStatus status;

/// Create a copy of MinistryMembership
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MinistryMembershipCopyWith<_MinistryMembership> get copyWith => __$MinistryMembershipCopyWithImpl<_MinistryMembership>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MinistryMembership&&(identical(other.ministryId, ministryId) || other.ministryId == ministryId)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,ministryId,status);

@override
String toString() {
  return 'MinistryMembership(ministryId: $ministryId, status: $status)';
}


}

/// @nodoc
abstract mixin class _$MinistryMembershipCopyWith<$Res> implements $MinistryMembershipCopyWith<$Res> {
  factory _$MinistryMembershipCopyWith(_MinistryMembership value, $Res Function(_MinistryMembership) _then) = __$MinistryMembershipCopyWithImpl;
@override @useResult
$Res call({
 String ministryId, MembershipStatus status
});




}
/// @nodoc
class __$MinistryMembershipCopyWithImpl<$Res>
    implements _$MinistryMembershipCopyWith<$Res> {
  __$MinistryMembershipCopyWithImpl(this._self, this._then);

  final _MinistryMembership _self;
  final $Res Function(_MinistryMembership) _then;

/// Create a copy of MinistryMembership
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ministryId = null,Object? status = null,}) {
  return _then(_MinistryMembership(
ministryId: null == ministryId ? _self.ministryId : ministryId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MembershipStatus,
  ));
}


}

// dart format on
