// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dream_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DreamEntry {

 String get id; String get description; DateTime get dreamDate; bool get isShared; DateTime get createdAt; String? get title; DreamMood? get mood; String? get interpretationNotes; String? get tagId; String? get tagName; String? get interpretationReply; DateTime? get repliedAt;
/// Create a copy of DreamEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DreamEntryCopyWith<DreamEntry> get copyWith => _$DreamEntryCopyWithImpl<DreamEntry>(this as DreamEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DreamEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.description, description) || other.description == description)&&(identical(other.dreamDate, dreamDate) || other.dreamDate == dreamDate)&&(identical(other.isShared, isShared) || other.isShared == isShared)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.interpretationNotes, interpretationNotes) || other.interpretationNotes == interpretationNotes)&&(identical(other.tagId, tagId) || other.tagId == tagId)&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.interpretationReply, interpretationReply) || other.interpretationReply == interpretationReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,description,dreamDate,isShared,createdAt,title,mood,interpretationNotes,tagId,tagName,interpretationReply,repliedAt);

@override
String toString() {
  return 'DreamEntry(id: $id, description: $description, dreamDate: $dreamDate, isShared: $isShared, createdAt: $createdAt, title: $title, mood: $mood, interpretationNotes: $interpretationNotes, tagId: $tagId, tagName: $tagName, interpretationReply: $interpretationReply, repliedAt: $repliedAt)';
}


}

/// @nodoc
abstract mixin class $DreamEntryCopyWith<$Res>  {
  factory $DreamEntryCopyWith(DreamEntry value, $Res Function(DreamEntry) _then) = _$DreamEntryCopyWithImpl;
@useResult
$Res call({
 String id, String description, DateTime dreamDate, bool isShared, DateTime createdAt, String? title, DreamMood? mood, String? interpretationNotes, String? tagId, String? tagName, String? interpretationReply, DateTime? repliedAt
});




}
/// @nodoc
class _$DreamEntryCopyWithImpl<$Res>
    implements $DreamEntryCopyWith<$Res> {
  _$DreamEntryCopyWithImpl(this._self, this._then);

  final DreamEntry _self;
  final $Res Function(DreamEntry) _then;

/// Create a copy of DreamEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? description = null,Object? dreamDate = null,Object? isShared = null,Object? createdAt = null,Object? title = freezed,Object? mood = freezed,Object? interpretationNotes = freezed,Object? tagId = freezed,Object? tagName = freezed,Object? interpretationReply = freezed,Object? repliedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,dreamDate: null == dreamDate ? _self.dreamDate : dreamDate // ignore: cast_nullable_to_non_nullable
as DateTime,isShared: null == isShared ? _self.isShared : isShared // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as DreamMood?,interpretationNotes: freezed == interpretationNotes ? _self.interpretationNotes : interpretationNotes // ignore: cast_nullable_to_non_nullable
as String?,tagId: freezed == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String?,tagName: freezed == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String?,interpretationReply: freezed == interpretationReply ? _self.interpretationReply : interpretationReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DreamEntry].
extension DreamEntryPatterns on DreamEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DreamEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DreamEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DreamEntry value)  $default,){
final _that = this;
switch (_that) {
case _DreamEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DreamEntry value)?  $default,){
final _that = this;
switch (_that) {
case _DreamEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String description,  DateTime dreamDate,  bool isShared,  DateTime createdAt,  String? title,  DreamMood? mood,  String? interpretationNotes,  String? tagId,  String? tagName,  String? interpretationReply,  DateTime? repliedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DreamEntry() when $default != null:
return $default(_that.id,_that.description,_that.dreamDate,_that.isShared,_that.createdAt,_that.title,_that.mood,_that.interpretationNotes,_that.tagId,_that.tagName,_that.interpretationReply,_that.repliedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String description,  DateTime dreamDate,  bool isShared,  DateTime createdAt,  String? title,  DreamMood? mood,  String? interpretationNotes,  String? tagId,  String? tagName,  String? interpretationReply,  DateTime? repliedAt)  $default,) {final _that = this;
switch (_that) {
case _DreamEntry():
return $default(_that.id,_that.description,_that.dreamDate,_that.isShared,_that.createdAt,_that.title,_that.mood,_that.interpretationNotes,_that.tagId,_that.tagName,_that.interpretationReply,_that.repliedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String description,  DateTime dreamDate,  bool isShared,  DateTime createdAt,  String? title,  DreamMood? mood,  String? interpretationNotes,  String? tagId,  String? tagName,  String? interpretationReply,  DateTime? repliedAt)?  $default,) {final _that = this;
switch (_that) {
case _DreamEntry() when $default != null:
return $default(_that.id,_that.description,_that.dreamDate,_that.isShared,_that.createdAt,_that.title,_that.mood,_that.interpretationNotes,_that.tagId,_that.tagName,_that.interpretationReply,_that.repliedAt);case _:
  return null;

}
}

}

/// @nodoc


class _DreamEntry implements DreamEntry {
  const _DreamEntry({required this.id, required this.description, required this.dreamDate, required this.isShared, required this.createdAt, this.title, this.mood, this.interpretationNotes, this.tagId, this.tagName, this.interpretationReply, this.repliedAt});
  

@override final  String id;
@override final  String description;
@override final  DateTime dreamDate;
@override final  bool isShared;
@override final  DateTime createdAt;
@override final  String? title;
@override final  DreamMood? mood;
@override final  String? interpretationNotes;
@override final  String? tagId;
@override final  String? tagName;
@override final  String? interpretationReply;
@override final  DateTime? repliedAt;

/// Create a copy of DreamEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DreamEntryCopyWith<_DreamEntry> get copyWith => __$DreamEntryCopyWithImpl<_DreamEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DreamEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.description, description) || other.description == description)&&(identical(other.dreamDate, dreamDate) || other.dreamDate == dreamDate)&&(identical(other.isShared, isShared) || other.isShared == isShared)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.interpretationNotes, interpretationNotes) || other.interpretationNotes == interpretationNotes)&&(identical(other.tagId, tagId) || other.tagId == tagId)&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.interpretationReply, interpretationReply) || other.interpretationReply == interpretationReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,description,dreamDate,isShared,createdAt,title,mood,interpretationNotes,tagId,tagName,interpretationReply,repliedAt);

@override
String toString() {
  return 'DreamEntry(id: $id, description: $description, dreamDate: $dreamDate, isShared: $isShared, createdAt: $createdAt, title: $title, mood: $mood, interpretationNotes: $interpretationNotes, tagId: $tagId, tagName: $tagName, interpretationReply: $interpretationReply, repliedAt: $repliedAt)';
}


}

/// @nodoc
abstract mixin class _$DreamEntryCopyWith<$Res> implements $DreamEntryCopyWith<$Res> {
  factory _$DreamEntryCopyWith(_DreamEntry value, $Res Function(_DreamEntry) _then) = __$DreamEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String description, DateTime dreamDate, bool isShared, DateTime createdAt, String? title, DreamMood? mood, String? interpretationNotes, String? tagId, String? tagName, String? interpretationReply, DateTime? repliedAt
});




}
/// @nodoc
class __$DreamEntryCopyWithImpl<$Res>
    implements _$DreamEntryCopyWith<$Res> {
  __$DreamEntryCopyWithImpl(this._self, this._then);

  final _DreamEntry _self;
  final $Res Function(_DreamEntry) _then;

/// Create a copy of DreamEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? description = null,Object? dreamDate = null,Object? isShared = null,Object? createdAt = null,Object? title = freezed,Object? mood = freezed,Object? interpretationNotes = freezed,Object? tagId = freezed,Object? tagName = freezed,Object? interpretationReply = freezed,Object? repliedAt = freezed,}) {
  return _then(_DreamEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,dreamDate: null == dreamDate ? _self.dreamDate : dreamDate // ignore: cast_nullable_to_non_nullable
as DateTime,isShared: null == isShared ? _self.isShared : isShared // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as DreamMood?,interpretationNotes: freezed == interpretationNotes ? _self.interpretationNotes : interpretationNotes // ignore: cast_nullable_to_non_nullable
as String?,tagId: freezed == tagId ? _self.tagId : tagId // ignore: cast_nullable_to_non_nullable
as String?,tagName: freezed == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String?,interpretationReply: freezed == interpretationReply ? _self.interpretationReply : interpretationReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
