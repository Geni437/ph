// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'testimony.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Testimony {

 String get id; String get title; String get story; DateTime get createdAt; String? get imageUrl; bool get isPublished; int get hearts; int get thumbs; ReactionKind? get myReaction;
/// Create a copy of Testimony
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TestimonyCopyWith<Testimony> get copyWith => _$TestimonyCopyWithImpl<Testimony>(this as Testimony, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Testimony&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.story, story) || other.story == story)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.hearts, hearts) || other.hearts == hearts)&&(identical(other.thumbs, thumbs) || other.thumbs == thumbs)&&(identical(other.myReaction, myReaction) || other.myReaction == myReaction));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,story,createdAt,imageUrl,isPublished,hearts,thumbs,myReaction);

@override
String toString() {
  return 'Testimony(id: $id, title: $title, story: $story, createdAt: $createdAt, imageUrl: $imageUrl, isPublished: $isPublished, hearts: $hearts, thumbs: $thumbs, myReaction: $myReaction)';
}


}

/// @nodoc
abstract mixin class $TestimonyCopyWith<$Res>  {
  factory $TestimonyCopyWith(Testimony value, $Res Function(Testimony) _then) = _$TestimonyCopyWithImpl;
@useResult
$Res call({
 String id, String title, String story, DateTime createdAt, String? imageUrl, bool isPublished, int hearts, int thumbs, ReactionKind? myReaction
});




}
/// @nodoc
class _$TestimonyCopyWithImpl<$Res>
    implements $TestimonyCopyWith<$Res> {
  _$TestimonyCopyWithImpl(this._self, this._then);

  final Testimony _self;
  final $Res Function(Testimony) _then;

/// Create a copy of Testimony
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? story = null,Object? createdAt = null,Object? imageUrl = freezed,Object? isPublished = null,Object? hearts = null,Object? thumbs = null,Object? myReaction = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,story: null == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,hearts: null == hearts ? _self.hearts : hearts // ignore: cast_nullable_to_non_nullable
as int,thumbs: null == thumbs ? _self.thumbs : thumbs // ignore: cast_nullable_to_non_nullable
as int,myReaction: freezed == myReaction ? _self.myReaction : myReaction // ignore: cast_nullable_to_non_nullable
as ReactionKind?,
  ));
}

}


/// Adds pattern-matching-related methods to [Testimony].
extension TestimonyPatterns on Testimony {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Testimony value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Testimony() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Testimony value)  $default,){
final _that = this;
switch (_that) {
case _Testimony():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Testimony value)?  $default,){
final _that = this;
switch (_that) {
case _Testimony() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String story,  DateTime createdAt,  String? imageUrl,  bool isPublished,  int hearts,  int thumbs,  ReactionKind? myReaction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Testimony() when $default != null:
return $default(_that.id,_that.title,_that.story,_that.createdAt,_that.imageUrl,_that.isPublished,_that.hearts,_that.thumbs,_that.myReaction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String story,  DateTime createdAt,  String? imageUrl,  bool isPublished,  int hearts,  int thumbs,  ReactionKind? myReaction)  $default,) {final _that = this;
switch (_that) {
case _Testimony():
return $default(_that.id,_that.title,_that.story,_that.createdAt,_that.imageUrl,_that.isPublished,_that.hearts,_that.thumbs,_that.myReaction);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String story,  DateTime createdAt,  String? imageUrl,  bool isPublished,  int hearts,  int thumbs,  ReactionKind? myReaction)?  $default,) {final _that = this;
switch (_that) {
case _Testimony() when $default != null:
return $default(_that.id,_that.title,_that.story,_that.createdAt,_that.imageUrl,_that.isPublished,_that.hearts,_that.thumbs,_that.myReaction);case _:
  return null;

}
}

}

/// @nodoc


class _Testimony extends Testimony {
  const _Testimony({required this.id, required this.title, required this.story, required this.createdAt, this.imageUrl, this.isPublished = true, this.hearts = 0, this.thumbs = 0, this.myReaction}): super._();
  

@override final  String id;
@override final  String title;
@override final  String story;
@override final  DateTime createdAt;
@override final  String? imageUrl;
@override@JsonKey() final  bool isPublished;
@override@JsonKey() final  int hearts;
@override@JsonKey() final  int thumbs;
@override final  ReactionKind? myReaction;

/// Create a copy of Testimony
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TestimonyCopyWith<_Testimony> get copyWith => __$TestimonyCopyWithImpl<_Testimony>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Testimony&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.story, story) || other.story == story)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.hearts, hearts) || other.hearts == hearts)&&(identical(other.thumbs, thumbs) || other.thumbs == thumbs)&&(identical(other.myReaction, myReaction) || other.myReaction == myReaction));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,story,createdAt,imageUrl,isPublished,hearts,thumbs,myReaction);

@override
String toString() {
  return 'Testimony(id: $id, title: $title, story: $story, createdAt: $createdAt, imageUrl: $imageUrl, isPublished: $isPublished, hearts: $hearts, thumbs: $thumbs, myReaction: $myReaction)';
}


}

/// @nodoc
abstract mixin class _$TestimonyCopyWith<$Res> implements $TestimonyCopyWith<$Res> {
  factory _$TestimonyCopyWith(_Testimony value, $Res Function(_Testimony) _then) = __$TestimonyCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String story, DateTime createdAt, String? imageUrl, bool isPublished, int hearts, int thumbs, ReactionKind? myReaction
});




}
/// @nodoc
class __$TestimonyCopyWithImpl<$Res>
    implements _$TestimonyCopyWith<$Res> {
  __$TestimonyCopyWithImpl(this._self, this._then);

  final _Testimony _self;
  final $Res Function(_Testimony) _then;

/// Create a copy of Testimony
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? story = null,Object? createdAt = null,Object? imageUrl = freezed,Object? isPublished = null,Object? hearts = null,Object? thumbs = null,Object? myReaction = freezed,}) {
  return _then(_Testimony(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,story: null == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,hearts: null == hearts ? _self.hearts : hearts // ignore: cast_nullable_to_non_nullable
as int,thumbs: null == thumbs ? _self.thumbs : thumbs // ignore: cast_nullable_to_non_nullable
as int,myReaction: freezed == myReaction ? _self.myReaction : myReaction // ignore: cast_nullable_to_non_nullable
as ReactionKind?,
  ));
}


}

// dart format on
