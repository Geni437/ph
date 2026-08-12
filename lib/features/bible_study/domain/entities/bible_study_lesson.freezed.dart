// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_study_lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BibleStudyLesson {

 String get id; String get courseId; String get title; String get body; int get sortOrder; String? get scriptureReference;
/// Create a copy of BibleStudyLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleStudyLessonCopyWith<BibleStudyLesson> get copyWith => _$BibleStudyLessonCopyWithImpl<BibleStudyLesson>(this as BibleStudyLesson, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleStudyLesson&&(identical(other.id, id) || other.id == id)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.scriptureReference, scriptureReference) || other.scriptureReference == scriptureReference));
}


@override
int get hashCode => Object.hash(runtimeType,id,courseId,title,body,sortOrder,scriptureReference);

@override
String toString() {
  return 'BibleStudyLesson(id: $id, courseId: $courseId, title: $title, body: $body, sortOrder: $sortOrder, scriptureReference: $scriptureReference)';
}


}

/// @nodoc
abstract mixin class $BibleStudyLessonCopyWith<$Res>  {
  factory $BibleStudyLessonCopyWith(BibleStudyLesson value, $Res Function(BibleStudyLesson) _then) = _$BibleStudyLessonCopyWithImpl;
@useResult
$Res call({
 String id, String courseId, String title, String body, int sortOrder, String? scriptureReference
});




}
/// @nodoc
class _$BibleStudyLessonCopyWithImpl<$Res>
    implements $BibleStudyLessonCopyWith<$Res> {
  _$BibleStudyLessonCopyWithImpl(this._self, this._then);

  final BibleStudyLesson _self;
  final $Res Function(BibleStudyLesson) _then;

/// Create a copy of BibleStudyLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? courseId = null,Object? title = null,Object? body = null,Object? sortOrder = null,Object? scriptureReference = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,scriptureReference: freezed == scriptureReference ? _self.scriptureReference : scriptureReference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BibleStudyLesson].
extension BibleStudyLessonPatterns on BibleStudyLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleStudyLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleStudyLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleStudyLesson value)  $default,){
final _that = this;
switch (_that) {
case _BibleStudyLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleStudyLesson value)?  $default,){
final _that = this;
switch (_that) {
case _BibleStudyLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String courseId,  String title,  String body,  int sortOrder,  String? scriptureReference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleStudyLesson() when $default != null:
return $default(_that.id,_that.courseId,_that.title,_that.body,_that.sortOrder,_that.scriptureReference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String courseId,  String title,  String body,  int sortOrder,  String? scriptureReference)  $default,) {final _that = this;
switch (_that) {
case _BibleStudyLesson():
return $default(_that.id,_that.courseId,_that.title,_that.body,_that.sortOrder,_that.scriptureReference);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String courseId,  String title,  String body,  int sortOrder,  String? scriptureReference)?  $default,) {final _that = this;
switch (_that) {
case _BibleStudyLesson() when $default != null:
return $default(_that.id,_that.courseId,_that.title,_that.body,_that.sortOrder,_that.scriptureReference);case _:
  return null;

}
}

}

/// @nodoc


class _BibleStudyLesson implements BibleStudyLesson {
  const _BibleStudyLesson({required this.id, required this.courseId, required this.title, required this.body, required this.sortOrder, this.scriptureReference});
  

@override final  String id;
@override final  String courseId;
@override final  String title;
@override final  String body;
@override final  int sortOrder;
@override final  String? scriptureReference;

/// Create a copy of BibleStudyLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleStudyLessonCopyWith<_BibleStudyLesson> get copyWith => __$BibleStudyLessonCopyWithImpl<_BibleStudyLesson>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleStudyLesson&&(identical(other.id, id) || other.id == id)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.scriptureReference, scriptureReference) || other.scriptureReference == scriptureReference));
}


@override
int get hashCode => Object.hash(runtimeType,id,courseId,title,body,sortOrder,scriptureReference);

@override
String toString() {
  return 'BibleStudyLesson(id: $id, courseId: $courseId, title: $title, body: $body, sortOrder: $sortOrder, scriptureReference: $scriptureReference)';
}


}

/// @nodoc
abstract mixin class _$BibleStudyLessonCopyWith<$Res> implements $BibleStudyLessonCopyWith<$Res> {
  factory _$BibleStudyLessonCopyWith(_BibleStudyLesson value, $Res Function(_BibleStudyLesson) _then) = __$BibleStudyLessonCopyWithImpl;
@override @useResult
$Res call({
 String id, String courseId, String title, String body, int sortOrder, String? scriptureReference
});




}
/// @nodoc
class __$BibleStudyLessonCopyWithImpl<$Res>
    implements _$BibleStudyLessonCopyWith<$Res> {
  __$BibleStudyLessonCopyWithImpl(this._self, this._then);

  final _BibleStudyLesson _self;
  final $Res Function(_BibleStudyLesson) _then;

/// Create a copy of BibleStudyLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? courseId = null,Object? title = null,Object? body = null,Object? sortOrder = null,Object? scriptureReference = freezed,}) {
  return _then(_BibleStudyLesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,scriptureReference: freezed == scriptureReference ? _self.scriptureReference : scriptureReference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
