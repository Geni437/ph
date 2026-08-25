// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_tv_program.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveTvProgram {

 String get id; String get title; int get dayOfWeek; String get startTime; String? get endTime; bool get isLive; String? get description; bool get isActive; int get sortOrder;
/// Create a copy of LiveTvProgram
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveTvProgramCopyWith<LiveTvProgram> get copyWith => _$LiveTvProgramCopyWithImpl<LiveTvProgram>(this as LiveTvProgram, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveTvProgram&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,dayOfWeek,startTime,endTime,isLive,description,isActive,sortOrder);

@override
String toString() {
  return 'LiveTvProgram(id: $id, title: $title, dayOfWeek: $dayOfWeek, startTime: $startTime, endTime: $endTime, isLive: $isLive, description: $description, isActive: $isActive, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $LiveTvProgramCopyWith<$Res>  {
  factory $LiveTvProgramCopyWith(LiveTvProgram value, $Res Function(LiveTvProgram) _then) = _$LiveTvProgramCopyWithImpl;
@useResult
$Res call({
 String id, String title, int dayOfWeek, String startTime, String? endTime, bool isLive, String? description, bool isActive, int sortOrder
});




}
/// @nodoc
class _$LiveTvProgramCopyWithImpl<$Res>
    implements $LiveTvProgramCopyWith<$Res> {
  _$LiveTvProgramCopyWithImpl(this._self, this._then);

  final LiveTvProgram _self;
  final $Res Function(LiveTvProgram) _then;

/// Create a copy of LiveTvProgram
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? dayOfWeek = null,Object? startTime = null,Object? endTime = freezed,Object? isLive = null,Object? description = freezed,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveTvProgram].
extension LiveTvProgramPatterns on LiveTvProgram {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveTvProgram value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveTvProgram() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveTvProgram value)  $default,){
final _that = this;
switch (_that) {
case _LiveTvProgram():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveTvProgram value)?  $default,){
final _that = this;
switch (_that) {
case _LiveTvProgram() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  int dayOfWeek,  String startTime,  String? endTime,  bool isLive,  String? description,  bool isActive,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveTvProgram() when $default != null:
return $default(_that.id,_that.title,_that.dayOfWeek,_that.startTime,_that.endTime,_that.isLive,_that.description,_that.isActive,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  int dayOfWeek,  String startTime,  String? endTime,  bool isLive,  String? description,  bool isActive,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _LiveTvProgram():
return $default(_that.id,_that.title,_that.dayOfWeek,_that.startTime,_that.endTime,_that.isLive,_that.description,_that.isActive,_that.sortOrder);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  int dayOfWeek,  String startTime,  String? endTime,  bool isLive,  String? description,  bool isActive,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _LiveTvProgram() when $default != null:
return $default(_that.id,_that.title,_that.dayOfWeek,_that.startTime,_that.endTime,_that.isLive,_that.description,_that.isActive,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _LiveTvProgram implements LiveTvProgram {
  const _LiveTvProgram({required this.id, required this.title, required this.dayOfWeek, required this.startTime, this.endTime, this.isLive = false, this.description, this.isActive = true, this.sortOrder = 0});
  

@override final  String id;
@override final  String title;
@override final  int dayOfWeek;
@override final  String startTime;
@override final  String? endTime;
@override@JsonKey() final  bool isLive;
@override final  String? description;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int sortOrder;

/// Create a copy of LiveTvProgram
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveTvProgramCopyWith<_LiveTvProgram> get copyWith => __$LiveTvProgramCopyWithImpl<_LiveTvProgram>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveTvProgram&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.dayOfWeek, dayOfWeek) || other.dayOfWeek == dayOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isLive, isLive) || other.isLive == isLive)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,dayOfWeek,startTime,endTime,isLive,description,isActive,sortOrder);

@override
String toString() {
  return 'LiveTvProgram(id: $id, title: $title, dayOfWeek: $dayOfWeek, startTime: $startTime, endTime: $endTime, isLive: $isLive, description: $description, isActive: $isActive, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$LiveTvProgramCopyWith<$Res> implements $LiveTvProgramCopyWith<$Res> {
  factory _$LiveTvProgramCopyWith(_LiveTvProgram value, $Res Function(_LiveTvProgram) _then) = __$LiveTvProgramCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, int dayOfWeek, String startTime, String? endTime, bool isLive, String? description, bool isActive, int sortOrder
});




}
/// @nodoc
class __$LiveTvProgramCopyWithImpl<$Res>
    implements _$LiveTvProgramCopyWith<$Res> {
  __$LiveTvProgramCopyWithImpl(this._self, this._then);

  final _LiveTvProgram _self;
  final $Res Function(_LiveTvProgram) _then;

/// Create a copy of LiveTvProgram
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? dayOfWeek = null,Object? startTime = null,Object? endTime = freezed,Object? isLive = null,Object? description = freezed,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(_LiveTvProgram(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dayOfWeek: null == dayOfWeek ? _self.dayOfWeek : dayOfWeek // ignore: cast_nullable_to_non_nullable
as int,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
