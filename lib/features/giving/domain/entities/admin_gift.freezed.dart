// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_gift.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminGift {

 String get id; String get memberName; int get amountCents; String get currency; GiftStatus get status; DateTime get createdAt; String? get fundName;
/// Create a copy of AdminGift
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminGiftCopyWith<AdminGift> get copyWith => _$AdminGiftCopyWithImpl<AdminGift>(this as AdminGift, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminGift&&(identical(other.id, id) || other.id == id)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fundName, fundName) || other.fundName == fundName));
}


@override
int get hashCode => Object.hash(runtimeType,id,memberName,amountCents,currency,status,createdAt,fundName);

@override
String toString() {
  return 'AdminGift(id: $id, memberName: $memberName, amountCents: $amountCents, currency: $currency, status: $status, createdAt: $createdAt, fundName: $fundName)';
}


}

/// @nodoc
abstract mixin class $AdminGiftCopyWith<$Res>  {
  factory $AdminGiftCopyWith(AdminGift value, $Res Function(AdminGift) _then) = _$AdminGiftCopyWithImpl;
@useResult
$Res call({
 String id, String memberName, int amountCents, String currency, GiftStatus status, DateTime createdAt, String? fundName
});




}
/// @nodoc
class _$AdminGiftCopyWithImpl<$Res>
    implements $AdminGiftCopyWith<$Res> {
  _$AdminGiftCopyWithImpl(this._self, this._then);

  final AdminGift _self;
  final $Res Function(AdminGift) _then;

/// Create a copy of AdminGift
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? memberName = null,Object? amountCents = null,Object? currency = null,Object? status = null,Object? createdAt = null,Object? fundName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GiftStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fundName: freezed == fundName ? _self.fundName : fundName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminGift].
extension AdminGiftPatterns on AdminGift {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminGift value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminGift() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminGift value)  $default,){
final _that = this;
switch (_that) {
case _AdminGift():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminGift value)?  $default,){
final _that = this;
switch (_that) {
case _AdminGift() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String memberName,  int amountCents,  String currency,  GiftStatus status,  DateTime createdAt,  String? fundName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminGift() when $default != null:
return $default(_that.id,_that.memberName,_that.amountCents,_that.currency,_that.status,_that.createdAt,_that.fundName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String memberName,  int amountCents,  String currency,  GiftStatus status,  DateTime createdAt,  String? fundName)  $default,) {final _that = this;
switch (_that) {
case _AdminGift():
return $default(_that.id,_that.memberName,_that.amountCents,_that.currency,_that.status,_that.createdAt,_that.fundName);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String memberName,  int amountCents,  String currency,  GiftStatus status,  DateTime createdAt,  String? fundName)?  $default,) {final _that = this;
switch (_that) {
case _AdminGift() when $default != null:
return $default(_that.id,_that.memberName,_that.amountCents,_that.currency,_that.status,_that.createdAt,_that.fundName);case _:
  return null;

}
}

}

/// @nodoc


class _AdminGift implements AdminGift {
  const _AdminGift({required this.id, required this.memberName, required this.amountCents, required this.currency, required this.status, required this.createdAt, this.fundName});
  

@override final  String id;
@override final  String memberName;
@override final  int amountCents;
@override final  String currency;
@override final  GiftStatus status;
@override final  DateTime createdAt;
@override final  String? fundName;

/// Create a copy of AdminGift
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminGiftCopyWith<_AdminGift> get copyWith => __$AdminGiftCopyWithImpl<_AdminGift>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminGift&&(identical(other.id, id) || other.id == id)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fundName, fundName) || other.fundName == fundName));
}


@override
int get hashCode => Object.hash(runtimeType,id,memberName,amountCents,currency,status,createdAt,fundName);

@override
String toString() {
  return 'AdminGift(id: $id, memberName: $memberName, amountCents: $amountCents, currency: $currency, status: $status, createdAt: $createdAt, fundName: $fundName)';
}


}

/// @nodoc
abstract mixin class _$AdminGiftCopyWith<$Res> implements $AdminGiftCopyWith<$Res> {
  factory _$AdminGiftCopyWith(_AdminGift value, $Res Function(_AdminGift) _then) = __$AdminGiftCopyWithImpl;
@override @useResult
$Res call({
 String id, String memberName, int amountCents, String currency, GiftStatus status, DateTime createdAt, String? fundName
});




}
/// @nodoc
class __$AdminGiftCopyWithImpl<$Res>
    implements _$AdminGiftCopyWith<$Res> {
  __$AdminGiftCopyWithImpl(this._self, this._then);

  final _AdminGift _self;
  final $Res Function(_AdminGift) _then;

/// Create a copy of AdminGift
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? memberName = null,Object? amountCents = null,Object? currency = null,Object? status = null,Object? createdAt = null,Object? fundName = freezed,}) {
  return _then(_AdminGift(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GiftStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fundName: freezed == fundName ? _self.fundName : fundName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
