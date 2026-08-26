// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paypal_checkout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaypalCheckout {

 String get id; String get approveUrl;
/// Create a copy of PaypalCheckout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaypalCheckoutCopyWith<PaypalCheckout> get copyWith => _$PaypalCheckoutCopyWithImpl<PaypalCheckout>(this as PaypalCheckout, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaypalCheckout&&(identical(other.id, id) || other.id == id)&&(identical(other.approveUrl, approveUrl) || other.approveUrl == approveUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,approveUrl);

@override
String toString() {
  return 'PaypalCheckout(id: $id, approveUrl: $approveUrl)';
}


}

/// @nodoc
abstract mixin class $PaypalCheckoutCopyWith<$Res>  {
  factory $PaypalCheckoutCopyWith(PaypalCheckout value, $Res Function(PaypalCheckout) _then) = _$PaypalCheckoutCopyWithImpl;
@useResult
$Res call({
 String id, String approveUrl
});




}
/// @nodoc
class _$PaypalCheckoutCopyWithImpl<$Res>
    implements $PaypalCheckoutCopyWith<$Res> {
  _$PaypalCheckoutCopyWithImpl(this._self, this._then);

  final PaypalCheckout _self;
  final $Res Function(PaypalCheckout) _then;

/// Create a copy of PaypalCheckout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? approveUrl = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,approveUrl: null == approveUrl ? _self.approveUrl : approveUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PaypalCheckout].
extension PaypalCheckoutPatterns on PaypalCheckout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaypalCheckout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaypalCheckout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaypalCheckout value)  $default,){
final _that = this;
switch (_that) {
case _PaypalCheckout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaypalCheckout value)?  $default,){
final _that = this;
switch (_that) {
case _PaypalCheckout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String approveUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaypalCheckout() when $default != null:
return $default(_that.id,_that.approveUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String approveUrl)  $default,) {final _that = this;
switch (_that) {
case _PaypalCheckout():
return $default(_that.id,_that.approveUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String approveUrl)?  $default,) {final _that = this;
switch (_that) {
case _PaypalCheckout() when $default != null:
return $default(_that.id,_that.approveUrl);case _:
  return null;

}
}

}

/// @nodoc


class _PaypalCheckout implements PaypalCheckout {
  const _PaypalCheckout({required this.id, required this.approveUrl});
  

@override final  String id;
@override final  String approveUrl;

/// Create a copy of PaypalCheckout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaypalCheckoutCopyWith<_PaypalCheckout> get copyWith => __$PaypalCheckoutCopyWithImpl<_PaypalCheckout>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaypalCheckout&&(identical(other.id, id) || other.id == id)&&(identical(other.approveUrl, approveUrl) || other.approveUrl == approveUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,approveUrl);

@override
String toString() {
  return 'PaypalCheckout(id: $id, approveUrl: $approveUrl)';
}


}

/// @nodoc
abstract mixin class _$PaypalCheckoutCopyWith<$Res> implements $PaypalCheckoutCopyWith<$Res> {
  factory _$PaypalCheckoutCopyWith(_PaypalCheckout value, $Res Function(_PaypalCheckout) _then) = __$PaypalCheckoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String approveUrl
});




}
/// @nodoc
class __$PaypalCheckoutCopyWithImpl<$Res>
    implements _$PaypalCheckoutCopyWith<$Res> {
  __$PaypalCheckoutCopyWithImpl(this._self, this._then);

  final _PaypalCheckout _self;
  final $Res Function(_PaypalCheckout) _then;

/// Create a copy of PaypalCheckout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? approveUrl = null,}) {
  return _then(_PaypalCheckout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,approveUrl: null == approveUrl ? _self.approveUrl : approveUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
