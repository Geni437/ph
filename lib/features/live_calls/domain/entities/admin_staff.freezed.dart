// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_staff.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminStaff {

 String get id; String get displayName; String? get avatarUrl;
/// Create a copy of AdminStaff
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminStaffCopyWith<AdminStaff> get copyWith => _$AdminStaffCopyWithImpl<AdminStaff>(this as AdminStaff, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminStaff&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,displayName,avatarUrl);

@override
String toString() {
  return 'AdminStaff(id: $id, displayName: $displayName, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class $AdminStaffCopyWith<$Res>  {
  factory $AdminStaffCopyWith(AdminStaff value, $Res Function(AdminStaff) _then) = _$AdminStaffCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, String? avatarUrl
});




}
/// @nodoc
class _$AdminStaffCopyWithImpl<$Res>
    implements $AdminStaffCopyWith<$Res> {
  _$AdminStaffCopyWithImpl(this._self, this._then);

  final AdminStaff _self;
  final $Res Function(AdminStaff) _then;

/// Create a copy of AdminStaff
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? avatarUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminStaff].
extension AdminStaffPatterns on AdminStaff {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminStaff value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminStaff() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminStaff value)  $default,){
final _that = this;
switch (_that) {
case _AdminStaff():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminStaff value)?  $default,){
final _that = this;
switch (_that) {
case _AdminStaff() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  String? avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminStaff() when $default != null:
return $default(_that.id,_that.displayName,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  String? avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _AdminStaff():
return $default(_that.id,_that.displayName,_that.avatarUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  String? avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _AdminStaff() when $default != null:
return $default(_that.id,_that.displayName,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc


class _AdminStaff implements AdminStaff {
  const _AdminStaff({required this.id, required this.displayName, this.avatarUrl});
  

@override final  String id;
@override final  String displayName;
@override final  String? avatarUrl;

/// Create a copy of AdminStaff
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminStaffCopyWith<_AdminStaff> get copyWith => __$AdminStaffCopyWithImpl<_AdminStaff>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminStaff&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,displayName,avatarUrl);

@override
String toString() {
  return 'AdminStaff(id: $id, displayName: $displayName, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$AdminStaffCopyWith<$Res> implements $AdminStaffCopyWith<$Res> {
  factory _$AdminStaffCopyWith(_AdminStaff value, $Res Function(_AdminStaff) _then) = __$AdminStaffCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, String? avatarUrl
});




}
/// @nodoc
class __$AdminStaffCopyWithImpl<$Res>
    implements _$AdminStaffCopyWith<$Res> {
  __$AdminStaffCopyWithImpl(this._self, this._then);

  final _AdminStaff _self;
  final $Res Function(_AdminStaff) _then;

/// Create a copy of AdminStaff
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? avatarUrl = freezed,}) {
  return _then(_AdminStaff(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
