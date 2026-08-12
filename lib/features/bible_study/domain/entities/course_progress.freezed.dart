// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'course_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CourseProgress {

 BibleStudyCourse get course; int get totalLessons; int get completedLessons;
/// Create a copy of CourseProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseProgressCopyWith<CourseProgress> get copyWith => _$CourseProgressCopyWithImpl<CourseProgress>(this as CourseProgress, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseProgress&&(identical(other.course, course) || other.course == course)&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.completedLessons, completedLessons) || other.completedLessons == completedLessons));
}


@override
int get hashCode => Object.hash(runtimeType,course,totalLessons,completedLessons);

@override
String toString() {
  return 'CourseProgress(course: $course, totalLessons: $totalLessons, completedLessons: $completedLessons)';
}


}

/// @nodoc
abstract mixin class $CourseProgressCopyWith<$Res>  {
  factory $CourseProgressCopyWith(CourseProgress value, $Res Function(CourseProgress) _then) = _$CourseProgressCopyWithImpl;
@useResult
$Res call({
 BibleStudyCourse course, int totalLessons, int completedLessons
});


$BibleStudyCourseCopyWith<$Res> get course;

}
/// @nodoc
class _$CourseProgressCopyWithImpl<$Res>
    implements $CourseProgressCopyWith<$Res> {
  _$CourseProgressCopyWithImpl(this._self, this._then);

  final CourseProgress _self;
  final $Res Function(CourseProgress) _then;

/// Create a copy of CourseProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? course = null,Object? totalLessons = null,Object? completedLessons = null,}) {
  return _then(_self.copyWith(
course: null == course ? _self.course : course // ignore: cast_nullable_to_non_nullable
as BibleStudyCourse,totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,completedLessons: null == completedLessons ? _self.completedLessons : completedLessons // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of CourseProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleStudyCourseCopyWith<$Res> get course {
  
  return $BibleStudyCourseCopyWith<$Res>(_self.course, (value) {
    return _then(_self.copyWith(course: value));
  });
}
}


/// Adds pattern-matching-related methods to [CourseProgress].
extension CourseProgressPatterns on CourseProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CourseProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CourseProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CourseProgress value)  $default,){
final _that = this;
switch (_that) {
case _CourseProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CourseProgress value)?  $default,){
final _that = this;
switch (_that) {
case _CourseProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BibleStudyCourse course,  int totalLessons,  int completedLessons)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CourseProgress() when $default != null:
return $default(_that.course,_that.totalLessons,_that.completedLessons);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BibleStudyCourse course,  int totalLessons,  int completedLessons)  $default,) {final _that = this;
switch (_that) {
case _CourseProgress():
return $default(_that.course,_that.totalLessons,_that.completedLessons);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BibleStudyCourse course,  int totalLessons,  int completedLessons)?  $default,) {final _that = this;
switch (_that) {
case _CourseProgress() when $default != null:
return $default(_that.course,_that.totalLessons,_that.completedLessons);case _:
  return null;

}
}

}

/// @nodoc


class _CourseProgress implements CourseProgress {
  const _CourseProgress({required this.course, required this.totalLessons, required this.completedLessons});
  

@override final  BibleStudyCourse course;
@override final  int totalLessons;
@override final  int completedLessons;

/// Create a copy of CourseProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CourseProgressCopyWith<_CourseProgress> get copyWith => __$CourseProgressCopyWithImpl<_CourseProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CourseProgress&&(identical(other.course, course) || other.course == course)&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.completedLessons, completedLessons) || other.completedLessons == completedLessons));
}


@override
int get hashCode => Object.hash(runtimeType,course,totalLessons,completedLessons);

@override
String toString() {
  return 'CourseProgress(course: $course, totalLessons: $totalLessons, completedLessons: $completedLessons)';
}


}

/// @nodoc
abstract mixin class _$CourseProgressCopyWith<$Res> implements $CourseProgressCopyWith<$Res> {
  factory _$CourseProgressCopyWith(_CourseProgress value, $Res Function(_CourseProgress) _then) = __$CourseProgressCopyWithImpl;
@override @useResult
$Res call({
 BibleStudyCourse course, int totalLessons, int completedLessons
});


@override $BibleStudyCourseCopyWith<$Res> get course;

}
/// @nodoc
class __$CourseProgressCopyWithImpl<$Res>
    implements _$CourseProgressCopyWith<$Res> {
  __$CourseProgressCopyWithImpl(this._self, this._then);

  final _CourseProgress _self;
  final $Res Function(_CourseProgress) _then;

/// Create a copy of CourseProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? course = null,Object? totalLessons = null,Object? completedLessons = null,}) {
  return _then(_CourseProgress(
course: null == course ? _self.course : course // ignore: cast_nullable_to_non_nullable
as BibleStudyCourse,totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,completedLessons: null == completedLessons ? _self.completedLessons : completedLessons // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of CourseProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BibleStudyCourseCopyWith<$Res> get course {
  
  return $BibleStudyCourseCopyWith<$Res>(_self.course, (value) {
    return _then(_self.copyWith(course: value));
  });
}
}

// dart format on
