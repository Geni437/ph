// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'community_testimony.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CommunityTestimony {

 String get id; String get posterName; String get description; bool get isApproved; DateTime get createdAt; String? get title;
/// Create a copy of CommunityTestimony
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommunityTestimonyCopyWith<CommunityTestimony> get copyWith => _$CommunityTestimonyCopyWithImpl<CommunityTestimony>(this as CommunityTestimony, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommunityTestimony&&(identical(other.id, id) || other.id == id)&&(identical(other.posterName, posterName) || other.posterName == posterName)&&(identical(other.description, description) || other.description == description)&&(identical(other.isApproved, isApproved) || other.isApproved == isApproved)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode => Object.hash(runtimeType,id,posterName,description,isApproved,createdAt,title);

@override
String toString() {
  return 'CommunityTestimony(id: $id, posterName: $posterName, description: $description, isApproved: $isApproved, createdAt: $createdAt, title: $title)';
}


}

/// @nodoc
abstract mixin class $CommunityTestimonyCopyWith<$Res>  {
  factory $CommunityTestimonyCopyWith(CommunityTestimony value, $Res Function(CommunityTestimony) _then) = _$CommunityTestimonyCopyWithImpl;
@useResult
$Res call({
 String id, String posterName, String description, bool isApproved, DateTime createdAt, String? title
});




}
/// @nodoc
class _$CommunityTestimonyCopyWithImpl<$Res>
    implements $CommunityTestimonyCopyWith<$Res> {
  _$CommunityTestimonyCopyWithImpl(this._self, this._then);

  final CommunityTestimony _self;
  final $Res Function(CommunityTestimony) _then;

/// Create a copy of CommunityTestimony
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? posterName = null,Object? description = null,Object? isApproved = null,Object? createdAt = null,Object? title = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,posterName: null == posterName ? _self.posterName : posterName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isApproved: null == isApproved ? _self.isApproved : isApproved // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CommunityTestimony].
extension CommunityTestimonyPatterns on CommunityTestimony {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommunityTestimony value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommunityTestimony() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommunityTestimony value)  $default,){
final _that = this;
switch (_that) {
case _CommunityTestimony():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommunityTestimony value)?  $default,){
final _that = this;
switch (_that) {
case _CommunityTestimony() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String posterName,  String description,  bool isApproved,  DateTime createdAt,  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommunityTestimony() when $default != null:
return $default(_that.id,_that.posterName,_that.description,_that.isApproved,_that.createdAt,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String posterName,  String description,  bool isApproved,  DateTime createdAt,  String? title)  $default,) {final _that = this;
switch (_that) {
case _CommunityTestimony():
return $default(_that.id,_that.posterName,_that.description,_that.isApproved,_that.createdAt,_that.title);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String posterName,  String description,  bool isApproved,  DateTime createdAt,  String? title)?  $default,) {final _that = this;
switch (_that) {
case _CommunityTestimony() when $default != null:
return $default(_that.id,_that.posterName,_that.description,_that.isApproved,_that.createdAt,_that.title);case _:
  return null;

}
}

}

/// @nodoc


class _CommunityTestimony implements CommunityTestimony {
  const _CommunityTestimony({required this.id, required this.posterName, required this.description, required this.isApproved, required this.createdAt, this.title});
  

@override final  String id;
@override final  String posterName;
@override final  String description;
@override final  bool isApproved;
@override final  DateTime createdAt;
@override final  String? title;

/// Create a copy of CommunityTestimony
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommunityTestimonyCopyWith<_CommunityTestimony> get copyWith => __$CommunityTestimonyCopyWithImpl<_CommunityTestimony>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommunityTestimony&&(identical(other.id, id) || other.id == id)&&(identical(other.posterName, posterName) || other.posterName == posterName)&&(identical(other.description, description) || other.description == description)&&(identical(other.isApproved, isApproved) || other.isApproved == isApproved)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode => Object.hash(runtimeType,id,posterName,description,isApproved,createdAt,title);

@override
String toString() {
  return 'CommunityTestimony(id: $id, posterName: $posterName, description: $description, isApproved: $isApproved, createdAt: $createdAt, title: $title)';
}


}

/// @nodoc
abstract mixin class _$CommunityTestimonyCopyWith<$Res> implements $CommunityTestimonyCopyWith<$Res> {
  factory _$CommunityTestimonyCopyWith(_CommunityTestimony value, $Res Function(_CommunityTestimony) _then) = __$CommunityTestimonyCopyWithImpl;
@override @useResult
$Res call({
 String id, String posterName, String description, bool isApproved, DateTime createdAt, String? title
});




}
/// @nodoc
class __$CommunityTestimonyCopyWithImpl<$Res>
    implements _$CommunityTestimonyCopyWith<$Res> {
  __$CommunityTestimonyCopyWithImpl(this._self, this._then);

  final _CommunityTestimony _self;
  final $Res Function(_CommunityTestimony) _then;

/// Create a copy of CommunityTestimony
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? posterName = null,Object? description = null,Object? isApproved = null,Object? createdAt = null,Object? title = freezed,}) {
  return _then(_CommunityTestimony(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,posterName: null == posterName ? _self.posterName : posterName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isApproved: null == isApproved ? _self.isApproved : isApproved // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
