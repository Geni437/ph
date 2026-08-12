// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_log_date.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitLogDate {

 String get habitId; DateTime get date;
/// Create a copy of HabitLogDate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitLogDateCopyWith<HabitLogDate> get copyWith => _$HabitLogDateCopyWithImpl<HabitLogDate>(this as HabitLogDate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitLogDate&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode => Object.hash(runtimeType,habitId,date);

@override
String toString() {
  return 'HabitLogDate(habitId: $habitId, date: $date)';
}


}

/// @nodoc
abstract mixin class $HabitLogDateCopyWith<$Res>  {
  factory $HabitLogDateCopyWith(HabitLogDate value, $Res Function(HabitLogDate) _then) = _$HabitLogDateCopyWithImpl;
@useResult
$Res call({
 String habitId, DateTime date
});




}
/// @nodoc
class _$HabitLogDateCopyWithImpl<$Res>
    implements $HabitLogDateCopyWith<$Res> {
  _$HabitLogDateCopyWithImpl(this._self, this._then);

  final HabitLogDate _self;
  final $Res Function(HabitLogDate) _then;

/// Create a copy of HabitLogDate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? habitId = null,Object? date = null,}) {
  return _then(_self.copyWith(
habitId: null == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitLogDate].
extension HabitLogDatePatterns on HabitLogDate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitLogDate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitLogDate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitLogDate value)  $default,){
final _that = this;
switch (_that) {
case _HabitLogDate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitLogDate value)?  $default,){
final _that = this;
switch (_that) {
case _HabitLogDate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String habitId,  DateTime date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitLogDate() when $default != null:
return $default(_that.habitId,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String habitId,  DateTime date)  $default,) {final _that = this;
switch (_that) {
case _HabitLogDate():
return $default(_that.habitId,_that.date);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String habitId,  DateTime date)?  $default,) {final _that = this;
switch (_that) {
case _HabitLogDate() when $default != null:
return $default(_that.habitId,_that.date);case _:
  return null;

}
}

}

/// @nodoc


class _HabitLogDate implements HabitLogDate {
  const _HabitLogDate({required this.habitId, required this.date});
  

@override final  String habitId;
@override final  DateTime date;

/// Create a copy of HabitLogDate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitLogDateCopyWith<_HabitLogDate> get copyWith => __$HabitLogDateCopyWithImpl<_HabitLogDate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitLogDate&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode => Object.hash(runtimeType,habitId,date);

@override
String toString() {
  return 'HabitLogDate(habitId: $habitId, date: $date)';
}


}

/// @nodoc
abstract mixin class _$HabitLogDateCopyWith<$Res> implements $HabitLogDateCopyWith<$Res> {
  factory _$HabitLogDateCopyWith(_HabitLogDate value, $Res Function(_HabitLogDate) _then) = __$HabitLogDateCopyWithImpl;
@override @useResult
$Res call({
 String habitId, DateTime date
});




}
/// @nodoc
class __$HabitLogDateCopyWithImpl<$Res>
    implements _$HabitLogDateCopyWith<$Res> {
  __$HabitLogDateCopyWithImpl(this._self, this._then);

  final _HabitLogDate _self;
  final $Res Function(_HabitLogDate) _then;

/// Create a copy of HabitLogDate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? habitId = null,Object? date = null,}) {
  return _then(_HabitLogDate(
habitId: null == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
