// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CallSessionState {

 CallConnectionStatus get status; List<int> get remoteUids; bool get isMicMuted; bool get isCameraOff; bool get isFrontCamera; bool get isSpeakerOn; String? get errorMessage;
/// Create a copy of CallSessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CallSessionStateCopyWith<CallSessionState> get copyWith => _$CallSessionStateCopyWithImpl<CallSessionState>(this as CallSessionState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CallSessionState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.remoteUids, remoteUids)&&(identical(other.isMicMuted, isMicMuted) || other.isMicMuted == isMicMuted)&&(identical(other.isCameraOff, isCameraOff) || other.isCameraOff == isCameraOff)&&(identical(other.isFrontCamera, isFrontCamera) || other.isFrontCamera == isFrontCamera)&&(identical(other.isSpeakerOn, isSpeakerOn) || other.isSpeakerOn == isSpeakerOn)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(remoteUids),isMicMuted,isCameraOff,isFrontCamera,isSpeakerOn,errorMessage);

@override
String toString() {
  return 'CallSessionState(status: $status, remoteUids: $remoteUids, isMicMuted: $isMicMuted, isCameraOff: $isCameraOff, isFrontCamera: $isFrontCamera, isSpeakerOn: $isSpeakerOn, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $CallSessionStateCopyWith<$Res>  {
  factory $CallSessionStateCopyWith(CallSessionState value, $Res Function(CallSessionState) _then) = _$CallSessionStateCopyWithImpl;
@useResult
$Res call({
 CallConnectionStatus status, List<int> remoteUids, bool isMicMuted, bool isCameraOff, bool isFrontCamera, bool isSpeakerOn, String? errorMessage
});




}
/// @nodoc
class _$CallSessionStateCopyWithImpl<$Res>
    implements $CallSessionStateCopyWith<$Res> {
  _$CallSessionStateCopyWithImpl(this._self, this._then);

  final CallSessionState _self;
  final $Res Function(CallSessionState) _then;

/// Create a copy of CallSessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? remoteUids = null,Object? isMicMuted = null,Object? isCameraOff = null,Object? isFrontCamera = null,Object? isSpeakerOn = null,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CallConnectionStatus,remoteUids: null == remoteUids ? _self.remoteUids : remoteUids // ignore: cast_nullable_to_non_nullable
as List<int>,isMicMuted: null == isMicMuted ? _self.isMicMuted : isMicMuted // ignore: cast_nullable_to_non_nullable
as bool,isCameraOff: null == isCameraOff ? _self.isCameraOff : isCameraOff // ignore: cast_nullable_to_non_nullable
as bool,isFrontCamera: null == isFrontCamera ? _self.isFrontCamera : isFrontCamera // ignore: cast_nullable_to_non_nullable
as bool,isSpeakerOn: null == isSpeakerOn ? _self.isSpeakerOn : isSpeakerOn // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CallSessionState].
extension CallSessionStatePatterns on CallSessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CallSessionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CallSessionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CallSessionState value)  $default,){
final _that = this;
switch (_that) {
case _CallSessionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CallSessionState value)?  $default,){
final _that = this;
switch (_that) {
case _CallSessionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CallConnectionStatus status,  List<int> remoteUids,  bool isMicMuted,  bool isCameraOff,  bool isFrontCamera,  bool isSpeakerOn,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CallSessionState() when $default != null:
return $default(_that.status,_that.remoteUids,_that.isMicMuted,_that.isCameraOff,_that.isFrontCamera,_that.isSpeakerOn,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CallConnectionStatus status,  List<int> remoteUids,  bool isMicMuted,  bool isCameraOff,  bool isFrontCamera,  bool isSpeakerOn,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _CallSessionState():
return $default(_that.status,_that.remoteUids,_that.isMicMuted,_that.isCameraOff,_that.isFrontCamera,_that.isSpeakerOn,_that.errorMessage);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CallConnectionStatus status,  List<int> remoteUids,  bool isMicMuted,  bool isCameraOff,  bool isFrontCamera,  bool isSpeakerOn,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _CallSessionState() when $default != null:
return $default(_that.status,_that.remoteUids,_that.isMicMuted,_that.isCameraOff,_that.isFrontCamera,_that.isSpeakerOn,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _CallSessionState implements CallSessionState {
  const _CallSessionState({this.status = CallConnectionStatus.idle, final  List<int> remoteUids = const <int>[], this.isMicMuted = false, this.isCameraOff = false, this.isFrontCamera = true, this.isSpeakerOn = true, this.errorMessage}): _remoteUids = remoteUids;
  

@override@JsonKey() final  CallConnectionStatus status;
 final  List<int> _remoteUids;
@override@JsonKey() List<int> get remoteUids {
  if (_remoteUids is EqualUnmodifiableListView) return _remoteUids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_remoteUids);
}

@override@JsonKey() final  bool isMicMuted;
@override@JsonKey() final  bool isCameraOff;
@override@JsonKey() final  bool isFrontCamera;
@override@JsonKey() final  bool isSpeakerOn;
@override final  String? errorMessage;

/// Create a copy of CallSessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CallSessionStateCopyWith<_CallSessionState> get copyWith => __$CallSessionStateCopyWithImpl<_CallSessionState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CallSessionState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._remoteUids, _remoteUids)&&(identical(other.isMicMuted, isMicMuted) || other.isMicMuted == isMicMuted)&&(identical(other.isCameraOff, isCameraOff) || other.isCameraOff == isCameraOff)&&(identical(other.isFrontCamera, isFrontCamera) || other.isFrontCamera == isFrontCamera)&&(identical(other.isSpeakerOn, isSpeakerOn) || other.isSpeakerOn == isSpeakerOn)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_remoteUids),isMicMuted,isCameraOff,isFrontCamera,isSpeakerOn,errorMessage);

@override
String toString() {
  return 'CallSessionState(status: $status, remoteUids: $remoteUids, isMicMuted: $isMicMuted, isCameraOff: $isCameraOff, isFrontCamera: $isFrontCamera, isSpeakerOn: $isSpeakerOn, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$CallSessionStateCopyWith<$Res> implements $CallSessionStateCopyWith<$Res> {
  factory _$CallSessionStateCopyWith(_CallSessionState value, $Res Function(_CallSessionState) _then) = __$CallSessionStateCopyWithImpl;
@override @useResult
$Res call({
 CallConnectionStatus status, List<int> remoteUids, bool isMicMuted, bool isCameraOff, bool isFrontCamera, bool isSpeakerOn, String? errorMessage
});




}
/// @nodoc
class __$CallSessionStateCopyWithImpl<$Res>
    implements _$CallSessionStateCopyWith<$Res> {
  __$CallSessionStateCopyWithImpl(this._self, this._then);

  final _CallSessionState _self;
  final $Res Function(_CallSessionState) _then;

/// Create a copy of CallSessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? remoteUids = null,Object? isMicMuted = null,Object? isCameraOff = null,Object? isFrontCamera = null,Object? isSpeakerOn = null,Object? errorMessage = freezed,}) {
  return _then(_CallSessionState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CallConnectionStatus,remoteUids: null == remoteUids ? _self._remoteUids : remoteUids // ignore: cast_nullable_to_non_nullable
as List<int>,isMicMuted: null == isMicMuted ? _self.isMicMuted : isMicMuted // ignore: cast_nullable_to_non_nullable
as bool,isCameraOff: null == isCameraOff ? _self.isCameraOff : isCameraOff // ignore: cast_nullable_to_non_nullable
as bool,isFrontCamera: null == isFrontCamera ? _self.isFrontCamera : isFrontCamera // ignore: cast_nullable_to_non_nullable
as bool,isSpeakerOn: null == isSpeakerOn ? _self.isSpeakerOn : isSpeakerOn // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
