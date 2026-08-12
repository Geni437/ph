// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitProgress {

 GrowthHabit get habit; bool get isCheckedToday; int get currentStreak;
/// Create a copy of HabitProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitProgressCopyWith<HabitProgress> get copyWith => _$HabitProgressCopyWithImpl<HabitProgress>(this as HabitProgress, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitProgress&&(identical(other.habit, habit) || other.habit == habit)&&(identical(other.isCheckedToday, isCheckedToday) || other.isCheckedToday == isCheckedToday)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak));
}


@override
int get hashCode => Object.hash(runtimeType,habit,isCheckedToday,currentStreak);

@override
String toString() {
  return 'HabitProgress(habit: $habit, isCheckedToday: $isCheckedToday, currentStreak: $currentStreak)';
}


}

/// @nodoc
abstract mixin class $HabitProgressCopyWith<$Res>  {
  factory $HabitProgressCopyWith(HabitProgress value, $Res Function(HabitProgress) _then) = _$HabitProgressCopyWithImpl;
@useResult
$Res call({
 GrowthHabit habit, bool isCheckedToday, int currentStreak
});


$GrowthHabitCopyWith<$Res> get habit;

}
/// @nodoc
class _$HabitProgressCopyWithImpl<$Res>
    implements $HabitProgressCopyWith<$Res> {
  _$HabitProgressCopyWithImpl(this._self, this._then);

  final HabitProgress _self;
  final $Res Function(HabitProgress) _then;

/// Create a copy of HabitProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? habit = null,Object? isCheckedToday = null,Object? currentStreak = null,}) {
  return _then(_self.copyWith(
habit: null == habit ? _self.habit : habit // ignore: cast_nullable_to_non_nullable
as GrowthHabit,isCheckedToday: null == isCheckedToday ? _self.isCheckedToday : isCheckedToday // ignore: cast_nullable_to_non_nullable
as bool,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of HabitProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GrowthHabitCopyWith<$Res> get habit {
  
  return $GrowthHabitCopyWith<$Res>(_self.habit, (value) {
    return _then(_self.copyWith(habit: value));
  });
}
}


/// Adds pattern-matching-related methods to [HabitProgress].
extension HabitProgressPatterns on HabitProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitProgress value)  $default,){
final _that = this;
switch (_that) {
case _HabitProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitProgress value)?  $default,){
final _that = this;
switch (_that) {
case _HabitProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GrowthHabit habit,  bool isCheckedToday,  int currentStreak)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitProgress() when $default != null:
return $default(_that.habit,_that.isCheckedToday,_that.currentStreak);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GrowthHabit habit,  bool isCheckedToday,  int currentStreak)  $default,) {final _that = this;
switch (_that) {
case _HabitProgress():
return $default(_that.habit,_that.isCheckedToday,_that.currentStreak);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GrowthHabit habit,  bool isCheckedToday,  int currentStreak)?  $default,) {final _that = this;
switch (_that) {
case _HabitProgress() when $default != null:
return $default(_that.habit,_that.isCheckedToday,_that.currentStreak);case _:
  return null;

}
}

}

/// @nodoc


class _HabitProgress implements HabitProgress {
  const _HabitProgress({required this.habit, required this.isCheckedToday, required this.currentStreak});
  

@override final  GrowthHabit habit;
@override final  bool isCheckedToday;
@override final  int currentStreak;

/// Create a copy of HabitProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitProgressCopyWith<_HabitProgress> get copyWith => __$HabitProgressCopyWithImpl<_HabitProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitProgress&&(identical(other.habit, habit) || other.habit == habit)&&(identical(other.isCheckedToday, isCheckedToday) || other.isCheckedToday == isCheckedToday)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak));
}


@override
int get hashCode => Object.hash(runtimeType,habit,isCheckedToday,currentStreak);

@override
String toString() {
  return 'HabitProgress(habit: $habit, isCheckedToday: $isCheckedToday, currentStreak: $currentStreak)';
}


}

/// @nodoc
abstract mixin class _$HabitProgressCopyWith<$Res> implements $HabitProgressCopyWith<$Res> {
  factory _$HabitProgressCopyWith(_HabitProgress value, $Res Function(_HabitProgress) _then) = __$HabitProgressCopyWithImpl;
@override @useResult
$Res call({
 GrowthHabit habit, bool isCheckedToday, int currentStreak
});


@override $GrowthHabitCopyWith<$Res> get habit;

}
/// @nodoc
class __$HabitProgressCopyWithImpl<$Res>
    implements _$HabitProgressCopyWith<$Res> {
  __$HabitProgressCopyWithImpl(this._self, this._then);

  final _HabitProgress _self;
  final $Res Function(_HabitProgress) _then;

/// Create a copy of HabitProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? habit = null,Object? isCheckedToday = null,Object? currentStreak = null,}) {
  return _then(_HabitProgress(
habit: null == habit ? _self.habit : habit // ignore: cast_nullable_to_non_nullable
as GrowthHabit,isCheckedToday: null == isCheckedToday ? _self.isCheckedToday : isCheckedToday // ignore: cast_nullable_to_non_nullable
as bool,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of HabitProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GrowthHabitCopyWith<$Res> get habit {
  
  return $GrowthHabitCopyWith<$Res>(_self.habit, (value) {
    return _then(_self.copyWith(habit: value));
  });
}
}

// dart format on
