// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceNote {

 String get id; String get title; String get noteText; DateTime get updatedAt; String? get segmentId; String? get sermonId; DateTime? get serviceDate;
/// Create a copy of ServiceNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceNoteCopyWith<ServiceNote> get copyWith => _$ServiceNoteCopyWithImpl<ServiceNote>(this as ServiceNote, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.noteText, noteText) || other.noteText == noteText)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.segmentId, segmentId) || other.segmentId == segmentId)&&(identical(other.sermonId, sermonId) || other.sermonId == sermonId)&&(identical(other.serviceDate, serviceDate) || other.serviceDate == serviceDate));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,noteText,updatedAt,segmentId,sermonId,serviceDate);

@override
String toString() {
  return 'ServiceNote(id: $id, title: $title, noteText: $noteText, updatedAt: $updatedAt, segmentId: $segmentId, sermonId: $sermonId, serviceDate: $serviceDate)';
}


}

/// @nodoc
abstract mixin class $ServiceNoteCopyWith<$Res>  {
  factory $ServiceNoteCopyWith(ServiceNote value, $Res Function(ServiceNote) _then) = _$ServiceNoteCopyWithImpl;
@useResult
$Res call({
 String id, String title, String noteText, DateTime updatedAt, String? segmentId, String? sermonId, DateTime? serviceDate
});




}
/// @nodoc
class _$ServiceNoteCopyWithImpl<$Res>
    implements $ServiceNoteCopyWith<$Res> {
  _$ServiceNoteCopyWithImpl(this._self, this._then);

  final ServiceNote _self;
  final $Res Function(ServiceNote) _then;

/// Create a copy of ServiceNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? noteText = null,Object? updatedAt = null,Object? segmentId = freezed,Object? sermonId = freezed,Object? serviceDate = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,noteText: null == noteText ? _self.noteText : noteText // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,segmentId: freezed == segmentId ? _self.segmentId : segmentId // ignore: cast_nullable_to_non_nullable
as String?,sermonId: freezed == sermonId ? _self.sermonId : sermonId // ignore: cast_nullable_to_non_nullable
as String?,serviceDate: freezed == serviceDate ? _self.serviceDate : serviceDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceNote].
extension ServiceNotePatterns on ServiceNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceNote value)  $default,){
final _that = this;
switch (_that) {
case _ServiceNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceNote value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String noteText,  DateTime updatedAt,  String? segmentId,  String? sermonId,  DateTime? serviceDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceNote() when $default != null:
return $default(_that.id,_that.title,_that.noteText,_that.updatedAt,_that.segmentId,_that.sermonId,_that.serviceDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String noteText,  DateTime updatedAt,  String? segmentId,  String? sermonId,  DateTime? serviceDate)  $default,) {final _that = this;
switch (_that) {
case _ServiceNote():
return $default(_that.id,_that.title,_that.noteText,_that.updatedAt,_that.segmentId,_that.sermonId,_that.serviceDate);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String noteText,  DateTime updatedAt,  String? segmentId,  String? sermonId,  DateTime? serviceDate)?  $default,) {final _that = this;
switch (_that) {
case _ServiceNote() when $default != null:
return $default(_that.id,_that.title,_that.noteText,_that.updatedAt,_that.segmentId,_that.sermonId,_that.serviceDate);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceNote implements ServiceNote {
  const _ServiceNote({required this.id, required this.title, required this.noteText, required this.updatedAt, this.segmentId, this.sermonId, this.serviceDate});
  

@override final  String id;
@override final  String title;
@override final  String noteText;
@override final  DateTime updatedAt;
@override final  String? segmentId;
@override final  String? sermonId;
@override final  DateTime? serviceDate;

/// Create a copy of ServiceNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceNoteCopyWith<_ServiceNote> get copyWith => __$ServiceNoteCopyWithImpl<_ServiceNote>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.noteText, noteText) || other.noteText == noteText)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.segmentId, segmentId) || other.segmentId == segmentId)&&(identical(other.sermonId, sermonId) || other.sermonId == sermonId)&&(identical(other.serviceDate, serviceDate) || other.serviceDate == serviceDate));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,noteText,updatedAt,segmentId,sermonId,serviceDate);

@override
String toString() {
  return 'ServiceNote(id: $id, title: $title, noteText: $noteText, updatedAt: $updatedAt, segmentId: $segmentId, sermonId: $sermonId, serviceDate: $serviceDate)';
}


}

/// @nodoc
abstract mixin class _$ServiceNoteCopyWith<$Res> implements $ServiceNoteCopyWith<$Res> {
  factory _$ServiceNoteCopyWith(_ServiceNote value, $Res Function(_ServiceNote) _then) = __$ServiceNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String noteText, DateTime updatedAt, String? segmentId, String? sermonId, DateTime? serviceDate
});




}
/// @nodoc
class __$ServiceNoteCopyWithImpl<$Res>
    implements _$ServiceNoteCopyWith<$Res> {
  __$ServiceNoteCopyWithImpl(this._self, this._then);

  final _ServiceNote _self;
  final $Res Function(_ServiceNote) _then;

/// Create a copy of ServiceNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? noteText = null,Object? updatedAt = null,Object? segmentId = freezed,Object? sermonId = freezed,Object? serviceDate = freezed,}) {
  return _then(_ServiceNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,noteText: null == noteText ? _self.noteText : noteText // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,segmentId: freezed == segmentId ? _self.segmentId : segmentId // ignore: cast_nullable_to_non_nullable
as String?,sermonId: freezed == sermonId ? _self.sermonId : sermonId // ignore: cast_nullable_to_non_nullable
as String?,serviceDate: freezed == serviceDate ? _self.serviceDate : serviceDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
