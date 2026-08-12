// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sermon_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SermonProgress {

 Sermon get sermon; int get positionSeconds; DateTime get updatedAt; int? get durationSeconds;
/// Create a copy of SermonProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SermonProgressCopyWith<SermonProgress> get copyWith => _$SermonProgressCopyWithImpl<SermonProgress>(this as SermonProgress, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SermonProgress&&(identical(other.sermon, sermon) || other.sermon == sermon)&&(identical(other.positionSeconds, positionSeconds) || other.positionSeconds == positionSeconds)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,sermon,positionSeconds,updatedAt,durationSeconds);

@override
String toString() {
  return 'SermonProgress(sermon: $sermon, positionSeconds: $positionSeconds, updatedAt: $updatedAt, durationSeconds: $durationSeconds)';
}


}

/// @nodoc
abstract mixin class $SermonProgressCopyWith<$Res>  {
  factory $SermonProgressCopyWith(SermonProgress value, $Res Function(SermonProgress) _then) = _$SermonProgressCopyWithImpl;
@useResult
$Res call({
 Sermon sermon, int positionSeconds, DateTime updatedAt, int? durationSeconds
});


$SermonCopyWith<$Res> get sermon;

}
/// @nodoc
class _$SermonProgressCopyWithImpl<$Res>
    implements $SermonProgressCopyWith<$Res> {
  _$SermonProgressCopyWithImpl(this._self, this._then);

  final SermonProgress _self;
  final $Res Function(SermonProgress) _then;

/// Create a copy of SermonProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sermon = null,Object? positionSeconds = null,Object? updatedAt = null,Object? durationSeconds = freezed,}) {
  return _then(_self.copyWith(
sermon: null == sermon ? _self.sermon : sermon // ignore: cast_nullable_to_non_nullable
as Sermon,positionSeconds: null == positionSeconds ? _self.positionSeconds : positionSeconds // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of SermonProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SermonCopyWith<$Res> get sermon {
  
  return $SermonCopyWith<$Res>(_self.sermon, (value) {
    return _then(_self.copyWith(sermon: value));
  });
}
}


/// Adds pattern-matching-related methods to [SermonProgress].
extension SermonProgressPatterns on SermonProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SermonProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SermonProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SermonProgress value)  $default,){
final _that = this;
switch (_that) {
case _SermonProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SermonProgress value)?  $default,){
final _that = this;
switch (_that) {
case _SermonProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Sermon sermon,  int positionSeconds,  DateTime updatedAt,  int? durationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SermonProgress() when $default != null:
return $default(_that.sermon,_that.positionSeconds,_that.updatedAt,_that.durationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Sermon sermon,  int positionSeconds,  DateTime updatedAt,  int? durationSeconds)  $default,) {final _that = this;
switch (_that) {
case _SermonProgress():
return $default(_that.sermon,_that.positionSeconds,_that.updatedAt,_that.durationSeconds);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Sermon sermon,  int positionSeconds,  DateTime updatedAt,  int? durationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _SermonProgress() when $default != null:
return $default(_that.sermon,_that.positionSeconds,_that.updatedAt,_that.durationSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _SermonProgress implements SermonProgress {
  const _SermonProgress({required this.sermon, required this.positionSeconds, required this.updatedAt, this.durationSeconds});
  

@override final  Sermon sermon;
@override final  int positionSeconds;
@override final  DateTime updatedAt;
@override final  int? durationSeconds;

/// Create a copy of SermonProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SermonProgressCopyWith<_SermonProgress> get copyWith => __$SermonProgressCopyWithImpl<_SermonProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SermonProgress&&(identical(other.sermon, sermon) || other.sermon == sermon)&&(identical(other.positionSeconds, positionSeconds) || other.positionSeconds == positionSeconds)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,sermon,positionSeconds,updatedAt,durationSeconds);

@override
String toString() {
  return 'SermonProgress(sermon: $sermon, positionSeconds: $positionSeconds, updatedAt: $updatedAt, durationSeconds: $durationSeconds)';
}


}

/// @nodoc
abstract mixin class _$SermonProgressCopyWith<$Res> implements $SermonProgressCopyWith<$Res> {
  factory _$SermonProgressCopyWith(_SermonProgress value, $Res Function(_SermonProgress) _then) = __$SermonProgressCopyWithImpl;
@override @useResult
$Res call({
 Sermon sermon, int positionSeconds, DateTime updatedAt, int? durationSeconds
});


@override $SermonCopyWith<$Res> get sermon;

}
/// @nodoc
class __$SermonProgressCopyWithImpl<$Res>
    implements _$SermonProgressCopyWith<$Res> {
  __$SermonProgressCopyWithImpl(this._self, this._then);

  final _SermonProgress _self;
  final $Res Function(_SermonProgress) _then;

/// Create a copy of SermonProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sermon = null,Object? positionSeconds = null,Object? updatedAt = null,Object? durationSeconds = freezed,}) {
  return _then(_SermonProgress(
sermon: null == sermon ? _self.sermon : sermon // ignore: cast_nullable_to_non_nullable
as Sermon,positionSeconds: null == positionSeconds ? _self.positionSeconds : positionSeconds // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of SermonProgress
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SermonCopyWith<$Res> get sermon {
  
  return $SermonCopyWith<$Res>(_self.sermon, (value) {
    return _then(_self.copyWith(sermon: value));
  });
}
}

// dart format on
