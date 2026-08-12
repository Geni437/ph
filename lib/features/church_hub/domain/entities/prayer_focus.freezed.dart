// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prayer_focus.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PrayerFocus {

 String get id; DateTime get weekStart; String get title; String get body;
/// Create a copy of PrayerFocus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrayerFocusCopyWith<PrayerFocus> get copyWith => _$PrayerFocusCopyWithImpl<PrayerFocus>(this as PrayerFocus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrayerFocus&&(identical(other.id, id) || other.id == id)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body));
}


@override
int get hashCode => Object.hash(runtimeType,id,weekStart,title,body);

@override
String toString() {
  return 'PrayerFocus(id: $id, weekStart: $weekStart, title: $title, body: $body)';
}


}

/// @nodoc
abstract mixin class $PrayerFocusCopyWith<$Res>  {
  factory $PrayerFocusCopyWith(PrayerFocus value, $Res Function(PrayerFocus) _then) = _$PrayerFocusCopyWithImpl;
@useResult
$Res call({
 String id, DateTime weekStart, String title, String body
});




}
/// @nodoc
class _$PrayerFocusCopyWithImpl<$Res>
    implements $PrayerFocusCopyWith<$Res> {
  _$PrayerFocusCopyWithImpl(this._self, this._then);

  final PrayerFocus _self;
  final $Res Function(PrayerFocus) _then;

/// Create a copy of PrayerFocus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? weekStart = null,Object? title = null,Object? body = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PrayerFocus].
extension PrayerFocusPatterns on PrayerFocus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrayerFocus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrayerFocus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrayerFocus value)  $default,){
final _that = this;
switch (_that) {
case _PrayerFocus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrayerFocus value)?  $default,){
final _that = this;
switch (_that) {
case _PrayerFocus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime weekStart,  String title,  String body)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrayerFocus() when $default != null:
return $default(_that.id,_that.weekStart,_that.title,_that.body);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime weekStart,  String title,  String body)  $default,) {final _that = this;
switch (_that) {
case _PrayerFocus():
return $default(_that.id,_that.weekStart,_that.title,_that.body);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime weekStart,  String title,  String body)?  $default,) {final _that = this;
switch (_that) {
case _PrayerFocus() when $default != null:
return $default(_that.id,_that.weekStart,_that.title,_that.body);case _:
  return null;

}
}

}

/// @nodoc


class _PrayerFocus implements PrayerFocus {
  const _PrayerFocus({required this.id, required this.weekStart, required this.title, required this.body});
  

@override final  String id;
@override final  DateTime weekStart;
@override final  String title;
@override final  String body;

/// Create a copy of PrayerFocus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrayerFocusCopyWith<_PrayerFocus> get copyWith => __$PrayerFocusCopyWithImpl<_PrayerFocus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrayerFocus&&(identical(other.id, id) || other.id == id)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body));
}


@override
int get hashCode => Object.hash(runtimeType,id,weekStart,title,body);

@override
String toString() {
  return 'PrayerFocus(id: $id, weekStart: $weekStart, title: $title, body: $body)';
}


}

/// @nodoc
abstract mixin class _$PrayerFocusCopyWith<$Res> implements $PrayerFocusCopyWith<$Res> {
  factory _$PrayerFocusCopyWith(_PrayerFocus value, $Res Function(_PrayerFocus) _then) = __$PrayerFocusCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime weekStart, String title, String body
});




}
/// @nodoc
class __$PrayerFocusCopyWithImpl<$Res>
    implements _$PrayerFocusCopyWith<$Res> {
  __$PrayerFocusCopyWithImpl(this._self, this._then);

  final _PrayerFocus _self;
  final $Res Function(_PrayerFocus) _then;

/// Create a copy of PrayerFocus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? weekStart = null,Object? title = null,Object? body = null,}) {
  return _then(_PrayerFocus(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
