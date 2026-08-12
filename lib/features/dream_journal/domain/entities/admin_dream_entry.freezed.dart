// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_dream_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminDreamEntry {

 String get id; String get requesterName; String get description; DateTime get dreamDate; DateTime get createdAt; String? get title; DreamMood? get mood; String? get tagName; String? get interpretationReply;
/// Create a copy of AdminDreamEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDreamEntryCopyWith<AdminDreamEntry> get copyWith => _$AdminDreamEntryCopyWithImpl<AdminDreamEntry>(this as AdminDreamEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDreamEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.requesterName, requesterName) || other.requesterName == requesterName)&&(identical(other.description, description) || other.description == description)&&(identical(other.dreamDate, dreamDate) || other.dreamDate == dreamDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.interpretationReply, interpretationReply) || other.interpretationReply == interpretationReply));
}


@override
int get hashCode => Object.hash(runtimeType,id,requesterName,description,dreamDate,createdAt,title,mood,tagName,interpretationReply);

@override
String toString() {
  return 'AdminDreamEntry(id: $id, requesterName: $requesterName, description: $description, dreamDate: $dreamDate, createdAt: $createdAt, title: $title, mood: $mood, tagName: $tagName, interpretationReply: $interpretationReply)';
}


}

/// @nodoc
abstract mixin class $AdminDreamEntryCopyWith<$Res>  {
  factory $AdminDreamEntryCopyWith(AdminDreamEntry value, $Res Function(AdminDreamEntry) _then) = _$AdminDreamEntryCopyWithImpl;
@useResult
$Res call({
 String id, String requesterName, String description, DateTime dreamDate, DateTime createdAt, String? title, DreamMood? mood, String? tagName, String? interpretationReply
});




}
/// @nodoc
class _$AdminDreamEntryCopyWithImpl<$Res>
    implements $AdminDreamEntryCopyWith<$Res> {
  _$AdminDreamEntryCopyWithImpl(this._self, this._then);

  final AdminDreamEntry _self;
  final $Res Function(AdminDreamEntry) _then;

/// Create a copy of AdminDreamEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? requesterName = null,Object? description = null,Object? dreamDate = null,Object? createdAt = null,Object? title = freezed,Object? mood = freezed,Object? tagName = freezed,Object? interpretationReply = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,requesterName: null == requesterName ? _self.requesterName : requesterName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,dreamDate: null == dreamDate ? _self.dreamDate : dreamDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as DreamMood?,tagName: freezed == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String?,interpretationReply: freezed == interpretationReply ? _self.interpretationReply : interpretationReply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminDreamEntry].
extension AdminDreamEntryPatterns on AdminDreamEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDreamEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDreamEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDreamEntry value)  $default,){
final _that = this;
switch (_that) {
case _AdminDreamEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDreamEntry value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDreamEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String requesterName,  String description,  DateTime dreamDate,  DateTime createdAt,  String? title,  DreamMood? mood,  String? tagName,  String? interpretationReply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDreamEntry() when $default != null:
return $default(_that.id,_that.requesterName,_that.description,_that.dreamDate,_that.createdAt,_that.title,_that.mood,_that.tagName,_that.interpretationReply);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String requesterName,  String description,  DateTime dreamDate,  DateTime createdAt,  String? title,  DreamMood? mood,  String? tagName,  String? interpretationReply)  $default,) {final _that = this;
switch (_that) {
case _AdminDreamEntry():
return $default(_that.id,_that.requesterName,_that.description,_that.dreamDate,_that.createdAt,_that.title,_that.mood,_that.tagName,_that.interpretationReply);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String requesterName,  String description,  DateTime dreamDate,  DateTime createdAt,  String? title,  DreamMood? mood,  String? tagName,  String? interpretationReply)?  $default,) {final _that = this;
switch (_that) {
case _AdminDreamEntry() when $default != null:
return $default(_that.id,_that.requesterName,_that.description,_that.dreamDate,_that.createdAt,_that.title,_that.mood,_that.tagName,_that.interpretationReply);case _:
  return null;

}
}

}

/// @nodoc


class _AdminDreamEntry implements AdminDreamEntry {
  const _AdminDreamEntry({required this.id, required this.requesterName, required this.description, required this.dreamDate, required this.createdAt, this.title, this.mood, this.tagName, this.interpretationReply});
  

@override final  String id;
@override final  String requesterName;
@override final  String description;
@override final  DateTime dreamDate;
@override final  DateTime createdAt;
@override final  String? title;
@override final  DreamMood? mood;
@override final  String? tagName;
@override final  String? interpretationReply;

/// Create a copy of AdminDreamEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDreamEntryCopyWith<_AdminDreamEntry> get copyWith => __$AdminDreamEntryCopyWithImpl<_AdminDreamEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDreamEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.requesterName, requesterName) || other.requesterName == requesterName)&&(identical(other.description, description) || other.description == description)&&(identical(other.dreamDate, dreamDate) || other.dreamDate == dreamDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.interpretationReply, interpretationReply) || other.interpretationReply == interpretationReply));
}


@override
int get hashCode => Object.hash(runtimeType,id,requesterName,description,dreamDate,createdAt,title,mood,tagName,interpretationReply);

@override
String toString() {
  return 'AdminDreamEntry(id: $id, requesterName: $requesterName, description: $description, dreamDate: $dreamDate, createdAt: $createdAt, title: $title, mood: $mood, tagName: $tagName, interpretationReply: $interpretationReply)';
}


}

/// @nodoc
abstract mixin class _$AdminDreamEntryCopyWith<$Res> implements $AdminDreamEntryCopyWith<$Res> {
  factory _$AdminDreamEntryCopyWith(_AdminDreamEntry value, $Res Function(_AdminDreamEntry) _then) = __$AdminDreamEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String requesterName, String description, DateTime dreamDate, DateTime createdAt, String? title, DreamMood? mood, String? tagName, String? interpretationReply
});




}
/// @nodoc
class __$AdminDreamEntryCopyWithImpl<$Res>
    implements _$AdminDreamEntryCopyWith<$Res> {
  __$AdminDreamEntryCopyWithImpl(this._self, this._then);

  final _AdminDreamEntry _self;
  final $Res Function(_AdminDreamEntry) _then;

/// Create a copy of AdminDreamEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? requesterName = null,Object? description = null,Object? dreamDate = null,Object? createdAt = null,Object? title = freezed,Object? mood = freezed,Object? tagName = freezed,Object? interpretationReply = freezed,}) {
  return _then(_AdminDreamEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,requesterName: null == requesterName ? _self.requesterName : requesterName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,dreamDate: null == dreamDate ? _self.dreamDate : dreamDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as DreamMood?,tagName: freezed == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String?,interpretationReply: freezed == interpretationReply ? _self.interpretationReply : interpretationReply // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
