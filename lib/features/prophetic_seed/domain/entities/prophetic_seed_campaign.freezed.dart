// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prophetic_seed_campaign.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PropheticSeedCampaign {

 String get heroTitle; String get heroSubtitle; String get themeScriptureReference; String get themeScriptureText; String? get serviceDate; String? get serviceTime;
/// Create a copy of PropheticSeedCampaign
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PropheticSeedCampaignCopyWith<PropheticSeedCampaign> get copyWith => _$PropheticSeedCampaignCopyWithImpl<PropheticSeedCampaign>(this as PropheticSeedCampaign, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PropheticSeedCampaign&&(identical(other.heroTitle, heroTitle) || other.heroTitle == heroTitle)&&(identical(other.heroSubtitle, heroSubtitle) || other.heroSubtitle == heroSubtitle)&&(identical(other.themeScriptureReference, themeScriptureReference) || other.themeScriptureReference == themeScriptureReference)&&(identical(other.themeScriptureText, themeScriptureText) || other.themeScriptureText == themeScriptureText)&&(identical(other.serviceDate, serviceDate) || other.serviceDate == serviceDate)&&(identical(other.serviceTime, serviceTime) || other.serviceTime == serviceTime));
}


@override
int get hashCode => Object.hash(runtimeType,heroTitle,heroSubtitle,themeScriptureReference,themeScriptureText,serviceDate,serviceTime);

@override
String toString() {
  return 'PropheticSeedCampaign(heroTitle: $heroTitle, heroSubtitle: $heroSubtitle, themeScriptureReference: $themeScriptureReference, themeScriptureText: $themeScriptureText, serviceDate: $serviceDate, serviceTime: $serviceTime)';
}


}

/// @nodoc
abstract mixin class $PropheticSeedCampaignCopyWith<$Res>  {
  factory $PropheticSeedCampaignCopyWith(PropheticSeedCampaign value, $Res Function(PropheticSeedCampaign) _then) = _$PropheticSeedCampaignCopyWithImpl;
@useResult
$Res call({
 String heroTitle, String heroSubtitle, String themeScriptureReference, String themeScriptureText, String? serviceDate, String? serviceTime
});




}
/// @nodoc
class _$PropheticSeedCampaignCopyWithImpl<$Res>
    implements $PropheticSeedCampaignCopyWith<$Res> {
  _$PropheticSeedCampaignCopyWithImpl(this._self, this._then);

  final PropheticSeedCampaign _self;
  final $Res Function(PropheticSeedCampaign) _then;

/// Create a copy of PropheticSeedCampaign
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? heroTitle = null,Object? heroSubtitle = null,Object? themeScriptureReference = null,Object? themeScriptureText = null,Object? serviceDate = freezed,Object? serviceTime = freezed,}) {
  return _then(_self.copyWith(
heroTitle: null == heroTitle ? _self.heroTitle : heroTitle // ignore: cast_nullable_to_non_nullable
as String,heroSubtitle: null == heroSubtitle ? _self.heroSubtitle : heroSubtitle // ignore: cast_nullable_to_non_nullable
as String,themeScriptureReference: null == themeScriptureReference ? _self.themeScriptureReference : themeScriptureReference // ignore: cast_nullable_to_non_nullable
as String,themeScriptureText: null == themeScriptureText ? _self.themeScriptureText : themeScriptureText // ignore: cast_nullable_to_non_nullable
as String,serviceDate: freezed == serviceDate ? _self.serviceDate : serviceDate // ignore: cast_nullable_to_non_nullable
as String?,serviceTime: freezed == serviceTime ? _self.serviceTime : serviceTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PropheticSeedCampaign].
extension PropheticSeedCampaignPatterns on PropheticSeedCampaign {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PropheticSeedCampaign value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PropheticSeedCampaign() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PropheticSeedCampaign value)  $default,){
final _that = this;
switch (_that) {
case _PropheticSeedCampaign():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PropheticSeedCampaign value)?  $default,){
final _that = this;
switch (_that) {
case _PropheticSeedCampaign() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String heroTitle,  String heroSubtitle,  String themeScriptureReference,  String themeScriptureText,  String? serviceDate,  String? serviceTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PropheticSeedCampaign() when $default != null:
return $default(_that.heroTitle,_that.heroSubtitle,_that.themeScriptureReference,_that.themeScriptureText,_that.serviceDate,_that.serviceTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String heroTitle,  String heroSubtitle,  String themeScriptureReference,  String themeScriptureText,  String? serviceDate,  String? serviceTime)  $default,) {final _that = this;
switch (_that) {
case _PropheticSeedCampaign():
return $default(_that.heroTitle,_that.heroSubtitle,_that.themeScriptureReference,_that.themeScriptureText,_that.serviceDate,_that.serviceTime);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String heroTitle,  String heroSubtitle,  String themeScriptureReference,  String themeScriptureText,  String? serviceDate,  String? serviceTime)?  $default,) {final _that = this;
switch (_that) {
case _PropheticSeedCampaign() when $default != null:
return $default(_that.heroTitle,_that.heroSubtitle,_that.themeScriptureReference,_that.themeScriptureText,_that.serviceDate,_that.serviceTime);case _:
  return null;

}
}

}

/// @nodoc


class _PropheticSeedCampaign implements PropheticSeedCampaign {
  const _PropheticSeedCampaign({required this.heroTitle, required this.heroSubtitle, required this.themeScriptureReference, required this.themeScriptureText, this.serviceDate, this.serviceTime});
  

@override final  String heroTitle;
@override final  String heroSubtitle;
@override final  String themeScriptureReference;
@override final  String themeScriptureText;
@override final  String? serviceDate;
@override final  String? serviceTime;

/// Create a copy of PropheticSeedCampaign
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PropheticSeedCampaignCopyWith<_PropheticSeedCampaign> get copyWith => __$PropheticSeedCampaignCopyWithImpl<_PropheticSeedCampaign>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PropheticSeedCampaign&&(identical(other.heroTitle, heroTitle) || other.heroTitle == heroTitle)&&(identical(other.heroSubtitle, heroSubtitle) || other.heroSubtitle == heroSubtitle)&&(identical(other.themeScriptureReference, themeScriptureReference) || other.themeScriptureReference == themeScriptureReference)&&(identical(other.themeScriptureText, themeScriptureText) || other.themeScriptureText == themeScriptureText)&&(identical(other.serviceDate, serviceDate) || other.serviceDate == serviceDate)&&(identical(other.serviceTime, serviceTime) || other.serviceTime == serviceTime));
}


@override
int get hashCode => Object.hash(runtimeType,heroTitle,heroSubtitle,themeScriptureReference,themeScriptureText,serviceDate,serviceTime);

@override
String toString() {
  return 'PropheticSeedCampaign(heroTitle: $heroTitle, heroSubtitle: $heroSubtitle, themeScriptureReference: $themeScriptureReference, themeScriptureText: $themeScriptureText, serviceDate: $serviceDate, serviceTime: $serviceTime)';
}


}

/// @nodoc
abstract mixin class _$PropheticSeedCampaignCopyWith<$Res> implements $PropheticSeedCampaignCopyWith<$Res> {
  factory _$PropheticSeedCampaignCopyWith(_PropheticSeedCampaign value, $Res Function(_PropheticSeedCampaign) _then) = __$PropheticSeedCampaignCopyWithImpl;
@override @useResult
$Res call({
 String heroTitle, String heroSubtitle, String themeScriptureReference, String themeScriptureText, String? serviceDate, String? serviceTime
});




}
/// @nodoc
class __$PropheticSeedCampaignCopyWithImpl<$Res>
    implements _$PropheticSeedCampaignCopyWith<$Res> {
  __$PropheticSeedCampaignCopyWithImpl(this._self, this._then);

  final _PropheticSeedCampaign _self;
  final $Res Function(_PropheticSeedCampaign) _then;

/// Create a copy of PropheticSeedCampaign
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? heroTitle = null,Object? heroSubtitle = null,Object? themeScriptureReference = null,Object? themeScriptureText = null,Object? serviceDate = freezed,Object? serviceTime = freezed,}) {
  return _then(_PropheticSeedCampaign(
heroTitle: null == heroTitle ? _self.heroTitle : heroTitle // ignore: cast_nullable_to_non_nullable
as String,heroSubtitle: null == heroSubtitle ? _self.heroSubtitle : heroSubtitle // ignore: cast_nullable_to_non_nullable
as String,themeScriptureReference: null == themeScriptureReference ? _self.themeScriptureReference : themeScriptureReference // ignore: cast_nullable_to_non_nullable
as String,themeScriptureText: null == themeScriptureText ? _self.themeScriptureText : themeScriptureText // ignore: cast_nullable_to_non_nullable
as String,serviceDate: freezed == serviceDate ? _self.serviceDate : serviceDate // ignore: cast_nullable_to_non_nullable
as String?,serviceTime: freezed == serviceTime ? _self.serviceTime : serviceTime // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
