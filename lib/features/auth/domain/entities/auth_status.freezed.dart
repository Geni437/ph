// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthStatus {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthStatus()';
}


}

/// @nodoc
class $AuthStatusCopyWith<$Res>  {
$AuthStatusCopyWith(AuthStatus _, $Res Function(AuthStatus) __);
}


/// Adds pattern-matching-related methods to [AuthStatus].
extension AuthStatusPatterns on AuthStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthStatusUnknown value)?  unknown,TResult Function( AuthStatusAuthenticated value)?  authenticated,TResult Function( AuthStatusUnauthenticated value)?  unauthenticated,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthStatusUnknown() when unknown != null:
return unknown(_that);case AuthStatusAuthenticated() when authenticated != null:
return authenticated(_that);case AuthStatusUnauthenticated() when unauthenticated != null:
return unauthenticated(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthStatusUnknown value)  unknown,required TResult Function( AuthStatusAuthenticated value)  authenticated,required TResult Function( AuthStatusUnauthenticated value)  unauthenticated,}){
final _that = this;
switch (_that) {
case AuthStatusUnknown():
return unknown(_that);case AuthStatusAuthenticated():
return authenticated(_that);case AuthStatusUnauthenticated():
return unauthenticated(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthStatusUnknown value)?  unknown,TResult? Function( AuthStatusAuthenticated value)?  authenticated,TResult? Function( AuthStatusUnauthenticated value)?  unauthenticated,}){
final _that = this;
switch (_that) {
case AuthStatusUnknown() when unknown != null:
return unknown(_that);case AuthStatusAuthenticated() when authenticated != null:
return authenticated(_that);case AuthStatusUnauthenticated() when unauthenticated != null:
return unauthenticated(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unknown,TResult Function( AppUser user)?  authenticated,TResult Function()?  unauthenticated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthStatusUnknown() when unknown != null:
return unknown();case AuthStatusAuthenticated() when authenticated != null:
return authenticated(_that.user);case AuthStatusUnauthenticated() when unauthenticated != null:
return unauthenticated();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unknown,required TResult Function( AppUser user)  authenticated,required TResult Function()  unauthenticated,}) {final _that = this;
switch (_that) {
case AuthStatusUnknown():
return unknown();case AuthStatusAuthenticated():
return authenticated(_that.user);case AuthStatusUnauthenticated():
return unauthenticated();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unknown,TResult? Function( AppUser user)?  authenticated,TResult? Function()?  unauthenticated,}) {final _that = this;
switch (_that) {
case AuthStatusUnknown() when unknown != null:
return unknown();case AuthStatusAuthenticated() when authenticated != null:
return authenticated(_that.user);case AuthStatusUnauthenticated() when unauthenticated != null:
return unauthenticated();case _:
  return null;

}
}

}

/// @nodoc


class AuthStatusUnknown implements AuthStatus {
  const AuthStatusUnknown();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthStatusUnknown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthStatus.unknown()';
}


}




/// @nodoc


class AuthStatusAuthenticated implements AuthStatus {
  const AuthStatusAuthenticated(this.user);
  

 final  AppUser user;

/// Create a copy of AuthStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthStatusAuthenticatedCopyWith<AuthStatusAuthenticated> get copyWith => _$AuthStatusAuthenticatedCopyWithImpl<AuthStatusAuthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthStatusAuthenticated&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'AuthStatus.authenticated(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthStatusAuthenticatedCopyWith<$Res> implements $AuthStatusCopyWith<$Res> {
  factory $AuthStatusAuthenticatedCopyWith(AuthStatusAuthenticated value, $Res Function(AuthStatusAuthenticated) _then) = _$AuthStatusAuthenticatedCopyWithImpl;
@useResult
$Res call({
 AppUser user
});


$AppUserCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthStatusAuthenticatedCopyWithImpl<$Res>
    implements $AuthStatusAuthenticatedCopyWith<$Res> {
  _$AuthStatusAuthenticatedCopyWithImpl(this._self, this._then);

  final AuthStatusAuthenticated _self;
  final $Res Function(AuthStatusAuthenticated) _then;

/// Create a copy of AuthStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(AuthStatusAuthenticated(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AppUser,
  ));
}

/// Create a copy of AuthStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppUserCopyWith<$Res> get user {
  
  return $AppUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class AuthStatusUnauthenticated implements AuthStatus {
  const AuthStatusUnauthenticated();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthStatusUnauthenticated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthStatus.unauthenticated()';
}


}




// dart format on
