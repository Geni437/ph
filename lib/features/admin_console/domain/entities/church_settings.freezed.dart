// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'church_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChurchSettings {

 String get id; String get churchName; String? get address; String? get phone; String? get email; String? get websiteUrl; String? get facebookUrl; String? get instagramUrl; String? get youtubeUrl; String? get aboutText; String? get logoUrl;
/// Create a copy of ChurchSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChurchSettingsCopyWith<ChurchSettings> get copyWith => _$ChurchSettingsCopyWithImpl<ChurchSettings>(this as ChurchSettings, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChurchSettings&&(identical(other.id, id) || other.id == id)&&(identical(other.churchName, churchName) || other.churchName == churchName)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.websiteUrl, websiteUrl) || other.websiteUrl == websiteUrl)&&(identical(other.facebookUrl, facebookUrl) || other.facebookUrl == facebookUrl)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.youtubeUrl, youtubeUrl) || other.youtubeUrl == youtubeUrl)&&(identical(other.aboutText, aboutText) || other.aboutText == aboutText)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,churchName,address,phone,email,websiteUrl,facebookUrl,instagramUrl,youtubeUrl,aboutText,logoUrl);

@override
String toString() {
  return 'ChurchSettings(id: $id, churchName: $churchName, address: $address, phone: $phone, email: $email, websiteUrl: $websiteUrl, facebookUrl: $facebookUrl, instagramUrl: $instagramUrl, youtubeUrl: $youtubeUrl, aboutText: $aboutText, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class $ChurchSettingsCopyWith<$Res>  {
  factory $ChurchSettingsCopyWith(ChurchSettings value, $Res Function(ChurchSettings) _then) = _$ChurchSettingsCopyWithImpl;
@useResult
$Res call({
 String id, String churchName, String? address, String? phone, String? email, String? websiteUrl, String? facebookUrl, String? instagramUrl, String? youtubeUrl, String? aboutText, String? logoUrl
});




}
/// @nodoc
class _$ChurchSettingsCopyWithImpl<$Res>
    implements $ChurchSettingsCopyWith<$Res> {
  _$ChurchSettingsCopyWithImpl(this._self, this._then);

  final ChurchSettings _self;
  final $Res Function(ChurchSettings) _then;

/// Create a copy of ChurchSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? churchName = null,Object? address = freezed,Object? phone = freezed,Object? email = freezed,Object? websiteUrl = freezed,Object? facebookUrl = freezed,Object? instagramUrl = freezed,Object? youtubeUrl = freezed,Object? aboutText = freezed,Object? logoUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,churchName: null == churchName ? _self.churchName : churchName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,websiteUrl: freezed == websiteUrl ? _self.websiteUrl : websiteUrl // ignore: cast_nullable_to_non_nullable
as String?,facebookUrl: freezed == facebookUrl ? _self.facebookUrl : facebookUrl // ignore: cast_nullable_to_non_nullable
as String?,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,youtubeUrl: freezed == youtubeUrl ? _self.youtubeUrl : youtubeUrl // ignore: cast_nullable_to_non_nullable
as String?,aboutText: freezed == aboutText ? _self.aboutText : aboutText // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChurchSettings].
extension ChurchSettingsPatterns on ChurchSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChurchSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChurchSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChurchSettings value)  $default,){
final _that = this;
switch (_that) {
case _ChurchSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChurchSettings value)?  $default,){
final _that = this;
switch (_that) {
case _ChurchSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String churchName,  String? address,  String? phone,  String? email,  String? websiteUrl,  String? facebookUrl,  String? instagramUrl,  String? youtubeUrl,  String? aboutText,  String? logoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChurchSettings() when $default != null:
return $default(_that.id,_that.churchName,_that.address,_that.phone,_that.email,_that.websiteUrl,_that.facebookUrl,_that.instagramUrl,_that.youtubeUrl,_that.aboutText,_that.logoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String churchName,  String? address,  String? phone,  String? email,  String? websiteUrl,  String? facebookUrl,  String? instagramUrl,  String? youtubeUrl,  String? aboutText,  String? logoUrl)  $default,) {final _that = this;
switch (_that) {
case _ChurchSettings():
return $default(_that.id,_that.churchName,_that.address,_that.phone,_that.email,_that.websiteUrl,_that.facebookUrl,_that.instagramUrl,_that.youtubeUrl,_that.aboutText,_that.logoUrl);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String churchName,  String? address,  String? phone,  String? email,  String? websiteUrl,  String? facebookUrl,  String? instagramUrl,  String? youtubeUrl,  String? aboutText,  String? logoUrl)?  $default,) {final _that = this;
switch (_that) {
case _ChurchSettings() when $default != null:
return $default(_that.id,_that.churchName,_that.address,_that.phone,_that.email,_that.websiteUrl,_that.facebookUrl,_that.instagramUrl,_that.youtubeUrl,_that.aboutText,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc


class _ChurchSettings implements ChurchSettings {
  const _ChurchSettings({required this.id, required this.churchName, this.address, this.phone, this.email, this.websiteUrl, this.facebookUrl, this.instagramUrl, this.youtubeUrl, this.aboutText, this.logoUrl});
  

@override final  String id;
@override final  String churchName;
@override final  String? address;
@override final  String? phone;
@override final  String? email;
@override final  String? websiteUrl;
@override final  String? facebookUrl;
@override final  String? instagramUrl;
@override final  String? youtubeUrl;
@override final  String? aboutText;
@override final  String? logoUrl;

/// Create a copy of ChurchSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChurchSettingsCopyWith<_ChurchSettings> get copyWith => __$ChurchSettingsCopyWithImpl<_ChurchSettings>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChurchSettings&&(identical(other.id, id) || other.id == id)&&(identical(other.churchName, churchName) || other.churchName == churchName)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.websiteUrl, websiteUrl) || other.websiteUrl == websiteUrl)&&(identical(other.facebookUrl, facebookUrl) || other.facebookUrl == facebookUrl)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.youtubeUrl, youtubeUrl) || other.youtubeUrl == youtubeUrl)&&(identical(other.aboutText, aboutText) || other.aboutText == aboutText)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,churchName,address,phone,email,websiteUrl,facebookUrl,instagramUrl,youtubeUrl,aboutText,logoUrl);

@override
String toString() {
  return 'ChurchSettings(id: $id, churchName: $churchName, address: $address, phone: $phone, email: $email, websiteUrl: $websiteUrl, facebookUrl: $facebookUrl, instagramUrl: $instagramUrl, youtubeUrl: $youtubeUrl, aboutText: $aboutText, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$ChurchSettingsCopyWith<$Res> implements $ChurchSettingsCopyWith<$Res> {
  factory _$ChurchSettingsCopyWith(_ChurchSettings value, $Res Function(_ChurchSettings) _then) = __$ChurchSettingsCopyWithImpl;
@override @useResult
$Res call({
 String id, String churchName, String? address, String? phone, String? email, String? websiteUrl, String? facebookUrl, String? instagramUrl, String? youtubeUrl, String? aboutText, String? logoUrl
});




}
/// @nodoc
class __$ChurchSettingsCopyWithImpl<$Res>
    implements _$ChurchSettingsCopyWith<$Res> {
  __$ChurchSettingsCopyWithImpl(this._self, this._then);

  final _ChurchSettings _self;
  final $Res Function(_ChurchSettings) _then;

/// Create a copy of ChurchSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? churchName = null,Object? address = freezed,Object? phone = freezed,Object? email = freezed,Object? websiteUrl = freezed,Object? facebookUrl = freezed,Object? instagramUrl = freezed,Object? youtubeUrl = freezed,Object? aboutText = freezed,Object? logoUrl = freezed,}) {
  return _then(_ChurchSettings(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,churchName: null == churchName ? _self.churchName : churchName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,websiteUrl: freezed == websiteUrl ? _self.websiteUrl : websiteUrl // ignore: cast_nullable_to_non_nullable
as String?,facebookUrl: freezed == facebookUrl ? _self.facebookUrl : facebookUrl // ignore: cast_nullable_to_non_nullable
as String?,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,youtubeUrl: freezed == youtubeUrl ? _self.youtubeUrl : youtubeUrl // ignore: cast_nullable_to_non_nullable
as String?,aboutText: freezed == aboutText ? _self.aboutText : aboutText // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
