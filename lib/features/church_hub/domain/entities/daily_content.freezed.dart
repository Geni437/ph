// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_content.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DailyContent {

 String get id; DailyContentKind get kind; DateTime get contentDate; String get body; String? get reference;
/// Create a copy of DailyContent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyContentCopyWith<DailyContent> get copyWith => _$DailyContentCopyWithImpl<DailyContent>(this as DailyContent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyContent&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.contentDate, contentDate) || other.contentDate == contentDate)&&(identical(other.body, body) || other.body == body)&&(identical(other.reference, reference) || other.reference == reference));
}


@override
int get hashCode => Object.hash(runtimeType,id,kind,contentDate,body,reference);

@override
String toString() {
  return 'DailyContent(id: $id, kind: $kind, contentDate: $contentDate, body: $body, reference: $reference)';
}


}

/// @nodoc
abstract mixin class $DailyContentCopyWith<$Res>  {
  factory $DailyContentCopyWith(DailyContent value, $Res Function(DailyContent) _then) = _$DailyContentCopyWithImpl;
@useResult
$Res call({
 String id, DailyContentKind kind, DateTime contentDate, String body, String? reference
});




}
/// @nodoc
class _$DailyContentCopyWithImpl<$Res>
    implements $DailyContentCopyWith<$Res> {
  _$DailyContentCopyWithImpl(this._self, this._then);

  final DailyContent _self;
  final $Res Function(DailyContent) _then;

/// Create a copy of DailyContent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? contentDate = null,Object? body = null,Object? reference = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DailyContentKind,contentDate: null == contentDate ? _self.contentDate : contentDate // ignore: cast_nullable_to_non_nullable
as DateTime,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyContent].
extension DailyContentPatterns on DailyContent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyContent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyContent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyContent value)  $default,){
final _that = this;
switch (_that) {
case _DailyContent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyContent value)?  $default,){
final _that = this;
switch (_that) {
case _DailyContent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DailyContentKind kind,  DateTime contentDate,  String body,  String? reference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyContent() when $default != null:
return $default(_that.id,_that.kind,_that.contentDate,_that.body,_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DailyContentKind kind,  DateTime contentDate,  String body,  String? reference)  $default,) {final _that = this;
switch (_that) {
case _DailyContent():
return $default(_that.id,_that.kind,_that.contentDate,_that.body,_that.reference);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DailyContentKind kind,  DateTime contentDate,  String body,  String? reference)?  $default,) {final _that = this;
switch (_that) {
case _DailyContent() when $default != null:
return $default(_that.id,_that.kind,_that.contentDate,_that.body,_that.reference);case _:
  return null;

}
}

}

/// @nodoc


class _DailyContent implements DailyContent {
  const _DailyContent({required this.id, required this.kind, required this.contentDate, required this.body, this.reference});
  

@override final  String id;
@override final  DailyContentKind kind;
@override final  DateTime contentDate;
@override final  String body;
@override final  String? reference;

/// Create a copy of DailyContent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyContentCopyWith<_DailyContent> get copyWith => __$DailyContentCopyWithImpl<_DailyContent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyContent&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.contentDate, contentDate) || other.contentDate == contentDate)&&(identical(other.body, body) || other.body == body)&&(identical(other.reference, reference) || other.reference == reference));
}


@override
int get hashCode => Object.hash(runtimeType,id,kind,contentDate,body,reference);

@override
String toString() {
  return 'DailyContent(id: $id, kind: $kind, contentDate: $contentDate, body: $body, reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$DailyContentCopyWith<$Res> implements $DailyContentCopyWith<$Res> {
  factory _$DailyContentCopyWith(_DailyContent value, $Res Function(_DailyContent) _then) = __$DailyContentCopyWithImpl;
@override @useResult
$Res call({
 String id, DailyContentKind kind, DateTime contentDate, String body, String? reference
});




}
/// @nodoc
class __$DailyContentCopyWithImpl<$Res>
    implements _$DailyContentCopyWith<$Res> {
  __$DailyContentCopyWithImpl(this._self, this._then);

  final _DailyContent _self;
  final $Res Function(_DailyContent) _then;

/// Create a copy of DailyContent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? contentDate = null,Object? body = null,Object? reference = freezed,}) {
  return _then(_DailyContent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DailyContentKind,contentDate: null == contentDate ? _self.contentDate : contentDate // ignore: cast_nullable_to_non_nullable
as DateTime,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
