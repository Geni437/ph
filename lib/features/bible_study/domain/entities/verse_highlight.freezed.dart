// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'verse_highlight.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VerseHighlight {

 String get id; String get book; int get chapter; int get verse; HighlightColor get color;
/// Create a copy of VerseHighlight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerseHighlightCopyWith<VerseHighlight> get copyWith => _$VerseHighlightCopyWithImpl<VerseHighlight>(this as VerseHighlight, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerseHighlight&&(identical(other.id, id) || other.id == id)&&(identical(other.book, book) || other.book == book)&&(identical(other.chapter, chapter) || other.chapter == chapter)&&(identical(other.verse, verse) || other.verse == verse)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode => Object.hash(runtimeType,id,book,chapter,verse,color);

@override
String toString() {
  return 'VerseHighlight(id: $id, book: $book, chapter: $chapter, verse: $verse, color: $color)';
}


}

/// @nodoc
abstract mixin class $VerseHighlightCopyWith<$Res>  {
  factory $VerseHighlightCopyWith(VerseHighlight value, $Res Function(VerseHighlight) _then) = _$VerseHighlightCopyWithImpl;
@useResult
$Res call({
 String id, String book, int chapter, int verse, HighlightColor color
});




}
/// @nodoc
class _$VerseHighlightCopyWithImpl<$Res>
    implements $VerseHighlightCopyWith<$Res> {
  _$VerseHighlightCopyWithImpl(this._self, this._then);

  final VerseHighlight _self;
  final $Res Function(VerseHighlight) _then;

/// Create a copy of VerseHighlight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? book = null,Object? chapter = null,Object? verse = null,Object? color = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as String,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as HighlightColor,
  ));
}

}


/// Adds pattern-matching-related methods to [VerseHighlight].
extension VerseHighlightPatterns on VerseHighlight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerseHighlight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerseHighlight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerseHighlight value)  $default,){
final _that = this;
switch (_that) {
case _VerseHighlight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerseHighlight value)?  $default,){
final _that = this;
switch (_that) {
case _VerseHighlight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String book,  int chapter,  int verse,  HighlightColor color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerseHighlight() when $default != null:
return $default(_that.id,_that.book,_that.chapter,_that.verse,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String book,  int chapter,  int verse,  HighlightColor color)  $default,) {final _that = this;
switch (_that) {
case _VerseHighlight():
return $default(_that.id,_that.book,_that.chapter,_that.verse,_that.color);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String book,  int chapter,  int verse,  HighlightColor color)?  $default,) {final _that = this;
switch (_that) {
case _VerseHighlight() when $default != null:
return $default(_that.id,_that.book,_that.chapter,_that.verse,_that.color);case _:
  return null;

}
}

}

/// @nodoc


class _VerseHighlight implements VerseHighlight {
  const _VerseHighlight({required this.id, required this.book, required this.chapter, required this.verse, required this.color});
  

@override final  String id;
@override final  String book;
@override final  int chapter;
@override final  int verse;
@override final  HighlightColor color;

/// Create a copy of VerseHighlight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerseHighlightCopyWith<_VerseHighlight> get copyWith => __$VerseHighlightCopyWithImpl<_VerseHighlight>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerseHighlight&&(identical(other.id, id) || other.id == id)&&(identical(other.book, book) || other.book == book)&&(identical(other.chapter, chapter) || other.chapter == chapter)&&(identical(other.verse, verse) || other.verse == verse)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode => Object.hash(runtimeType,id,book,chapter,verse,color);

@override
String toString() {
  return 'VerseHighlight(id: $id, book: $book, chapter: $chapter, verse: $verse, color: $color)';
}


}

/// @nodoc
abstract mixin class _$VerseHighlightCopyWith<$Res> implements $VerseHighlightCopyWith<$Res> {
  factory _$VerseHighlightCopyWith(_VerseHighlight value, $Res Function(_VerseHighlight) _then) = __$VerseHighlightCopyWithImpl;
@override @useResult
$Res call({
 String id, String book, int chapter, int verse, HighlightColor color
});




}
/// @nodoc
class __$VerseHighlightCopyWithImpl<$Res>
    implements _$VerseHighlightCopyWith<$Res> {
  __$VerseHighlightCopyWithImpl(this._self, this._then);

  final _VerseHighlight _self;
  final $Res Function(_VerseHighlight) _then;

/// Create a copy of VerseHighlight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? book = null,Object? chapter = null,Object? verse = null,Object? color = null,}) {
  return _then(_VerseHighlight(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,book: null == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as String,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,verse: null == verse ? _self.verse : verse // ignore: cast_nullable_to_non_nullable
as int,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as HighlightColor,
  ));
}


}

// dart format on
