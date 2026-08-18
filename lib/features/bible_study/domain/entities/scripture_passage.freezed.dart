// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scripture_passage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScriptureVerse {

 int get number; String get text;
/// Create a copy of ScriptureVerse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScriptureVerseCopyWith<ScriptureVerse> get copyWith => _$ScriptureVerseCopyWithImpl<ScriptureVerse>(this as ScriptureVerse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScriptureVerse&&(identical(other.number, number) || other.number == number)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode => Object.hash(runtimeType,number,text);

@override
String toString() {
  return 'ScriptureVerse(number: $number, text: $text)';
}


}

/// @nodoc
abstract mixin class $ScriptureVerseCopyWith<$Res>  {
  factory $ScriptureVerseCopyWith(ScriptureVerse value, $Res Function(ScriptureVerse) _then) = _$ScriptureVerseCopyWithImpl;
@useResult
$Res call({
 int number, String text
});




}
/// @nodoc
class _$ScriptureVerseCopyWithImpl<$Res>
    implements $ScriptureVerseCopyWith<$Res> {
  _$ScriptureVerseCopyWithImpl(this._self, this._then);

  final ScriptureVerse _self;
  final $Res Function(ScriptureVerse) _then;

/// Create a copy of ScriptureVerse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? text = null,}) {
  return _then(_self.copyWith(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ScriptureVerse].
extension ScriptureVersePatterns on ScriptureVerse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScriptureVerse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScriptureVerse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScriptureVerse value)  $default,){
final _that = this;
switch (_that) {
case _ScriptureVerse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScriptureVerse value)?  $default,){
final _that = this;
switch (_that) {
case _ScriptureVerse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  String text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScriptureVerse() when $default != null:
return $default(_that.number,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  String text)  $default,) {final _that = this;
switch (_that) {
case _ScriptureVerse():
return $default(_that.number,_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  String text)?  $default,) {final _that = this;
switch (_that) {
case _ScriptureVerse() when $default != null:
return $default(_that.number,_that.text);case _:
  return null;

}
}

}

/// @nodoc


class _ScriptureVerse implements ScriptureVerse {
  const _ScriptureVerse({required this.number, required this.text});
  

@override final  int number;
@override final  String text;

/// Create a copy of ScriptureVerse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScriptureVerseCopyWith<_ScriptureVerse> get copyWith => __$ScriptureVerseCopyWithImpl<_ScriptureVerse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScriptureVerse&&(identical(other.number, number) || other.number == number)&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode => Object.hash(runtimeType,number,text);

@override
String toString() {
  return 'ScriptureVerse(number: $number, text: $text)';
}


}

/// @nodoc
abstract mixin class _$ScriptureVerseCopyWith<$Res> implements $ScriptureVerseCopyWith<$Res> {
  factory _$ScriptureVerseCopyWith(_ScriptureVerse value, $Res Function(_ScriptureVerse) _then) = __$ScriptureVerseCopyWithImpl;
@override @useResult
$Res call({
 int number, String text
});




}
/// @nodoc
class __$ScriptureVerseCopyWithImpl<$Res>
    implements _$ScriptureVerseCopyWith<$Res> {
  __$ScriptureVerseCopyWithImpl(this._self, this._then);

  final _ScriptureVerse _self;
  final $Res Function(_ScriptureVerse) _then;

/// Create a copy of ScriptureVerse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? text = null,}) {
  return _then(_ScriptureVerse(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ScripturePassage {

 String get reference; String get translationName; List<ScriptureVerse> get verses;
/// Create a copy of ScripturePassage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScripturePassageCopyWith<ScripturePassage> get copyWith => _$ScripturePassageCopyWithImpl<ScripturePassage>(this as ScripturePassage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScripturePassage&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.translationName, translationName) || other.translationName == translationName)&&const DeepCollectionEquality().equals(other.verses, verses));
}


@override
int get hashCode => Object.hash(runtimeType,reference,translationName,const DeepCollectionEquality().hash(verses));

@override
String toString() {
  return 'ScripturePassage(reference: $reference, translationName: $translationName, verses: $verses)';
}


}

/// @nodoc
abstract mixin class $ScripturePassageCopyWith<$Res>  {
  factory $ScripturePassageCopyWith(ScripturePassage value, $Res Function(ScripturePassage) _then) = _$ScripturePassageCopyWithImpl;
@useResult
$Res call({
 String reference, String translationName, List<ScriptureVerse> verses
});




}
/// @nodoc
class _$ScripturePassageCopyWithImpl<$Res>
    implements $ScripturePassageCopyWith<$Res> {
  _$ScripturePassageCopyWithImpl(this._self, this._then);

  final ScripturePassage _self;
  final $Res Function(ScripturePassage) _then;

/// Create a copy of ScripturePassage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reference = null,Object? translationName = null,Object? verses = null,}) {
  return _then(_self.copyWith(
reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,translationName: null == translationName ? _self.translationName : translationName // ignore: cast_nullable_to_non_nullable
as String,verses: null == verses ? _self.verses : verses // ignore: cast_nullable_to_non_nullable
as List<ScriptureVerse>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScripturePassage].
extension ScripturePassagePatterns on ScripturePassage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScripturePassage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScripturePassage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScripturePassage value)  $default,){
final _that = this;
switch (_that) {
case _ScripturePassage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScripturePassage value)?  $default,){
final _that = this;
switch (_that) {
case _ScripturePassage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reference,  String translationName,  List<ScriptureVerse> verses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScripturePassage() when $default != null:
return $default(_that.reference,_that.translationName,_that.verses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reference,  String translationName,  List<ScriptureVerse> verses)  $default,) {final _that = this;
switch (_that) {
case _ScripturePassage():
return $default(_that.reference,_that.translationName,_that.verses);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reference,  String translationName,  List<ScriptureVerse> verses)?  $default,) {final _that = this;
switch (_that) {
case _ScripturePassage() when $default != null:
return $default(_that.reference,_that.translationName,_that.verses);case _:
  return null;

}
}

}

/// @nodoc


class _ScripturePassage implements ScripturePassage {
  const _ScripturePassage({required this.reference, required this.translationName, required final  List<ScriptureVerse> verses}): _verses = verses;
  

@override final  String reference;
@override final  String translationName;
 final  List<ScriptureVerse> _verses;
@override List<ScriptureVerse> get verses {
  if (_verses is EqualUnmodifiableListView) return _verses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_verses);
}


/// Create a copy of ScripturePassage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScripturePassageCopyWith<_ScripturePassage> get copyWith => __$ScripturePassageCopyWithImpl<_ScripturePassage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScripturePassage&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.translationName, translationName) || other.translationName == translationName)&&const DeepCollectionEquality().equals(other._verses, _verses));
}


@override
int get hashCode => Object.hash(runtimeType,reference,translationName,const DeepCollectionEquality().hash(_verses));

@override
String toString() {
  return 'ScripturePassage(reference: $reference, translationName: $translationName, verses: $verses)';
}


}

/// @nodoc
abstract mixin class _$ScripturePassageCopyWith<$Res> implements $ScripturePassageCopyWith<$Res> {
  factory _$ScripturePassageCopyWith(_ScripturePassage value, $Res Function(_ScripturePassage) _then) = __$ScripturePassageCopyWithImpl;
@override @useResult
$Res call({
 String reference, String translationName, List<ScriptureVerse> verses
});




}
/// @nodoc
class __$ScripturePassageCopyWithImpl<$Res>
    implements _$ScripturePassageCopyWith<$Res> {
  __$ScripturePassageCopyWithImpl(this._self, this._then);

  final _ScripturePassage _self;
  final $Res Function(_ScripturePassage) _then;

/// Create a copy of ScripturePassage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reference = null,Object? translationName = null,Object? verses = null,}) {
  return _then(_ScripturePassage(
reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,translationName: null == translationName ? _self.translationName : translationName // ignore: cast_nullable_to_non_nullable
as String,verses: null == verses ? _self._verses : verses // ignore: cast_nullable_to_non_nullable
as List<ScriptureVerse>,
  ));
}


}

// dart format on
