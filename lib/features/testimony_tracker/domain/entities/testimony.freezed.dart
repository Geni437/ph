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

 String get id; String get description; bool get isPublic; bool get isApproved; DateTime get createdAt; String? get title;
/// Create a copy of Testimony
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TestimonyCopyWith<Testimony> get copyWith => _$TestimonyCopyWithImpl<Testimony>(this as Testimony, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Testimony&&(identical(other.id, id) || other.id == id)&&(identical(other.description, description) || other.description == description)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.isApproved, isApproved) || other.isApproved == isApproved)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode => Object.hash(runtimeType,id,description,isPublic,isApproved,createdAt,title);

@override
String toString() {
  return 'Testimony(id: $id, description: $description, isPublic: $isPublic, isApproved: $isApproved, createdAt: $createdAt, title: $title)';
}


}

/// @nodoc
abstract mixin class $TestimonyCopyWith<$Res>  {
  factory $TestimonyCopyWith(Testimony value, $Res Function(Testimony) _then) = _$TestimonyCopyWithImpl;
@useResult
$Res call({
 String id, String description, bool isPublic, bool isApproved, DateTime createdAt, String? title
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? description = null,Object? isPublic = null,Object? isApproved = null,Object? createdAt = null,Object? title = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,isApproved: null == isApproved ? _self.isApproved : isApproved // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String description,  bool isPublic,  bool isApproved,  DateTime createdAt,  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Testimony() when $default != null:
return $default(_that.id,_that.description,_that.isPublic,_that.isApproved,_that.createdAt,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String description,  bool isPublic,  bool isApproved,  DateTime createdAt,  String? title)  $default,) {final _that = this;
switch (_that) {
case _Testimony():
return $default(_that.id,_that.description,_that.isPublic,_that.isApproved,_that.createdAt,_that.title);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String description,  bool isPublic,  bool isApproved,  DateTime createdAt,  String? title)?  $default,) {final _that = this;
switch (_that) {
case _Testimony() when $default != null:
return $default(_that.id,_that.description,_that.isPublic,_that.isApproved,_that.createdAt,_that.title);case _:
  return null;

}
}

}

/// @nodoc


class _Testimony implements Testimony {
  const _Testimony({required this.id, required this.description, required this.isPublic, required this.isApproved, required this.createdAt, this.title});
  

@override final  String id;
@override final  String description;
@override final  bool isPublic;
@override final  bool isApproved;
@override final  DateTime createdAt;
@override final  String? title;

/// Create a copy of Testimony
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TestimonyCopyWith<_Testimony> get copyWith => __$TestimonyCopyWithImpl<_Testimony>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Testimony&&(identical(other.id, id) || other.id == id)&&(identical(other.description, description) || other.description == description)&&(identical(other.isPublic, isPublic) || other.isPublic == isPublic)&&(identical(other.isApproved, isApproved) || other.isApproved == isApproved)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode => Object.hash(runtimeType,id,description,isPublic,isApproved,createdAt,title);

@override
String toString() {
  return 'Testimony(id: $id, description: $description, isPublic: $isPublic, isApproved: $isApproved, createdAt: $createdAt, title: $title)';
}


}

/// @nodoc
abstract mixin class _$TestimonyCopyWith<$Res> implements $TestimonyCopyWith<$Res> {
  factory _$TestimonyCopyWith(_Testimony value, $Res Function(_Testimony) _then) = __$TestimonyCopyWithImpl;
@override @useResult
$Res call({
 String id, String description, bool isPublic, bool isApproved, DateTime createdAt, String? title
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? description = null,Object? isPublic = null,Object? isApproved = null,Object? createdAt = null,Object? title = freezed,}) {
  return _then(_Testimony(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isPublic: null == isPublic ? _self.isPublic : isPublic // ignore: cast_nullable_to_non_nullable
as bool,isApproved: null == isApproved ? _self.isApproved : isApproved // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
