// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'download_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DownloadState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DownloadState()';
}


}

/// @nodoc
class $DownloadStateCopyWith<$Res>  {
$DownloadStateCopyWith(DownloadState _, $Res Function(DownloadState) __);
}


/// Adds pattern-matching-related methods to [DownloadState].
extension DownloadStatePatterns on DownloadState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DownloadStateNotDownloaded value)?  notDownloaded,TResult Function( DownloadStateDownloading value)?  downloading,TResult Function( DownloadStateDownloaded value)?  downloaded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DownloadStateNotDownloaded() when notDownloaded != null:
return notDownloaded(_that);case DownloadStateDownloading() when downloading != null:
return downloading(_that);case DownloadStateDownloaded() when downloaded != null:
return downloaded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DownloadStateNotDownloaded value)  notDownloaded,required TResult Function( DownloadStateDownloading value)  downloading,required TResult Function( DownloadStateDownloaded value)  downloaded,}){
final _that = this;
switch (_that) {
case DownloadStateNotDownloaded():
return notDownloaded(_that);case DownloadStateDownloading():
return downloading(_that);case DownloadStateDownloaded():
return downloaded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DownloadStateNotDownloaded value)?  notDownloaded,TResult? Function( DownloadStateDownloading value)?  downloading,TResult? Function( DownloadStateDownloaded value)?  downloaded,}){
final _that = this;
switch (_that) {
case DownloadStateNotDownloaded() when notDownloaded != null:
return notDownloaded(_that);case DownloadStateDownloading() when downloading != null:
return downloading(_that);case DownloadStateDownloaded() when downloaded != null:
return downloaded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  notDownloaded,TResult Function( double progress)?  downloading,TResult Function( String localPath)?  downloaded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DownloadStateNotDownloaded() when notDownloaded != null:
return notDownloaded();case DownloadStateDownloading() when downloading != null:
return downloading(_that.progress);case DownloadStateDownloaded() when downloaded != null:
return downloaded(_that.localPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  notDownloaded,required TResult Function( double progress)  downloading,required TResult Function( String localPath)  downloaded,}) {final _that = this;
switch (_that) {
case DownloadStateNotDownloaded():
return notDownloaded();case DownloadStateDownloading():
return downloading(_that.progress);case DownloadStateDownloaded():
return downloaded(_that.localPath);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  notDownloaded,TResult? Function( double progress)?  downloading,TResult? Function( String localPath)?  downloaded,}) {final _that = this;
switch (_that) {
case DownloadStateNotDownloaded() when notDownloaded != null:
return notDownloaded();case DownloadStateDownloading() when downloading != null:
return downloading(_that.progress);case DownloadStateDownloaded() when downloaded != null:
return downloaded(_that.localPath);case _:
  return null;

}
}

}

/// @nodoc


class DownloadStateNotDownloaded implements DownloadState {
  const DownloadStateNotDownloaded();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadStateNotDownloaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'DownloadState.notDownloaded()';
}


}




/// @nodoc


class DownloadStateDownloading implements DownloadState {
  const DownloadStateDownloading(this.progress);
  

 final  double progress;

/// Create a copy of DownloadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DownloadStateDownloadingCopyWith<DownloadStateDownloading> get copyWith => _$DownloadStateDownloadingCopyWithImpl<DownloadStateDownloading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadStateDownloading&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode => Object.hash(runtimeType,progress);

@override
String toString() {
  return 'DownloadState.downloading(progress: $progress)';
}


}

/// @nodoc
abstract mixin class $DownloadStateDownloadingCopyWith<$Res> implements $DownloadStateCopyWith<$Res> {
  factory $DownloadStateDownloadingCopyWith(DownloadStateDownloading value, $Res Function(DownloadStateDownloading) _then) = _$DownloadStateDownloadingCopyWithImpl;
@useResult
$Res call({
 double progress
});




}
/// @nodoc
class _$DownloadStateDownloadingCopyWithImpl<$Res>
    implements $DownloadStateDownloadingCopyWith<$Res> {
  _$DownloadStateDownloadingCopyWithImpl(this._self, this._then);

  final DownloadStateDownloading _self;
  final $Res Function(DownloadStateDownloading) _then;

/// Create a copy of DownloadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? progress = null,}) {
  return _then(DownloadStateDownloading(
null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class DownloadStateDownloaded implements DownloadState {
  const DownloadStateDownloaded(this.localPath);
  

 final  String localPath;

/// Create a copy of DownloadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DownloadStateDownloadedCopyWith<DownloadStateDownloaded> get copyWith => _$DownloadStateDownloadedCopyWithImpl<DownloadStateDownloaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadStateDownloaded&&(identical(other.localPath, localPath) || other.localPath == localPath));
}


@override
int get hashCode => Object.hash(runtimeType,localPath);

@override
String toString() {
  return 'DownloadState.downloaded(localPath: $localPath)';
}


}

/// @nodoc
abstract mixin class $DownloadStateDownloadedCopyWith<$Res> implements $DownloadStateCopyWith<$Res> {
  factory $DownloadStateDownloadedCopyWith(DownloadStateDownloaded value, $Res Function(DownloadStateDownloaded) _then) = _$DownloadStateDownloadedCopyWithImpl;
@useResult
$Res call({
 String localPath
});




}
/// @nodoc
class _$DownloadStateDownloadedCopyWithImpl<$Res>
    implements $DownloadStateDownloadedCopyWith<$Res> {
  _$DownloadStateDownloadedCopyWithImpl(this._self, this._then);

  final DownloadStateDownloaded _self;
  final $Res Function(DownloadStateDownloaded) _then;

/// Create a copy of DownloadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? localPath = null,}) {
  return _then(DownloadStateDownloaded(
null == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
