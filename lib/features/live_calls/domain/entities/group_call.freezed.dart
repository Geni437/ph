// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_call.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupCall {

 String get id; String get title; String get createdBy; DateTime get scheduledTime; bool get isOpen; GroupCallStatus get status; String? get description; int? get maxParticipants; DateTime? get callStartedAt; DateTime? get callEndedAt;
/// Create a copy of GroupCall
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupCallCopyWith<GroupCall> get copyWith => _$GroupCallCopyWithImpl<GroupCall>(this as GroupCall, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupCall&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.scheduledTime, scheduledTime) || other.scheduledTime == scheduledTime)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.status, status) || other.status == status)&&(identical(other.description, description) || other.description == description)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants)&&(identical(other.callStartedAt, callStartedAt) || other.callStartedAt == callStartedAt)&&(identical(other.callEndedAt, callEndedAt) || other.callEndedAt == callEndedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,createdBy,scheduledTime,isOpen,status,description,maxParticipants,callStartedAt,callEndedAt);

@override
String toString() {
  return 'GroupCall(id: $id, title: $title, createdBy: $createdBy, scheduledTime: $scheduledTime, isOpen: $isOpen, status: $status, description: $description, maxParticipants: $maxParticipants, callStartedAt: $callStartedAt, callEndedAt: $callEndedAt)';
}


}

/// @nodoc
abstract mixin class $GroupCallCopyWith<$Res>  {
  factory $GroupCallCopyWith(GroupCall value, $Res Function(GroupCall) _then) = _$GroupCallCopyWithImpl;
@useResult
$Res call({
 String id, String title, String createdBy, DateTime scheduledTime, bool isOpen, GroupCallStatus status, String? description, int? maxParticipants, DateTime? callStartedAt, DateTime? callEndedAt
});




}
/// @nodoc
class _$GroupCallCopyWithImpl<$Res>
    implements $GroupCallCopyWith<$Res> {
  _$GroupCallCopyWithImpl(this._self, this._then);

  final GroupCall _self;
  final $Res Function(GroupCall) _then;

/// Create a copy of GroupCall
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? createdBy = null,Object? scheduledTime = null,Object? isOpen = null,Object? status = null,Object? description = freezed,Object? maxParticipants = freezed,Object? callStartedAt = freezed,Object? callEndedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,scheduledTime: null == scheduledTime ? _self.scheduledTime : scheduledTime // ignore: cast_nullable_to_non_nullable
as DateTime,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupCallStatus,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,maxParticipants: freezed == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int?,callStartedAt: freezed == callStartedAt ? _self.callStartedAt : callStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,callEndedAt: freezed == callEndedAt ? _self.callEndedAt : callEndedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupCall].
extension GroupCallPatterns on GroupCall {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupCall value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupCall() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupCall value)  $default,){
final _that = this;
switch (_that) {
case _GroupCall():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupCall value)?  $default,){
final _that = this;
switch (_that) {
case _GroupCall() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String createdBy,  DateTime scheduledTime,  bool isOpen,  GroupCallStatus status,  String? description,  int? maxParticipants,  DateTime? callStartedAt,  DateTime? callEndedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupCall() when $default != null:
return $default(_that.id,_that.title,_that.createdBy,_that.scheduledTime,_that.isOpen,_that.status,_that.description,_that.maxParticipants,_that.callStartedAt,_that.callEndedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String createdBy,  DateTime scheduledTime,  bool isOpen,  GroupCallStatus status,  String? description,  int? maxParticipants,  DateTime? callStartedAt,  DateTime? callEndedAt)  $default,) {final _that = this;
switch (_that) {
case _GroupCall():
return $default(_that.id,_that.title,_that.createdBy,_that.scheduledTime,_that.isOpen,_that.status,_that.description,_that.maxParticipants,_that.callStartedAt,_that.callEndedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String createdBy,  DateTime scheduledTime,  bool isOpen,  GroupCallStatus status,  String? description,  int? maxParticipants,  DateTime? callStartedAt,  DateTime? callEndedAt)?  $default,) {final _that = this;
switch (_that) {
case _GroupCall() when $default != null:
return $default(_that.id,_that.title,_that.createdBy,_that.scheduledTime,_that.isOpen,_that.status,_that.description,_that.maxParticipants,_that.callStartedAt,_that.callEndedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GroupCall implements GroupCall {
  const _GroupCall({required this.id, required this.title, required this.createdBy, required this.scheduledTime, required this.isOpen, required this.status, this.description, this.maxParticipants, this.callStartedAt, this.callEndedAt});
  

@override final  String id;
@override final  String title;
@override final  String createdBy;
@override final  DateTime scheduledTime;
@override final  bool isOpen;
@override final  GroupCallStatus status;
@override final  String? description;
@override final  int? maxParticipants;
@override final  DateTime? callStartedAt;
@override final  DateTime? callEndedAt;

/// Create a copy of GroupCall
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupCallCopyWith<_GroupCall> get copyWith => __$GroupCallCopyWithImpl<_GroupCall>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupCall&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.scheduledTime, scheduledTime) || other.scheduledTime == scheduledTime)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.status, status) || other.status == status)&&(identical(other.description, description) || other.description == description)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants)&&(identical(other.callStartedAt, callStartedAt) || other.callStartedAt == callStartedAt)&&(identical(other.callEndedAt, callEndedAt) || other.callEndedAt == callEndedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,createdBy,scheduledTime,isOpen,status,description,maxParticipants,callStartedAt,callEndedAt);

@override
String toString() {
  return 'GroupCall(id: $id, title: $title, createdBy: $createdBy, scheduledTime: $scheduledTime, isOpen: $isOpen, status: $status, description: $description, maxParticipants: $maxParticipants, callStartedAt: $callStartedAt, callEndedAt: $callEndedAt)';
}


}

/// @nodoc
abstract mixin class _$GroupCallCopyWith<$Res> implements $GroupCallCopyWith<$Res> {
  factory _$GroupCallCopyWith(_GroupCall value, $Res Function(_GroupCall) _then) = __$GroupCallCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String createdBy, DateTime scheduledTime, bool isOpen, GroupCallStatus status, String? description, int? maxParticipants, DateTime? callStartedAt, DateTime? callEndedAt
});




}
/// @nodoc
class __$GroupCallCopyWithImpl<$Res>
    implements _$GroupCallCopyWith<$Res> {
  __$GroupCallCopyWithImpl(this._self, this._then);

  final _GroupCall _self;
  final $Res Function(_GroupCall) _then;

/// Create a copy of GroupCall
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdBy = null,Object? scheduledTime = null,Object? isOpen = null,Object? status = null,Object? description = freezed,Object? maxParticipants = freezed,Object? callStartedAt = freezed,Object? callEndedAt = freezed,}) {
  return _then(_GroupCall(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,scheduledTime: null == scheduledTime ? _self.scheduledTime : scheduledTime // ignore: cast_nullable_to_non_nullable
as DateTime,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GroupCallStatus,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,maxParticipants: freezed == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int?,callStartedAt: freezed == callStartedAt ? _self.callStartedAt : callStartedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,callEndedAt: freezed == callEndedAt ? _self.callEndedAt : callEndedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
