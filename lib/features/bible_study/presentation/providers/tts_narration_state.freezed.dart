// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tts_narration_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TtsNarrationState {

 TtsPlaybackStatus get status; List<String> get segments; int get currentSegmentIndex; double get rate;
/// Create a copy of TtsNarrationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TtsNarrationStateCopyWith<TtsNarrationState> get copyWith => _$TtsNarrationStateCopyWithImpl<TtsNarrationState>(this as TtsNarrationState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TtsNarrationState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.segments, segments)&&(identical(other.currentSegmentIndex, currentSegmentIndex) || other.currentSegmentIndex == currentSegmentIndex)&&(identical(other.rate, rate) || other.rate == rate));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(segments),currentSegmentIndex,rate);

@override
String toString() {
  return 'TtsNarrationState(status: $status, segments: $segments, currentSegmentIndex: $currentSegmentIndex, rate: $rate)';
}


}

/// @nodoc
abstract mixin class $TtsNarrationStateCopyWith<$Res>  {
  factory $TtsNarrationStateCopyWith(TtsNarrationState value, $Res Function(TtsNarrationState) _then) = _$TtsNarrationStateCopyWithImpl;
@useResult
$Res call({
 TtsPlaybackStatus status, List<String> segments, int currentSegmentIndex, double rate
});




}
/// @nodoc
class _$TtsNarrationStateCopyWithImpl<$Res>
    implements $TtsNarrationStateCopyWith<$Res> {
  _$TtsNarrationStateCopyWithImpl(this._self, this._then);

  final TtsNarrationState _self;
  final $Res Function(TtsNarrationState) _then;

/// Create a copy of TtsNarrationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? segments = null,Object? currentSegmentIndex = null,Object? rate = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TtsPlaybackStatus,segments: null == segments ? _self.segments : segments // ignore: cast_nullable_to_non_nullable
as List<String>,currentSegmentIndex: null == currentSegmentIndex ? _self.currentSegmentIndex : currentSegmentIndex // ignore: cast_nullable_to_non_nullable
as int,rate: null == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TtsNarrationState].
extension TtsNarrationStatePatterns on TtsNarrationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TtsNarrationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TtsNarrationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TtsNarrationState value)  $default,){
final _that = this;
switch (_that) {
case _TtsNarrationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TtsNarrationState value)?  $default,){
final _that = this;
switch (_that) {
case _TtsNarrationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TtsPlaybackStatus status,  List<String> segments,  int currentSegmentIndex,  double rate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TtsNarrationState() when $default != null:
return $default(_that.status,_that.segments,_that.currentSegmentIndex,_that.rate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TtsPlaybackStatus status,  List<String> segments,  int currentSegmentIndex,  double rate)  $default,) {final _that = this;
switch (_that) {
case _TtsNarrationState():
return $default(_that.status,_that.segments,_that.currentSegmentIndex,_that.rate);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TtsPlaybackStatus status,  List<String> segments,  int currentSegmentIndex,  double rate)?  $default,) {final _that = this;
switch (_that) {
case _TtsNarrationState() when $default != null:
return $default(_that.status,_that.segments,_that.currentSegmentIndex,_that.rate);case _:
  return null;

}
}

}

/// @nodoc


class _TtsNarrationState implements TtsNarrationState {
  const _TtsNarrationState({this.status = TtsPlaybackStatus.idle, final  List<String> segments = const <String>[], this.currentSegmentIndex = 0, this.rate = 1}): _segments = segments;
  

@override@JsonKey() final  TtsPlaybackStatus status;
 final  List<String> _segments;
@override@JsonKey() List<String> get segments {
  if (_segments is EqualUnmodifiableListView) return _segments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_segments);
}

@override@JsonKey() final  int currentSegmentIndex;
@override@JsonKey() final  double rate;

/// Create a copy of TtsNarrationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TtsNarrationStateCopyWith<_TtsNarrationState> get copyWith => __$TtsNarrationStateCopyWithImpl<_TtsNarrationState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TtsNarrationState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._segments, _segments)&&(identical(other.currentSegmentIndex, currentSegmentIndex) || other.currentSegmentIndex == currentSegmentIndex)&&(identical(other.rate, rate) || other.rate == rate));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_segments),currentSegmentIndex,rate);

@override
String toString() {
  return 'TtsNarrationState(status: $status, segments: $segments, currentSegmentIndex: $currentSegmentIndex, rate: $rate)';
}


}

/// @nodoc
abstract mixin class _$TtsNarrationStateCopyWith<$Res> implements $TtsNarrationStateCopyWith<$Res> {
  factory _$TtsNarrationStateCopyWith(_TtsNarrationState value, $Res Function(_TtsNarrationState) _then) = __$TtsNarrationStateCopyWithImpl;
@override @useResult
$Res call({
 TtsPlaybackStatus status, List<String> segments, int currentSegmentIndex, double rate
});




}
/// @nodoc
class __$TtsNarrationStateCopyWithImpl<$Res>
    implements _$TtsNarrationStateCopyWith<$Res> {
  __$TtsNarrationStateCopyWithImpl(this._self, this._then);

  final _TtsNarrationState _self;
  final $Res Function(_TtsNarrationState) _then;

/// Create a copy of TtsNarrationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? segments = null,Object? currentSegmentIndex = null,Object? rate = null,}) {
  return _then(_TtsNarrationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TtsPlaybackStatus,segments: null == segments ? _self._segments : segments // ignore: cast_nullable_to_non_nullable
as List<String>,currentSegmentIndex: null == currentSegmentIndex ? _self.currentSegmentIndex : currentSegmentIndex // ignore: cast_nullable_to_non_nullable
as int,rate: null == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
