// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_gift.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecurringGift {

 String get id; int get amountCents; String get currency; GivingInterval get interval; RecurringGiftStatus get status; String get fundId; String? get fundName;
/// Create a copy of RecurringGift
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringGiftCopyWith<RecurringGift> get copyWith => _$RecurringGiftCopyWithImpl<RecurringGift>(this as RecurringGift, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringGift&&(identical(other.id, id) || other.id == id)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.status, status) || other.status == status)&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.fundName, fundName) || other.fundName == fundName));
}


@override
int get hashCode => Object.hash(runtimeType,id,amountCents,currency,interval,status,fundId,fundName);

@override
String toString() {
  return 'RecurringGift(id: $id, amountCents: $amountCents, currency: $currency, interval: $interval, status: $status, fundId: $fundId, fundName: $fundName)';
}


}

/// @nodoc
abstract mixin class $RecurringGiftCopyWith<$Res>  {
  factory $RecurringGiftCopyWith(RecurringGift value, $Res Function(RecurringGift) _then) = _$RecurringGiftCopyWithImpl;
@useResult
$Res call({
 String id, int amountCents, String currency, GivingInterval interval, RecurringGiftStatus status, String fundId, String? fundName
});




}
/// @nodoc
class _$RecurringGiftCopyWithImpl<$Res>
    implements $RecurringGiftCopyWith<$Res> {
  _$RecurringGiftCopyWithImpl(this._self, this._then);

  final RecurringGift _self;
  final $Res Function(RecurringGift) _then;

/// Create a copy of RecurringGift
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amountCents = null,Object? currency = null,Object? interval = null,Object? status = null,Object? fundId = null,Object? fundName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as GivingInterval,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RecurringGiftStatus,fundId: null == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String,fundName: freezed == fundName ? _self.fundName : fundName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurringGift].
extension RecurringGiftPatterns on RecurringGift {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringGift value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringGift() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringGift value)  $default,){
final _that = this;
switch (_that) {
case _RecurringGift():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringGift value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringGift() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int amountCents,  String currency,  GivingInterval interval,  RecurringGiftStatus status,  String fundId,  String? fundName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringGift() when $default != null:
return $default(_that.id,_that.amountCents,_that.currency,_that.interval,_that.status,_that.fundId,_that.fundName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int amountCents,  String currency,  GivingInterval interval,  RecurringGiftStatus status,  String fundId,  String? fundName)  $default,) {final _that = this;
switch (_that) {
case _RecurringGift():
return $default(_that.id,_that.amountCents,_that.currency,_that.interval,_that.status,_that.fundId,_that.fundName);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int amountCents,  String currency,  GivingInterval interval,  RecurringGiftStatus status,  String fundId,  String? fundName)?  $default,) {final _that = this;
switch (_that) {
case _RecurringGift() when $default != null:
return $default(_that.id,_that.amountCents,_that.currency,_that.interval,_that.status,_that.fundId,_that.fundName);case _:
  return null;

}
}

}

/// @nodoc


class _RecurringGift implements RecurringGift {
  const _RecurringGift({required this.id, required this.amountCents, required this.currency, required this.interval, required this.status, required this.fundId, this.fundName});
  

@override final  String id;
@override final  int amountCents;
@override final  String currency;
@override final  GivingInterval interval;
@override final  RecurringGiftStatus status;
@override final  String fundId;
@override final  String? fundName;

/// Create a copy of RecurringGift
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringGiftCopyWith<_RecurringGift> get copyWith => __$RecurringGiftCopyWithImpl<_RecurringGift>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringGift&&(identical(other.id, id) || other.id == id)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.status, status) || other.status == status)&&(identical(other.fundId, fundId) || other.fundId == fundId)&&(identical(other.fundName, fundName) || other.fundName == fundName));
}


@override
int get hashCode => Object.hash(runtimeType,id,amountCents,currency,interval,status,fundId,fundName);

@override
String toString() {
  return 'RecurringGift(id: $id, amountCents: $amountCents, currency: $currency, interval: $interval, status: $status, fundId: $fundId, fundName: $fundName)';
}


}

/// @nodoc
abstract mixin class _$RecurringGiftCopyWith<$Res> implements $RecurringGiftCopyWith<$Res> {
  factory _$RecurringGiftCopyWith(_RecurringGift value, $Res Function(_RecurringGift) _then) = __$RecurringGiftCopyWithImpl;
@override @useResult
$Res call({
 String id, int amountCents, String currency, GivingInterval interval, RecurringGiftStatus status, String fundId, String? fundName
});




}
/// @nodoc
class __$RecurringGiftCopyWithImpl<$Res>
    implements _$RecurringGiftCopyWith<$Res> {
  __$RecurringGiftCopyWithImpl(this._self, this._then);

  final _RecurringGift _self;
  final $Res Function(_RecurringGift) _then;

/// Create a copy of RecurringGift
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amountCents = null,Object? currency = null,Object? interval = null,Object? status = null,Object? fundId = null,Object? fundName = freezed,}) {
  return _then(_RecurringGift(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as GivingInterval,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RecurringGiftStatus,fundId: null == fundId ? _self.fundId : fundId // ignore: cast_nullable_to_non_nullable
as String,fundName: freezed == fundName ? _self.fundName : fundName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
