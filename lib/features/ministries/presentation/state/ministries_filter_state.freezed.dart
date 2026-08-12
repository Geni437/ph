// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ministries_filter_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MinistriesFilterState {

 String get searchQuery; String? get categoryId;
/// Create a copy of MinistriesFilterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MinistriesFilterStateCopyWith<MinistriesFilterState> get copyWith => _$MinistriesFilterStateCopyWithImpl<MinistriesFilterState>(this as MinistriesFilterState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MinistriesFilterState&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode => Object.hash(runtimeType,searchQuery,categoryId);

@override
String toString() {
  return 'MinistriesFilterState(searchQuery: $searchQuery, categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class $MinistriesFilterStateCopyWith<$Res>  {
  factory $MinistriesFilterStateCopyWith(MinistriesFilterState value, $Res Function(MinistriesFilterState) _then) = _$MinistriesFilterStateCopyWithImpl;
@useResult
$Res call({
 String searchQuery, String? categoryId
});




}
/// @nodoc
class _$MinistriesFilterStateCopyWithImpl<$Res>
    implements $MinistriesFilterStateCopyWith<$Res> {
  _$MinistriesFilterStateCopyWithImpl(this._self, this._then);

  final MinistriesFilterState _self;
  final $Res Function(MinistriesFilterState) _then;

/// Create a copy of MinistriesFilterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? searchQuery = null,Object? categoryId = freezed,}) {
  return _then(_self.copyWith(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MinistriesFilterState].
extension MinistriesFilterStatePatterns on MinistriesFilterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MinistriesFilterState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MinistriesFilterState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MinistriesFilterState value)  $default,){
final _that = this;
switch (_that) {
case _MinistriesFilterState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MinistriesFilterState value)?  $default,){
final _that = this;
switch (_that) {
case _MinistriesFilterState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String searchQuery,  String? categoryId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MinistriesFilterState() when $default != null:
return $default(_that.searchQuery,_that.categoryId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String searchQuery,  String? categoryId)  $default,) {final _that = this;
switch (_that) {
case _MinistriesFilterState():
return $default(_that.searchQuery,_that.categoryId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String searchQuery,  String? categoryId)?  $default,) {final _that = this;
switch (_that) {
case _MinistriesFilterState() when $default != null:
return $default(_that.searchQuery,_that.categoryId);case _:
  return null;

}
}

}

/// @nodoc


class _MinistriesFilterState implements MinistriesFilterState {
  const _MinistriesFilterState({this.searchQuery = '', this.categoryId});
  

@override@JsonKey() final  String searchQuery;
@override final  String? categoryId;

/// Create a copy of MinistriesFilterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MinistriesFilterStateCopyWith<_MinistriesFilterState> get copyWith => __$MinistriesFilterStateCopyWithImpl<_MinistriesFilterState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MinistriesFilterState&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode => Object.hash(runtimeType,searchQuery,categoryId);

@override
String toString() {
  return 'MinistriesFilterState(searchQuery: $searchQuery, categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class _$MinistriesFilterStateCopyWith<$Res> implements $MinistriesFilterStateCopyWith<$Res> {
  factory _$MinistriesFilterStateCopyWith(_MinistriesFilterState value, $Res Function(_MinistriesFilterState) _then) = __$MinistriesFilterStateCopyWithImpl;
@override @useResult
$Res call({
 String searchQuery, String? categoryId
});




}
/// @nodoc
class __$MinistriesFilterStateCopyWithImpl<$Res>
    implements _$MinistriesFilterStateCopyWith<$Res> {
  __$MinistriesFilterStateCopyWithImpl(this._self, this._then);

  final _MinistriesFilterState _self;
  final $Res Function(_MinistriesFilterState) _then;

/// Create a copy of MinistriesFilterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? searchQuery = null,Object? categoryId = freezed,}) {
  return _then(_MinistriesFilterState(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
