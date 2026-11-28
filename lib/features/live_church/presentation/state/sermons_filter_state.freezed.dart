// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sermons_filter_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SermonsFilterState {

 String get searchQuery; String? get categoryId; SermonsTab get tab; SermonsSortBy get sortBy;
/// Create a copy of SermonsFilterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SermonsFilterStateCopyWith<SermonsFilterState> get copyWith => _$SermonsFilterStateCopyWithImpl<SermonsFilterState>(this as SermonsFilterState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SermonsFilterState&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy));
}


@override
int get hashCode => Object.hash(runtimeType,searchQuery,categoryId,tab,sortBy);

@override
String toString() {
  return 'SermonsFilterState(searchQuery: $searchQuery, categoryId: $categoryId, tab: $tab, sortBy: $sortBy)';
}


}

/// @nodoc
abstract mixin class $SermonsFilterStateCopyWith<$Res>  {
  factory $SermonsFilterStateCopyWith(SermonsFilterState value, $Res Function(SermonsFilterState) _then) = _$SermonsFilterStateCopyWithImpl;
@useResult
$Res call({
 String searchQuery, String? categoryId, SermonsTab tab, SermonsSortBy sortBy
});




}
/// @nodoc
class _$SermonsFilterStateCopyWithImpl<$Res>
    implements $SermonsFilterStateCopyWith<$Res> {
  _$SermonsFilterStateCopyWithImpl(this._self, this._then);

  final SermonsFilterState _self;
  final $Res Function(SermonsFilterState) _then;

/// Create a copy of SermonsFilterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? searchQuery = null,Object? categoryId = freezed,Object? tab = null,Object? sortBy = null,}) {
  return _then(_self.copyWith(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as SermonsTab,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as SermonsSortBy,
  ));
}

}


/// Adds pattern-matching-related methods to [SermonsFilterState].
extension SermonsFilterStatePatterns on SermonsFilterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SermonsFilterState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SermonsFilterState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SermonsFilterState value)  $default,){
final _that = this;
switch (_that) {
case _SermonsFilterState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SermonsFilterState value)?  $default,){
final _that = this;
switch (_that) {
case _SermonsFilterState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String searchQuery,  String? categoryId,  SermonsTab tab,  SermonsSortBy sortBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SermonsFilterState() when $default != null:
return $default(_that.searchQuery,_that.categoryId,_that.tab,_that.sortBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String searchQuery,  String? categoryId,  SermonsTab tab,  SermonsSortBy sortBy)  $default,) {final _that = this;
switch (_that) {
case _SermonsFilterState():
return $default(_that.searchQuery,_that.categoryId,_that.tab,_that.sortBy);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String searchQuery,  String? categoryId,  SermonsTab tab,  SermonsSortBy sortBy)?  $default,) {final _that = this;
switch (_that) {
case _SermonsFilterState() when $default != null:
return $default(_that.searchQuery,_that.categoryId,_that.tab,_that.sortBy);case _:
  return null;

}
}

}

/// @nodoc


class _SermonsFilterState implements SermonsFilterState {
  const _SermonsFilterState({this.searchQuery = '', this.categoryId, this.tab = SermonsTab.sermons, this.sortBy = SermonsSortBy.newest});
  

@override@JsonKey() final  String searchQuery;
@override final  String? categoryId;
@override@JsonKey() final  SermonsTab tab;
@override@JsonKey() final  SermonsSortBy sortBy;

/// Create a copy of SermonsFilterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SermonsFilterStateCopyWith<_SermonsFilterState> get copyWith => __$SermonsFilterStateCopyWithImpl<_SermonsFilterState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SermonsFilterState&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy));
}


@override
int get hashCode => Object.hash(runtimeType,searchQuery,categoryId,tab,sortBy);

@override
String toString() {
  return 'SermonsFilterState(searchQuery: $searchQuery, categoryId: $categoryId, tab: $tab, sortBy: $sortBy)';
}


}

/// @nodoc
abstract mixin class _$SermonsFilterStateCopyWith<$Res> implements $SermonsFilterStateCopyWith<$Res> {
  factory _$SermonsFilterStateCopyWith(_SermonsFilterState value, $Res Function(_SermonsFilterState) _then) = __$SermonsFilterStateCopyWithImpl;
@override @useResult
$Res call({
 String searchQuery, String? categoryId, SermonsTab tab, SermonsSortBy sortBy
});




}
/// @nodoc
class __$SermonsFilterStateCopyWithImpl<$Res>
    implements _$SermonsFilterStateCopyWith<$Res> {
  __$SermonsFilterStateCopyWithImpl(this._self, this._then);

  final _SermonsFilterState _self;
  final $Res Function(_SermonsFilterState) _then;

/// Create a copy of SermonsFilterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? searchQuery = null,Object? categoryId = freezed,Object? tab = null,Object? sortBy = null,}) {
  return _then(_SermonsFilterState(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as SermonsTab,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as SermonsSortBy,
  ));
}


}

// dart format on
