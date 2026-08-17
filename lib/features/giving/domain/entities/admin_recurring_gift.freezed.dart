// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_recurring_gift.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminRecurringGift {

 String get id; String get memberName; int get amountCents; String get currency; GivingInterval get interval; RecurringGiftStatus get status; String? get fundName;
/// Create a copy of AdminRecurringGift
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminRecurringGiftCopyWith<AdminRecurringGift> get copyWith => _$AdminRecurringGiftCopyWithImpl<AdminRecurringGift>(this as AdminRecurringGift, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminRecurringGift&&(identical(other.id, id) || other.id == id)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.status, status) || other.status == status)&&(identical(other.fundName, fundName) || other.fundName == fundName));
}


@override
int get hashCode => Object.hash(runtimeType,id,memberName,amountCents,currency,interval,status,fundName);

@override
String toString() {
  return 'AdminRecurringGift(id: $id, memberName: $memberName, amountCents: $amountCents, currency: $currency, interval: $interval, status: $status, fundName: $fundName)';
}


}

/// @nodoc
abstract mixin class $AdminRecurringGiftCopyWith<$Res>  {
  factory $AdminRecurringGiftCopyWith(AdminRecurringGift value, $Res Function(AdminRecurringGift) _then) = _$AdminRecurringGiftCopyWithImpl;
@useResult
$Res call({
 String id, String memberName, int amountCents, String currency, GivingInterval interval, RecurringGiftStatus status, String? fundName
});




}
/// @nodoc
class _$AdminRecurringGiftCopyWithImpl<$Res>
    implements $AdminRecurringGiftCopyWith<$Res> {
  _$AdminRecurringGiftCopyWithImpl(this._self, this._then);

  final AdminRecurringGift _self;
  final $Res Function(AdminRecurringGift) _then;

/// Create a copy of AdminRecurringGift
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? memberName = null,Object? amountCents = null,Object? currency = null,Object? interval = null,Object? status = null,Object? fundName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as GivingInterval,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RecurringGiftStatus,fundName: freezed == fundName ? _self.fundName : fundName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminRecurringGift].
extension AdminRecurringGiftPatterns on AdminRecurringGift {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminRecurringGift value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminRecurringGift() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminRecurringGift value)  $default,){
final _that = this;
switch (_that) {
case _AdminRecurringGift():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminRecurringGift value)?  $default,){
final _that = this;
switch (_that) {
case _AdminRecurringGift() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String memberName,  int amountCents,  String currency,  GivingInterval interval,  RecurringGiftStatus status,  String? fundName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminRecurringGift() when $default != null:
return $default(_that.id,_that.memberName,_that.amountCents,_that.currency,_that.interval,_that.status,_that.fundName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String memberName,  int amountCents,  String currency,  GivingInterval interval,  RecurringGiftStatus status,  String? fundName)  $default,) {final _that = this;
switch (_that) {
case _AdminRecurringGift():
return $default(_that.id,_that.memberName,_that.amountCents,_that.currency,_that.interval,_that.status,_that.fundName);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String memberName,  int amountCents,  String currency,  GivingInterval interval,  RecurringGiftStatus status,  String? fundName)?  $default,) {final _that = this;
switch (_that) {
case _AdminRecurringGift() when $default != null:
return $default(_that.id,_that.memberName,_that.amountCents,_that.currency,_that.interval,_that.status,_that.fundName);case _:
  return null;

}
}

}

/// @nodoc


class _AdminRecurringGift implements AdminRecurringGift {
  const _AdminRecurringGift({required this.id, required this.memberName, required this.amountCents, required this.currency, required this.interval, required this.status, this.fundName});
  

@override final  String id;
@override final  String memberName;
@override final  int amountCents;
@override final  String currency;
@override final  GivingInterval interval;
@override final  RecurringGiftStatus status;
@override final  String? fundName;

/// Create a copy of AdminRecurringGift
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminRecurringGiftCopyWith<_AdminRecurringGift> get copyWith => __$AdminRecurringGiftCopyWithImpl<_AdminRecurringGift>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminRecurringGift&&(identical(other.id, id) || other.id == id)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.status, status) || other.status == status)&&(identical(other.fundName, fundName) || other.fundName == fundName));
}


@override
int get hashCode => Object.hash(runtimeType,id,memberName,amountCents,currency,interval,status,fundName);

@override
String toString() {
  return 'AdminRecurringGift(id: $id, memberName: $memberName, amountCents: $amountCents, currency: $currency, interval: $interval, status: $status, fundName: $fundName)';
}


}

/// @nodoc
abstract mixin class _$AdminRecurringGiftCopyWith<$Res> implements $AdminRecurringGiftCopyWith<$Res> {
  factory _$AdminRecurringGiftCopyWith(_AdminRecurringGift value, $Res Function(_AdminRecurringGift) _then) = __$AdminRecurringGiftCopyWithImpl;
@override @useResult
$Res call({
 String id, String memberName, int amountCents, String currency, GivingInterval interval, RecurringGiftStatus status, String? fundName
});




}
/// @nodoc
class __$AdminRecurringGiftCopyWithImpl<$Res>
    implements _$AdminRecurringGiftCopyWith<$Res> {
  __$AdminRecurringGiftCopyWithImpl(this._self, this._then);

  final _AdminRecurringGift _self;
  final $Res Function(_AdminRecurringGift) _then;

/// Create a copy of AdminRecurringGift
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? memberName = null,Object? amountCents = null,Object? currency = null,Object? interval = null,Object? status = null,Object? fundName = freezed,}) {
  return _then(_AdminRecurringGift(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as GivingInterval,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RecurringGiftStatus,fundName: freezed == fundName ? _self.fundName : fundName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
