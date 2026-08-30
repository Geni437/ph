// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Fund {

 String get id; String get name; String? get description; String? get imageUrl; bool get isActive; int get sortOrder;/// Set only when this fund is running as a goal-tracked campaign —
/// a plain giving category otherwise. See migration `00034`.
 int? get goalAmountCents; DateTime? get campaignEndsAt;
/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FundCopyWith<Fund> get copyWith => _$FundCopyWithImpl<Fund>(this as Fund, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Fund&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.goalAmountCents, goalAmountCents) || other.goalAmountCents == goalAmountCents)&&(identical(other.campaignEndsAt, campaignEndsAt) || other.campaignEndsAt == campaignEndsAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,description,imageUrl,isActive,sortOrder,goalAmountCents,campaignEndsAt);

@override
String toString() {
  return 'Fund(id: $id, name: $name, description: $description, imageUrl: $imageUrl, isActive: $isActive, sortOrder: $sortOrder, goalAmountCents: $goalAmountCents, campaignEndsAt: $campaignEndsAt)';
}


}

/// @nodoc
abstract mixin class $FundCopyWith<$Res>  {
  factory $FundCopyWith(Fund value, $Res Function(Fund) _then) = _$FundCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, String? imageUrl, bool isActive, int sortOrder, int? goalAmountCents, DateTime? campaignEndsAt
});




}
/// @nodoc
class _$FundCopyWithImpl<$Res>
    implements $FundCopyWith<$Res> {
  _$FundCopyWithImpl(this._self, this._then);

  final Fund _self;
  final $Res Function(Fund) _then;

/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? isActive = null,Object? sortOrder = null,Object? goalAmountCents = freezed,Object? campaignEndsAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,goalAmountCents: freezed == goalAmountCents ? _self.goalAmountCents : goalAmountCents // ignore: cast_nullable_to_non_nullable
as int?,campaignEndsAt: freezed == campaignEndsAt ? _self.campaignEndsAt : campaignEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Fund].
extension FundPatterns on Fund {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Fund value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Fund() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Fund value)  $default,){
final _that = this;
switch (_that) {
case _Fund():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Fund value)?  $default,){
final _that = this;
switch (_that) {
case _Fund() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? imageUrl,  bool isActive,  int sortOrder,  int? goalAmountCents,  DateTime? campaignEndsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Fund() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.isActive,_that.sortOrder,_that.goalAmountCents,_that.campaignEndsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  String? imageUrl,  bool isActive,  int sortOrder,  int? goalAmountCents,  DateTime? campaignEndsAt)  $default,) {final _that = this;
switch (_that) {
case _Fund():
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.isActive,_that.sortOrder,_that.goalAmountCents,_that.campaignEndsAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  String? imageUrl,  bool isActive,  int sortOrder,  int? goalAmountCents,  DateTime? campaignEndsAt)?  $default,) {final _that = this;
switch (_that) {
case _Fund() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.imageUrl,_that.isActive,_that.sortOrder,_that.goalAmountCents,_that.campaignEndsAt);case _:
  return null;

}
}

}

/// @nodoc


class _Fund implements Fund {
  const _Fund({required this.id, required this.name, this.description, this.imageUrl, this.isActive = true, this.sortOrder = 0, this.goalAmountCents, this.campaignEndsAt});
  

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  String? imageUrl;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int sortOrder;
/// Set only when this fund is running as a goal-tracked campaign —
/// a plain giving category otherwise. See migration `00034`.
@override final  int? goalAmountCents;
@override final  DateTime? campaignEndsAt;

/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FundCopyWith<_Fund> get copyWith => __$FundCopyWithImpl<_Fund>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Fund&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.goalAmountCents, goalAmountCents) || other.goalAmountCents == goalAmountCents)&&(identical(other.campaignEndsAt, campaignEndsAt) || other.campaignEndsAt == campaignEndsAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,description,imageUrl,isActive,sortOrder,goalAmountCents,campaignEndsAt);

@override
String toString() {
  return 'Fund(id: $id, name: $name, description: $description, imageUrl: $imageUrl, isActive: $isActive, sortOrder: $sortOrder, goalAmountCents: $goalAmountCents, campaignEndsAt: $campaignEndsAt)';
}


}

/// @nodoc
abstract mixin class _$FundCopyWith<$Res> implements $FundCopyWith<$Res> {
  factory _$FundCopyWith(_Fund value, $Res Function(_Fund) _then) = __$FundCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, String? imageUrl, bool isActive, int sortOrder, int? goalAmountCents, DateTime? campaignEndsAt
});




}
/// @nodoc
class __$FundCopyWithImpl<$Res>
    implements _$FundCopyWith<$Res> {
  __$FundCopyWithImpl(this._self, this._then);

  final _Fund _self;
  final $Res Function(_Fund) _then;

/// Create a copy of Fund
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? imageUrl = freezed,Object? isActive = null,Object? sortOrder = null,Object? goalAmountCents = freezed,Object? campaignEndsAt = freezed,}) {
  return _then(_Fund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,goalAmountCents: freezed == goalAmountCents ? _self.goalAmountCents : goalAmountCents // ignore: cast_nullable_to_non_nullable
as int?,campaignEndsAt: freezed == campaignEndsAt ? _self.campaignEndsAt : campaignEndsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
