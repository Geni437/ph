// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'giving_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GivingFormState {

 String? get fundId; int get amountCents; GivingFrequency get frequency;
/// Create a copy of GivingFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GivingFormStateCopyWith<GivingFormState> get copyWith => _$GivingFormStateCopyWithImpl<GivingFormState>(this as GivingFormState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GivingFormState&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.frequency, frequency) || other.frequency == frequency));
}


@override
int get hashCode => Object.hash(runtimeType,fundId,amountCents,frequency);

@override
String toString() {
  return 'GivingFormState(fundId: $fundId, amountCents: $amountCents, frequency: $frequency)';
}


}

/// @nodoc
abstract mixin class $GivingFormStateCopyWith<$Res>  {
  factory $GivingFormStateCopyWith(GivingFormState value, $Res Function(GivingFormState) _then) = _$GivingFormStateCopyWithImpl;
@useResult
$Res call({
 String? fundId, int amountCents, GivingFrequency frequency
});




}
/// @nodoc
class _$GivingFormStateCopyWithImpl<$Res>
    implements $GivingFormStateCopyWith<$Res> {
  _$GivingFormStateCopyWithImpl(this._self, this._then);

  final GivingFormState _self;
  final $Res Function(GivingFormState) _then;

/// Create a copy of GivingFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fundId = freezed,Object? amountCents = null,Object? frequency = null,}) {
  return _then(_self.copyWith(
fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as GivingFrequency,
  ));
}

}


/// Adds pattern-matching-related methods to [GivingFormState].
extension GivingFormStatePatterns on GivingFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GivingFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GivingFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GivingFormState value)  $default,){
final _that = this;
switch (_that) {
case _GivingFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GivingFormState value)?  $default,){
final _that = this;
switch (_that) {
case _GivingFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fundId,  int amountCents,  GivingFrequency frequency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GivingFormState() when $default != null:
return $default(_that.fundId,_that.amountCents,_that.frequency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fundId,  int amountCents,  GivingFrequency frequency)  $default,) {final _that = this;
switch (_that) {
case _GivingFormState():
return $default(_that.fundId,_that.amountCents,_that.frequency);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fundId,  int amountCents,  GivingFrequency frequency)?  $default,) {final _that = this;
switch (_that) {
case _GivingFormState() when $default != null:
return $default(_that.fundId,_that.amountCents,_that.frequency);case _:
  return null;

}
}

}

/// @nodoc


class _GivingFormState implements GivingFormState {
  const _GivingFormState({this.fundId, this.amountCents = 0, this.frequency = GivingFrequency.oneTime});
  

@override final  String? fundId;
@override@JsonKey() final  int amountCents;
@override@JsonKey() final  GivingFrequency frequency;

/// Create a copy of GivingFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GivingFormStateCopyWith<_GivingFormState> get copyWith => __$GivingFormStateCopyWithImpl<_GivingFormState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GivingFormState&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.frequency, frequency) || other.frequency == frequency));
}


@override
int get hashCode => Object.hash(runtimeType,fundId,amountCents,frequency);

@override
String toString() {
  return 'GivingFormState(fundId: $fundId, amountCents: $amountCents, frequency: $frequency)';
}


}

/// @nodoc
abstract mixin class _$GivingFormStateCopyWith<$Res> implements $GivingFormStateCopyWith<$Res> {
  factory _$GivingFormStateCopyWith(_GivingFormState value, $Res Function(_GivingFormState) _then) = __$GivingFormStateCopyWithImpl;
@override @useResult
$Res call({
 String? fundId, int amountCents, GivingFrequency frequency
});




}
/// @nodoc
class __$GivingFormStateCopyWithImpl<$Res>
    implements _$GivingFormStateCopyWith<$Res> {
  __$GivingFormStateCopyWithImpl(this._self, this._then);

  final _GivingFormState _self;
  final $Res Function(_GivingFormState) _then;

/// Create a copy of GivingFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fundId = freezed,Object? amountCents = null,Object? frequency = null,}) {
  return _then(_GivingFormState(
fundId: freezed == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String?,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as GivingFrequency,
  ));
}


}

// dart format on
