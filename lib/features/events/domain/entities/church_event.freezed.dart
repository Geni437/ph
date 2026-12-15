// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'church_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChurchEvent {

 String get id; String get title; DateTime get startsAt; DateTime? get endsAt; String? get description; String? get location; String? get address; String? get mapUrl; String? get imageUrl; bool get isPublished; int get goingCount; int get guestCount;// Staff only (the admin list counts every answer).
 int get notGoingCount; int get cameCount;
/// Create a copy of ChurchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChurchEventCopyWith<ChurchEvent> get copyWith => _$ChurchEventCopyWithImpl<ChurchEvent>(this as ChurchEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChurchEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.address, address) || other.address == address)&&(identical(other.mapUrl, mapUrl) || other.mapUrl == mapUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.goingCount, goingCount) || other.goingCount == goingCount)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount)&&(identical(other.notGoingCount, notGoingCount) || other.notGoingCount == notGoingCount)&&(identical(other.cameCount, cameCount) || other.cameCount == cameCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,startsAt,endsAt,description,location,address,mapUrl,imageUrl,isPublished,goingCount,guestCount,notGoingCount,cameCount);

@override
String toString() {
  return 'ChurchEvent(id: $id, title: $title, startsAt: $startsAt, endsAt: $endsAt, description: $description, location: $location, address: $address, mapUrl: $mapUrl, imageUrl: $imageUrl, isPublished: $isPublished, goingCount: $goingCount, guestCount: $guestCount, notGoingCount: $notGoingCount, cameCount: $cameCount)';
}


}

/// @nodoc
abstract mixin class $ChurchEventCopyWith<$Res>  {
  factory $ChurchEventCopyWith(ChurchEvent value, $Res Function(ChurchEvent) _then) = _$ChurchEventCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime startsAt, DateTime? endsAt, String? description, String? location, String? address, String? mapUrl, String? imageUrl, bool isPublished, int goingCount, int guestCount, int notGoingCount, int cameCount
});




}
/// @nodoc
class _$ChurchEventCopyWithImpl<$Res>
    implements $ChurchEventCopyWith<$Res> {
  _$ChurchEventCopyWithImpl(this._self, this._then);

  final ChurchEvent _self;
  final $Res Function(ChurchEvent) _then;

/// Create a copy of ChurchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? description = freezed,Object? location = freezed,Object? address = freezed,Object? mapUrl = freezed,Object? imageUrl = freezed,Object? isPublished = null,Object? goingCount = null,Object? guestCount = null,Object? notGoingCount = null,Object? cameCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,mapUrl: freezed == mapUrl ? _self.mapUrl : mapUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,goingCount: null == goingCount ? _self.goingCount : goingCount // ignore: cast_nullable_to_non_nullable
as int,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,notGoingCount: null == notGoingCount ? _self.notGoingCount : notGoingCount // ignore: cast_nullable_to_non_nullable
as int,cameCount: null == cameCount ? _self.cameCount : cameCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ChurchEvent].
extension ChurchEventPatterns on ChurchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChurchEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChurchEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChurchEvent value)  $default,){
final _that = this;
switch (_that) {
case _ChurchEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChurchEvent value)?  $default,){
final _that = this;
switch (_that) {
case _ChurchEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt,  DateTime? endsAt,  String? description,  String? location,  String? address,  String? mapUrl,  String? imageUrl,  bool isPublished,  int goingCount,  int guestCount,  int notGoingCount,  int cameCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChurchEvent() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.description,_that.location,_that.address,_that.mapUrl,_that.imageUrl,_that.isPublished,_that.goingCount,_that.guestCount,_that.notGoingCount,_that.cameCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime startsAt,  DateTime? endsAt,  String? description,  String? location,  String? address,  String? mapUrl,  String? imageUrl,  bool isPublished,  int goingCount,  int guestCount,  int notGoingCount,  int cameCount)  $default,) {final _that = this;
switch (_that) {
case _ChurchEvent():
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.description,_that.location,_that.address,_that.mapUrl,_that.imageUrl,_that.isPublished,_that.goingCount,_that.guestCount,_that.notGoingCount,_that.cameCount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime startsAt,  DateTime? endsAt,  String? description,  String? location,  String? address,  String? mapUrl,  String? imageUrl,  bool isPublished,  int goingCount,  int guestCount,  int notGoingCount,  int cameCount)?  $default,) {final _that = this;
switch (_that) {
case _ChurchEvent() when $default != null:
return $default(_that.id,_that.title,_that.startsAt,_that.endsAt,_that.description,_that.location,_that.address,_that.mapUrl,_that.imageUrl,_that.isPublished,_that.goingCount,_that.guestCount,_that.notGoingCount,_that.cameCount);case _:
  return null;

}
}

}

/// @nodoc


class _ChurchEvent extends ChurchEvent {
  const _ChurchEvent({required this.id, required this.title, required this.startsAt, this.endsAt, this.description, this.location, this.address, this.mapUrl, this.imageUrl, this.isPublished = true, this.goingCount = 0, this.guestCount = 0, this.notGoingCount = 0, this.cameCount = 0}): super._();
  

@override final  String id;
@override final  String title;
@override final  DateTime startsAt;
@override final  DateTime? endsAt;
@override final  String? description;
@override final  String? location;
@override final  String? address;
@override final  String? mapUrl;
@override final  String? imageUrl;
@override@JsonKey() final  bool isPublished;
@override@JsonKey() final  int goingCount;
@override@JsonKey() final  int guestCount;
// Staff only (the admin list counts every answer).
@override@JsonKey() final  int notGoingCount;
@override@JsonKey() final  int cameCount;

/// Create a copy of ChurchEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChurchEventCopyWith<_ChurchEvent> get copyWith => __$ChurchEventCopyWithImpl<_ChurchEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChurchEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.address, address) || other.address == address)&&(identical(other.mapUrl, mapUrl) || other.mapUrl == mapUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.isPublished, isPublished) || other.isPublished == isPublished)&&(identical(other.goingCount, goingCount) || other.goingCount == goingCount)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount)&&(identical(other.notGoingCount, notGoingCount) || other.notGoingCount == notGoingCount)&&(identical(other.cameCount, cameCount) || other.cameCount == cameCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,startsAt,endsAt,description,location,address,mapUrl,imageUrl,isPublished,goingCount,guestCount,notGoingCount,cameCount);

@override
String toString() {
  return 'ChurchEvent(id: $id, title: $title, startsAt: $startsAt, endsAt: $endsAt, description: $description, location: $location, address: $address, mapUrl: $mapUrl, imageUrl: $imageUrl, isPublished: $isPublished, goingCount: $goingCount, guestCount: $guestCount, notGoingCount: $notGoingCount, cameCount: $cameCount)';
}


}

/// @nodoc
abstract mixin class _$ChurchEventCopyWith<$Res> implements $ChurchEventCopyWith<$Res> {
  factory _$ChurchEventCopyWith(_ChurchEvent value, $Res Function(_ChurchEvent) _then) = __$ChurchEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime startsAt, DateTime? endsAt, String? description, String? location, String? address, String? mapUrl, String? imageUrl, bool isPublished, int goingCount, int guestCount, int notGoingCount, int cameCount
});




}
/// @nodoc
class __$ChurchEventCopyWithImpl<$Res>
    implements _$ChurchEventCopyWith<$Res> {
  __$ChurchEventCopyWithImpl(this._self, this._then);

  final _ChurchEvent _self;
  final $Res Function(_ChurchEvent) _then;

/// Create a copy of ChurchEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? startsAt = null,Object? endsAt = freezed,Object? description = freezed,Object? location = freezed,Object? address = freezed,Object? mapUrl = freezed,Object? imageUrl = freezed,Object? isPublished = null,Object? goingCount = null,Object? guestCount = null,Object? notGoingCount = null,Object? cameCount = null,}) {
  return _then(_ChurchEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,mapUrl: freezed == mapUrl ? _self.mapUrl : mapUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,isPublished: null == isPublished ? _self.isPublished : isPublished // ignore: cast_nullable_to_non_nullable
as bool,goingCount: null == goingCount ? _self.goingCount : goingCount // ignore: cast_nullable_to_non_nullable
as int,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,notGoingCount: null == notGoingCount ? _self.notGoingCount : notGoingCount // ignore: cast_nullable_to_non_nullable
as int,cameCount: null == cameCount ? _self.cameCount : cameCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$MyRsvp {

 String get eventId; RsvpStatus get status; int get guestCount;
/// Create a copy of MyRsvp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyRsvpCopyWith<MyRsvp> get copyWith => _$MyRsvpCopyWithImpl<MyRsvp>(this as MyRsvp, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyRsvp&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.status, status) || other.status == status)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount));
}


@override
int get hashCode => Object.hash(runtimeType,eventId,status,guestCount);

@override
String toString() {
  return 'MyRsvp(eventId: $eventId, status: $status, guestCount: $guestCount)';
}


}

/// @nodoc
abstract mixin class $MyRsvpCopyWith<$Res>  {
  factory $MyRsvpCopyWith(MyRsvp value, $Res Function(MyRsvp) _then) = _$MyRsvpCopyWithImpl;
@useResult
$Res call({
 String eventId, RsvpStatus status, int guestCount
});




}
/// @nodoc
class _$MyRsvpCopyWithImpl<$Res>
    implements $MyRsvpCopyWith<$Res> {
  _$MyRsvpCopyWithImpl(this._self, this._then);

  final MyRsvp _self;
  final $Res Function(MyRsvp) _then;

/// Create a copy of MyRsvp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? status = null,Object? guestCount = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RsvpStatus,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MyRsvp].
extension MyRsvpPatterns on MyRsvp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyRsvp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyRsvp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyRsvp value)  $default,){
final _that = this;
switch (_that) {
case _MyRsvp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyRsvp value)?  $default,){
final _that = this;
switch (_that) {
case _MyRsvp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  RsvpStatus status,  int guestCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyRsvp() when $default != null:
return $default(_that.eventId,_that.status,_that.guestCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  RsvpStatus status,  int guestCount)  $default,) {final _that = this;
switch (_that) {
case _MyRsvp():
return $default(_that.eventId,_that.status,_that.guestCount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  RsvpStatus status,  int guestCount)?  $default,) {final _that = this;
switch (_that) {
case _MyRsvp() when $default != null:
return $default(_that.eventId,_that.status,_that.guestCount);case _:
  return null;

}
}

}

/// @nodoc


class _MyRsvp implements MyRsvp {
  const _MyRsvp({required this.eventId, required this.status, this.guestCount = 0});
  

@override final  String eventId;
@override final  RsvpStatus status;
@override@JsonKey() final  int guestCount;

/// Create a copy of MyRsvp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyRsvpCopyWith<_MyRsvp> get copyWith => __$MyRsvpCopyWithImpl<_MyRsvp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyRsvp&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.status, status) || other.status == status)&&(identical(other.guestCount, guestCount) || other.guestCount == guestCount));
}


@override
int get hashCode => Object.hash(runtimeType,eventId,status,guestCount);

@override
String toString() {
  return 'MyRsvp(eventId: $eventId, status: $status, guestCount: $guestCount)';
}


}

/// @nodoc
abstract mixin class _$MyRsvpCopyWith<$Res> implements $MyRsvpCopyWith<$Res> {
  factory _$MyRsvpCopyWith(_MyRsvp value, $Res Function(_MyRsvp) _then) = __$MyRsvpCopyWithImpl;
@override @useResult
$Res call({
 String eventId, RsvpStatus status, int guestCount
});




}
/// @nodoc
class __$MyRsvpCopyWithImpl<$Res>
    implements _$MyRsvpCopyWith<$Res> {
  __$MyRsvpCopyWithImpl(this._self, this._then);

  final _MyRsvp _self;
  final $Res Function(_MyRsvp) _then;

/// Create a copy of MyRsvp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? status = null,Object? guestCount = null,}) {
  return _then(_MyRsvp(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RsvpStatus,guestCount: null == guestCount ? _self.guestCount : guestCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
