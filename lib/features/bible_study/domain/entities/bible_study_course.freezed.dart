// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_study_course.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BibleStudyCourse {

 String get id; String get title; String? get description; String? get imageUrl; int get sortOrder; bool get isPublished;
/// Create a copy of BibleStudyCourse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleStudyCourseCopyWith<BibleStudyCourse> get copyWith => _$BibleStudyCourseCopyWithImpl<BibleStudyCourse>(this as BibleStudyCourse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleStudyCourse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,imageUrl,sortOrder,isPublished);

@override
String toString() {
  return 'BibleStudyCourse(id: $id, title: $title, description: $description, imageUrl: $imageUrl, sortOrder: $sortOrder, isPublished: $isPublished)';
}


}

/// @nodoc
abstract mixin class $BibleStudyCourseCopyWith<$Res>  {
  factory $BibleStudyCourseCopyWith(BibleStudyCourse value, $Res Function(BibleStudyCourse) _then) = _$BibleStudyCourseCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? description, String? imageUrl, int sortOrder, bool isPublished
});




}
/// @nodoc
class _$BibleStudyCourseCopyWithImpl<$Res>
    implements $BibleStudyCourseCopyWith<$Res> {
  _$BibleStudyCourseCopyWithImpl(this._self, this._then);

  final BibleStudyCourse _self;
  final $Res Function(BibleStudyCourse) _then;

/// Create a copy of BibleStudyCourse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? imageUrl = freezed,Object? sortOrder = null,Object? isPublished = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BibleStudyCourse].
extension BibleStudyCoursePatterns on BibleStudyCourse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleStudyCourse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleStudyCourse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleStudyCourse value)  $default,){
final _that = this;
switch (_that) {
case _BibleStudyCourse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleStudyCourse value)?  $default,){
final _that = this;
switch (_that) {
case _BibleStudyCourse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  String? imageUrl,  int sortOrder,  bool isPublished)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleStudyCourse() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.imageUrl,_that.sortOrder,_that.isPublished);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  String? imageUrl,  int sortOrder,  bool isPublished)  $default,) {final _that = this;
switch (_that) {
case _BibleStudyCourse():
return $default(_that.id,_that.title,_that.description,_that.imageUrl,_that.sortOrder,_that.isPublished);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? description,  String? imageUrl,  int sortOrder,  bool isPublished)?  $default,) {final _that = this;
switch (_that) {
case _BibleStudyCourse() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.imageUrl,_that.sortOrder,_that.isPublished);case _:
  return null;

}
}

}

/// @nodoc


class _BibleStudyCourse implements BibleStudyCourse {
  const _BibleStudyCourse({required this.id, required this.title, this.description, this.imageUrl, this.sortOrder = 0, this.isPublished = false});
  

@override final  String id;
@override final  String title;
@override final  String? description;
@override final  String? imageUrl;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isPublished;

/// Create a copy of BibleStudyCourse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleStudyCourseCopyWith<_BibleStudyCourse> get copyWith => __$BibleStudyCourseCopyWithImpl<_BibleStudyCourse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleStudyCourse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,description,imageUrl,sortOrder,isPublished);

@override
String toString() {
  return 'BibleStudyCourse(id: $id, title: $title, description: $description, imageUrl: $imageUrl, sortOrder: $sortOrder, isPublished: $isPublished)';
}


}

/// @nodoc
abstract mixin class _$BibleStudyCourseCopyWith<$Res> implements $BibleStudyCourseCopyWith<$Res> {
  factory _$BibleStudyCourseCopyWith(_BibleStudyCourse value, $Res Function(_BibleStudyCourse) _then) = __$BibleStudyCourseCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? description, String? imageUrl, int sortOrder, bool isPublished
});




}
/// @nodoc
class __$BibleStudyCourseCopyWithImpl<$Res>
    implements _$BibleStudyCourseCopyWith<$Res> {
  __$BibleStudyCourseCopyWithImpl(this._self, this._then);

  final _BibleStudyCourse _self;
  final $Res Function(_BibleStudyCourse) _then;

/// Create a copy of BibleStudyCourse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? imageUrl = freezed,Object? sortOrder = null,Object? isPublished = null,}) {
  return _then(_BibleStudyCourse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
