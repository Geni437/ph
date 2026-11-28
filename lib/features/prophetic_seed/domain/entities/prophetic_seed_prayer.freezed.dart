// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prophetic_seed_prayer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PropheticSeedPrayer {

 String get id; String get category; String get prayerText; bool get keepPrivate; DateTime get createdAt;
/// Create a copy of PropheticSeedPrayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PropheticSeedPrayerCopyWith<PropheticSeedPrayer> get copyWith => _$PropheticSeedPrayerCopyWithImpl<PropheticSeedPrayer>(this as PropheticSeedPrayer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PropheticSeedPrayer&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.prayerText, prayerText) || other.prayerText == prayerText)&&(identical(other.keepPrivate, keepPrivate) || other.keepPrivate == keepPrivate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,category,prayerText,keepPrivate,createdAt);

@override
String toString() {
  return 'PropheticSeedPrayer(id: $id, category: $category, prayerText: $prayerText, keepPrivate: $keepPrivate, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $PropheticSeedPrayerCopyWith<$Res>  {
  factory $PropheticSeedPrayerCopyWith(PropheticSeedPrayer value, $Res Function(PropheticSeedPrayer) _then) = _$PropheticSeedPrayerCopyWithImpl;
@useResult
$Res call({
 String id, String category, String prayerText, bool keepPrivate, DateTime createdAt
});




}
/// @nodoc
class _$PropheticSeedPrayerCopyWithImpl<$Res>
    implements $PropheticSeedPrayerCopyWith<$Res> {
  _$PropheticSeedPrayerCopyWithImpl(this._self, this._then);

  final PropheticSeedPrayer _self;
  final $Res Function(PropheticSeedPrayer) _then;

/// Create a copy of PropheticSeedPrayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? prayerText = null,Object? keepPrivate = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,prayerText: null == prayerText ? _self.prayerText : prayerText // ignore: cast_nullable_to_non_nullable
as String,keepPrivate: null == keepPrivate ? _self.keepPrivate : keepPrivate // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PropheticSeedPrayer].
extension PropheticSeedPrayerPatterns on PropheticSeedPrayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PropheticSeedPrayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PropheticSeedPrayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PropheticSeedPrayer value)  $default,){
final _that = this;
switch (_that) {
case _PropheticSeedPrayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PropheticSeedPrayer value)?  $default,){
final _that = this;
switch (_that) {
case _PropheticSeedPrayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String category,  String prayerText,  bool keepPrivate,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PropheticSeedPrayer() when $default != null:
return $default(_that.id,_that.category,_that.prayerText,_that.keepPrivate,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String category,  String prayerText,  bool keepPrivate,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PropheticSeedPrayer():
return $default(_that.id,_that.category,_that.prayerText,_that.keepPrivate,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String category,  String prayerText,  bool keepPrivate,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PropheticSeedPrayer() when $default != null:
return $default(_that.id,_that.category,_that.prayerText,_that.keepPrivate,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _PropheticSeedPrayer implements PropheticSeedPrayer {
  const _PropheticSeedPrayer({required this.id, required this.category, required this.prayerText, required this.keepPrivate, required this.createdAt});
  

@override final  String id;
@override final  String category;
@override final  String prayerText;
@override final  bool keepPrivate;
@override final  DateTime createdAt;

/// Create a copy of PropheticSeedPrayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PropheticSeedPrayerCopyWith<_PropheticSeedPrayer> get copyWith => __$PropheticSeedPrayerCopyWithImpl<_PropheticSeedPrayer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PropheticSeedPrayer&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.prayerText, prayerText) || other.prayerText == prayerText)&&(identical(other.keepPrivate, keepPrivate) || other.keepPrivate == keepPrivate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,category,prayerText,keepPrivate,createdAt);

@override
String toString() {
  return 'PropheticSeedPrayer(id: $id, category: $category, prayerText: $prayerText, keepPrivate: $keepPrivate, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PropheticSeedPrayerCopyWith<$Res> implements $PropheticSeedPrayerCopyWith<$Res> {
  factory _$PropheticSeedPrayerCopyWith(_PropheticSeedPrayer value, $Res Function(_PropheticSeedPrayer) _then) = __$PropheticSeedPrayerCopyWithImpl;
@override @useResult
$Res call({
 String id, String category, String prayerText, bool keepPrivate, DateTime createdAt
});




}
/// @nodoc
class __$PropheticSeedPrayerCopyWithImpl<$Res>
    implements _$PropheticSeedPrayerCopyWith<$Res> {
  __$PropheticSeedPrayerCopyWithImpl(this._self, this._then);

  final _PropheticSeedPrayer _self;
  final $Res Function(_PropheticSeedPrayer) _then;

/// Create a copy of PropheticSeedPrayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? prayerText = null,Object? keepPrivate = null,Object? createdAt = null,}) {
  return _then(_PropheticSeedPrayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,prayerText: null == prayerText ? _self.prayerText : prayerText // ignore: cast_nullable_to_non_nullable
as String,keepPrivate: null == keepPrivate ? _self.keepPrivate : keepPrivate // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
