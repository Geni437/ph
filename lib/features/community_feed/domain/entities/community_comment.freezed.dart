// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'community_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CommunityComment {

 String get id; String get postId; String get authorId; String get authorName; String get body; DateTime get createdAt; String? get authorAvatarUrl;
/// Create a copy of CommunityComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommunityCommentCopyWith<CommunityComment> get copyWith => _$CommunityCommentCopyWithImpl<CommunityComment>(this as CommunityComment, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommunityComment&&(identical(other.id, id) || other.id == id)&&(identical(other.postId, postId) || other.postId == postId)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.authorAvatarUrl, authorAvatarUrl) || other.authorAvatarUrl == authorAvatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,postId,authorId,authorName,body,createdAt,authorAvatarUrl);

@override
String toString() {
  return 'CommunityComment(id: $id, postId: $postId, authorId: $authorId, authorName: $authorName, body: $body, createdAt: $createdAt, authorAvatarUrl: $authorAvatarUrl)';
}


}

/// @nodoc
abstract mixin class $CommunityCommentCopyWith<$Res>  {
  factory $CommunityCommentCopyWith(CommunityComment value, $Res Function(CommunityComment) _then) = _$CommunityCommentCopyWithImpl;
@useResult
$Res call({
 String id, String postId, String authorId, String authorName, String body, DateTime createdAt, String? authorAvatarUrl
});




}
/// @nodoc
class _$CommunityCommentCopyWithImpl<$Res>
    implements $CommunityCommentCopyWith<$Res> {
  _$CommunityCommentCopyWithImpl(this._self, this._then);

  final CommunityComment _self;
  final $Res Function(CommunityComment) _then;

/// Create a copy of CommunityComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? postId = null,Object? authorId = null,Object? authorName = null,Object? body = null,Object? createdAt = null,Object? authorAvatarUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,postId: null == postId ? _self.postId : postId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,authorAvatarUrl: freezed == authorAvatarUrl ? _self.authorAvatarUrl : authorAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CommunityComment].
extension CommunityCommentPatterns on CommunityComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommunityComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommunityComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommunityComment value)  $default,){
final _that = this;
switch (_that) {
case _CommunityComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommunityComment value)?  $default,){
final _that = this;
switch (_that) {
case _CommunityComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String postId,  String authorId,  String authorName,  String body,  DateTime createdAt,  String? authorAvatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommunityComment() when $default != null:
return $default(_that.id,_that.postId,_that.authorId,_that.authorName,_that.body,_that.createdAt,_that.authorAvatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String postId,  String authorId,  String authorName,  String body,  DateTime createdAt,  String? authorAvatarUrl)  $default,) {final _that = this;
switch (_that) {
case _CommunityComment():
return $default(_that.id,_that.postId,_that.authorId,_that.authorName,_that.body,_that.createdAt,_that.authorAvatarUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String postId,  String authorId,  String authorName,  String body,  DateTime createdAt,  String? authorAvatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _CommunityComment() when $default != null:
return $default(_that.id,_that.postId,_that.authorId,_that.authorName,_that.body,_that.createdAt,_that.authorAvatarUrl);case _:
  return null;

}
}

}

/// @nodoc


class _CommunityComment implements CommunityComment {
  const _CommunityComment({required this.id, required this.postId, required this.authorId, required this.authorName, required this.body, required this.createdAt, this.authorAvatarUrl});
  

@override final  String id;
@override final  String postId;
@override final  String authorId;
@override final  String authorName;
@override final  String body;
@override final  DateTime createdAt;
@override final  String? authorAvatarUrl;

/// Create a copy of CommunityComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommunityCommentCopyWith<_CommunityComment> get copyWith => __$CommunityCommentCopyWithImpl<_CommunityComment>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommunityComment&&(identical(other.id, id) || other.id == id)&&(identical(other.postId, postId) || other.postId == postId)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.authorAvatarUrl, authorAvatarUrl) || other.authorAvatarUrl == authorAvatarUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,postId,authorId,authorName,body,createdAt,authorAvatarUrl);

@override
String toString() {
  return 'CommunityComment(id: $id, postId: $postId, authorId: $authorId, authorName: $authorName, body: $body, createdAt: $createdAt, authorAvatarUrl: $authorAvatarUrl)';
}


}

/// @nodoc
abstract mixin class _$CommunityCommentCopyWith<$Res> implements $CommunityCommentCopyWith<$Res> {
  factory _$CommunityCommentCopyWith(_CommunityComment value, $Res Function(_CommunityComment) _then) = __$CommunityCommentCopyWithImpl;
@override @useResult
$Res call({
 String id, String postId, String authorId, String authorName, String body, DateTime createdAt, String? authorAvatarUrl
});




}
/// @nodoc
class __$CommunityCommentCopyWithImpl<$Res>
    implements _$CommunityCommentCopyWith<$Res> {
  __$CommunityCommentCopyWithImpl(this._self, this._then);

  final _CommunityComment _self;
  final $Res Function(_CommunityComment) _then;

/// Create a copy of CommunityComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? postId = null,Object? authorId = null,Object? authorName = null,Object? body = null,Object? createdAt = null,Object? authorAvatarUrl = freezed,}) {
  return _then(_CommunityComment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,postId: null == postId ? _self.postId : postId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,authorAvatarUrl: freezed == authorAvatarUrl ? _self.authorAvatarUrl : authorAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
