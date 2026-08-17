// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_time.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceTime {

 String get id; String get label; int get dayOfWeek; String get startTime; String? get location; bool get isActive; int get sortOrder;
/// Create a copy of ServiceTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceTimeCopyWith<ServiceTime> get copyWith => _$ServiceTimeCopyWithImpl<ServiceTime>(this as ServiceTime, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceTime&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.location, location) || other.location == location)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode => Object.hash(runtimeType,id,label,dayOfWeek,startTime,location,isActive,sortOrder);

@override
String toString() {
  return 'ServiceTime(id: $id, label: $label, dayOfWeek: $dayOfWeek, startTime: $startTime, location: $location, isActive: $isActive, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $ServiceTimeCopyWith<$Res>  {
  factory $ServiceTimeCopyWith(ServiceTime value, $Res Function(ServiceTime) _then) = _$ServiceTimeCopyWithImpl;
@useResult
$Res call({
 String id, String label, int dayOfWeek, String startTime, String? location, bool isActive, int sortOrder
});




}
/// @nodoc
class _$ServiceTimeCopyWithImpl<$Res>
    implements $ServiceTimeCopyWith<$Res> {
  _$ServiceTimeCopyWithImpl(this._self, this._then);

  final ServiceTime _self;
  final $Res Function(ServiceTime) _then;

/// Create a copy of ServiceTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? dayOfWeek = null,Object? startTime = null,Object? location = freezed,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceTime].
extension ServiceTimePatterns on ServiceTime {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceTime value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceTime() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceTime value)  $default,){
final _that = this;
switch (_that) {
case _ServiceTime():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceTime value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceTime() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label,  int dayOfWeek,  String startTime,  String? location,  bool isActive,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceTime() when $default != null:
return $default(_that.id,_that.label,_that.dayOfWeek,_that.startTime,_that.location,_that.isActive,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label,  int dayOfWeek,  String startTime,  String? location,  bool isActive,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _ServiceTime():
return $default(_that.id,_that.label,_that.dayOfWeek,_that.startTime,_that.location,_that.isActive,_that.sortOrder);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label,  int dayOfWeek,  String startTime,  String? location,  bool isActive,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _ServiceTime() when $default != null:
return $default(_that.id,_that.label,_that.dayOfWeek,_that.startTime,_that.location,_that.isActive,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceTime implements ServiceTime {
  const _ServiceTime({required this.id, required this.label, required this.dayOfWeek, required this.startTime, this.location, this.isActive = true, this.sortOrder = 0});
  

@override final  String id;
@override final  String label;
@override final  int dayOfWeek;
@override final  String startTime;
@override final  String? location;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int sortOrder;

/// Create a copy of ServiceTime
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceTimeCopyWith<_ServiceTime> get copyWith => __$ServiceTimeCopyWithImpl<_ServiceTime>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceTime&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.location, location) || other.location == location)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode => Object.hash(runtimeType,id,label,dayOfWeek,startTime,location,isActive,sortOrder);

@override
String toString() {
  return 'ServiceTime(id: $id, label: $label, dayOfWeek: $dayOfWeek, startTime: $startTime, location: $location, isActive: $isActive, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$ServiceTimeCopyWith<$Res> implements $ServiceTimeCopyWith<$Res> {
  factory _$ServiceTimeCopyWith(_ServiceTime value, $Res Function(_ServiceTime) _then) = __$ServiceTimeCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, int dayOfWeek, String startTime, String? location, bool isActive, int sortOrder
});




}
/// @nodoc
class __$ServiceTimeCopyWithImpl<$Res>
    implements _$ServiceTimeCopyWith<$Res> {
  __$ServiceTimeCopyWithImpl(this._self, this._then);

  final _ServiceTime _self;
  final $Res Function(_ServiceTime) _then;

/// Create a copy of ServiceTime
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? dayOfWeek = null,Object? startTime = null,Object? location = freezed,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(_ServiceTime(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
