// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agora_join_token.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgoraJoinToken {

 String get token; String get channelName;
/// Create a copy of AgoraJoinToken
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgoraJoinTokenCopyWith<AgoraJoinToken> get copyWith => _$AgoraJoinTokenCopyWithImpl<AgoraJoinToken>(this as AgoraJoinToken, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgoraJoinToken&&(identical(other.token, token) || other.token == token)&&(identical(other.channelName, channelName) || other.channelName == channelName));
}


@override
int get hashCode => Object.hash(runtimeType,token,channelName);

@override
String toString() {
  return 'AgoraJoinToken(token: $token, channelName: $channelName)';
}


}

/// @nodoc
abstract mixin class $AgoraJoinTokenCopyWith<$Res>  {
  factory $AgoraJoinTokenCopyWith(AgoraJoinToken value, $Res Function(AgoraJoinToken) _then) = _$AgoraJoinTokenCopyWithImpl;
@useResult
$Res call({
 String token, String channelName
});




}
/// @nodoc
class _$AgoraJoinTokenCopyWithImpl<$Res>
    implements $AgoraJoinTokenCopyWith<$Res> {
  _$AgoraJoinTokenCopyWithImpl(this._self, this._then);

  final AgoraJoinToken _self;
  final $Res Function(AgoraJoinToken) _then;

/// Create a copy of AgoraJoinToken
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? token = null,Object? channelName = null,}) {
  return _then(_self.copyWith(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,channelName: null == channelName ? _self.channelName : channelName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AgoraJoinToken].
extension AgoraJoinTokenPatterns on AgoraJoinToken {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgoraJoinToken value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgoraJoinToken() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgoraJoinToken value)  $default,){
final _that = this;
switch (_that) {
case _AgoraJoinToken():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgoraJoinToken value)?  $default,){
final _that = this;
switch (_that) {
case _AgoraJoinToken() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String token,  String channelName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgoraJoinToken() when $default != null:
return $default(_that.token,_that.channelName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String token,  String channelName)  $default,) {final _that = this;
switch (_that) {
case _AgoraJoinToken():
return $default(_that.token,_that.channelName);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String token,  String channelName)?  $default,) {final _that = this;
switch (_that) {
case _AgoraJoinToken() when $default != null:
return $default(_that.token,_that.channelName);case _:
  return null;

}
}

}

/// @nodoc


class _AgoraJoinToken implements AgoraJoinToken {
  const _AgoraJoinToken({required this.token, required this.channelName});
  

@override final  String token;
@override final  String channelName;

/// Create a copy of AgoraJoinToken
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgoraJoinTokenCopyWith<_AgoraJoinToken> get copyWith => __$AgoraJoinTokenCopyWithImpl<_AgoraJoinToken>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgoraJoinToken&&(identical(other.token, token) || other.token == token)&&(identical(other.channelName, channelName) || other.channelName == channelName));
}


@override
int get hashCode => Object.hash(runtimeType,token,channelName);

@override
String toString() {
  return 'AgoraJoinToken(token: $token, channelName: $channelName)';
}


}

/// @nodoc
abstract mixin class _$AgoraJoinTokenCopyWith<$Res> implements $AgoraJoinTokenCopyWith<$Res> {
  factory _$AgoraJoinTokenCopyWith(_AgoraJoinToken value, $Res Function(_AgoraJoinToken) _then) = __$AgoraJoinTokenCopyWithImpl;
@override @useResult
$Res call({
 String token, String channelName
});




}
/// @nodoc
class __$AgoraJoinTokenCopyWithImpl<$Res>
    implements _$AgoraJoinTokenCopyWith<$Res> {
  __$AgoraJoinTokenCopyWithImpl(this._self, this._then);

  final _AgoraJoinToken _self;
  final $Res Function(_AgoraJoinToken) _then;

/// Create a copy of AgoraJoinToken
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? token = null,Object? channelName = null,}) {
  return _then(_AgoraJoinToken(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,channelName: null == channelName ? _self.channelName : channelName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
