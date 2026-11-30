// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveChatMessage {

 String get id; String get segmentId; String get userId; String get authorName; String get body; DateTime get createdAt;
/// Create a copy of LiveChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveChatMessageCopyWith<LiveChatMessage> get copyWith => _$LiveChatMessageCopyWithImpl<LiveChatMessage>(this as LiveChatMessage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.segmentId, segmentId) || other.segmentId == segmentId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,segmentId,userId,authorName,body,createdAt);

@override
String toString() {
  return 'LiveChatMessage(id: $id, segmentId: $segmentId, userId: $userId, authorName: $authorName, body: $body, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $LiveChatMessageCopyWith<$Res>  {
  factory $LiveChatMessageCopyWith(LiveChatMessage value, $Res Function(LiveChatMessage) _then) = _$LiveChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, String segmentId, String userId, String authorName, String body, DateTime createdAt
});




}
/// @nodoc
class _$LiveChatMessageCopyWithImpl<$Res>
    implements $LiveChatMessageCopyWith<$Res> {
  _$LiveChatMessageCopyWithImpl(this._self, this._then);

  final LiveChatMessage _self;
  final $Res Function(LiveChatMessage) _then;

/// Create a copy of LiveChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? segmentId = null,Object? userId = null,Object? authorName = null,Object? body = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,segmentId: null == segmentId ? _self.segmentId : segmentId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveChatMessage].
extension LiveChatMessagePatterns on LiveChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _LiveChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _LiveChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String segmentId,  String userId,  String authorName,  String body,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveChatMessage() when $default != null:
return $default(_that.id,_that.segmentId,_that.userId,_that.authorName,_that.body,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String segmentId,  String userId,  String authorName,  String body,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _LiveChatMessage():
return $default(_that.id,_that.segmentId,_that.userId,_that.authorName,_that.body,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String segmentId,  String userId,  String authorName,  String body,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _LiveChatMessage() when $default != null:
return $default(_that.id,_that.segmentId,_that.userId,_that.authorName,_that.body,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _LiveChatMessage implements LiveChatMessage {
  const _LiveChatMessage({required this.id, required this.segmentId, required this.userId, required this.authorName, required this.body, required this.createdAt});
  

@override final  String id;
@override final  String segmentId;
@override final  String userId;
@override final  String authorName;
@override final  String body;
@override final  DateTime createdAt;

/// Create a copy of LiveChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveChatMessageCopyWith<_LiveChatMessage> get copyWith => __$LiveChatMessageCopyWithImpl<_LiveChatMessage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.segmentId, segmentId) || other.segmentId == segmentId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,segmentId,userId,authorName,body,createdAt);

@override
String toString() {
  return 'LiveChatMessage(id: $id, segmentId: $segmentId, userId: $userId, authorName: $authorName, body: $body, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$LiveChatMessageCopyWith<$Res> implements $LiveChatMessageCopyWith<$Res> {
  factory _$LiveChatMessageCopyWith(_LiveChatMessage value, $Res Function(_LiveChatMessage) _then) = __$LiveChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String segmentId, String userId, String authorName, String body, DateTime createdAt
});




}
/// @nodoc
class __$LiveChatMessageCopyWithImpl<$Res>
    implements _$LiveChatMessageCopyWith<$Res> {
  __$LiveChatMessageCopyWithImpl(this._self, this._then);

  final _LiveChatMessage _self;
  final $Res Function(_LiveChatMessage) _then;

/// Create a copy of LiveChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? segmentId = null,Object? userId = null,Object? authorName = null,Object? body = null,Object? createdAt = null,}) {
  return _then(_LiveChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,segmentId: null == segmentId ? _self.segmentId : segmentId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
