// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ministry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Ministry {

 String get id; String get name; String? get description; String? get meetingSchedule; String? get location; String? get imageUrl; String? get categoryId; String? get categoryName; String? get leaderId; String? get leaderName;
/// Create a copy of Ministry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MinistryCopyWith<Ministry> get copyWith => _$MinistryCopyWithImpl<Ministry>(this as Ministry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ministry&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.meetingSchedule, meetingSchedule) || other.meetingSchedule == meetingSchedule)&&(identical(other.location, location) || other.location == location)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.leaderId, leaderId) || other.leaderId == leaderId)&&(identical(other.leaderName, leaderName) || other.leaderName == leaderName));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,description,meetingSchedule,location,imageUrl,categoryId,categoryName,leaderId,leaderName);

@override
String toString() {
  return 'Ministry(id: $id, name: $name, description: $description, meetingSchedule: $meetingSchedule, location: $location, imageUrl: $imageUrl, categoryId: $categoryId, categoryName: $categoryName, leaderId: $leaderId, leaderName: $leaderName)';
}


}

/// @nodoc
abstract mixin class $MinistryCopyWith<$Res>  {
  factory $MinistryCopyWith(Ministry value, $Res Function(Ministry) _then) = _$MinistryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? meetingSchedule, String? location, String? imageUrl, String? categoryId, String? categoryName, String? leaderId, String? leaderName
});




}
/// @nodoc
class _$MinistryCopyWithImpl<$Res>
    implements $MinistryCopyWith<$Res> {
  _$MinistryCopyWithImpl(this._self, this._then);

  final Ministry _self;
  final $Res Function(Ministry) _then;

/// Create a copy of Ministry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? meetingSchedule = freezed,Object? location = freezed,Object? imageUrl = freezed,Object? categoryId = freezed,Object? categoryName = freezed,Object? leaderId = freezed,Object? leaderName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,meetingSchedule: freezed == meetingSchedule ? _self.meetingSchedule : meetingSchedule // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,leaderId: freezed == leaderId ? _self.leaderId : leaderId // ignore: cast_nullable_to_non_nullable
as String?,leaderName: freezed == leaderName ? _self.leaderName : leaderName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Ministry].
extension MinistryPatterns on Ministry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ministry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ministry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ministry value)  $default,){
final _that = this;
switch (_that) {
case _Ministry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ministry value)?  $default,){
final _that = this;
switch (_that) {
case _Ministry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? meetingSchedule,  String? location,  String? imageUrl,  String? categoryId,  String? categoryName,  String? leaderId,  String? leaderName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ministry() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.meetingSchedule,_that.location,_that.imageUrl,_that.categoryId,_that.categoryName,_that.leaderId,_that.leaderName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? meetingSchedule,  String? location,  String? imageUrl,  String? categoryId,  String? categoryName,  String? leaderId,  String? leaderName)  $default,) {final _that = this;
switch (_that) {
case _Ministry():
return $default(_that.id,_that.name,_that.description,_that.meetingSchedule,_that.location,_that.imageUrl,_that.categoryId,_that.categoryName,_that.leaderId,_that.leaderName);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? meetingSchedule,  String? location,  String? imageUrl,  String? categoryId,  String? categoryName,  String? leaderId,  String? leaderName)?  $default,) {final _that = this;
switch (_that) {
case _Ministry() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.meetingSchedule,_that.location,_that.imageUrl,_that.categoryId,_that.categoryName,_that.leaderId,_that.leaderName);case _:
  return null;

}
}

}

/// @nodoc


class _Ministry implements Ministry {
  const _Ministry({required this.id, required this.name, this.description, this.meetingSchedule, this.location, this.imageUrl, this.categoryId, this.categoryName, this.leaderId, this.leaderName});
  

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? meetingSchedule;
@override final  String? location;
@override final  String? imageUrl;
@override final  String? categoryId;
@override final  String? categoryName;
@override final  String? leaderId;
@override final  String? leaderName;

/// Create a copy of Ministry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MinistryCopyWith<_Ministry> get copyWith => __$MinistryCopyWithImpl<_Ministry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ministry&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.meetingSchedule, meetingSchedule) || other.meetingSchedule == meetingSchedule)&&(identical(other.location, location) || other.location == location)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.leaderId, leaderId) || other.leaderId == leaderId)&&(identical(other.leaderName, leaderName) || other.leaderName == leaderName));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,description,meetingSchedule,location,imageUrl,categoryId,categoryName,leaderId,leaderName);

@override
String toString() {
  return 'Ministry(id: $id, name: $name, description: $description, meetingSchedule: $meetingSchedule, location: $location, imageUrl: $imageUrl, categoryId: $categoryId, categoryName: $categoryName, leaderId: $leaderId, leaderName: $leaderName)';
}


}

/// @nodoc
abstract mixin class _$MinistryCopyWith<$Res> implements $MinistryCopyWith<$Res> {
  factory _$MinistryCopyWith(_Ministry value, $Res Function(_Ministry) _then) = __$MinistryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? meetingSchedule, String? location, String? imageUrl, String? categoryId, String? categoryName, String? leaderId, String? leaderName
});




}
/// @nodoc
class __$MinistryCopyWithImpl<$Res>
    implements _$MinistryCopyWith<$Res> {
  __$MinistryCopyWithImpl(this._self, this._then);

  final _Ministry _self;
  final $Res Function(_Ministry) _then;

/// Create a copy of Ministry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? meetingSchedule = freezed,Object? location = freezed,Object? imageUrl = freezed,Object? categoryId = freezed,Object? categoryName = freezed,Object? leaderId = freezed,Object? leaderName = freezed,}) {
  return _then(_Ministry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,meetingSchedule: freezed == meetingSchedule ? _self.meetingSchedule : meetingSchedule // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,leaderId: freezed == leaderId ? _self.leaderId : leaderId // ignore: cast_nullable_to_non_nullable
as String?,leaderName: freezed == leaderName ? _self.leaderName : leaderName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
