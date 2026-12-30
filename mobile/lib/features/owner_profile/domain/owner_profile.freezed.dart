// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'owner_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OwnerProfile {

 String get displayName; String get city; LocationPrecision get precision; String get identityStatus; String? get photoUrl;
/// Create a copy of OwnerProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OwnerProfileCopyWith<OwnerProfile> get copyWith => _$OwnerProfileCopyWithImpl<OwnerProfile>(this as OwnerProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OwnerProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnerProfile&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.precision, _this.precision) || other.precision == _this.precision)&&(identical(other.identityStatus, _this.identityStatus) || other.identityStatus == _this.identityStatus)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl));
}


@override
int get hashCode {
  final _this = this as OwnerProfile;
  return Object.hash(runtimeType,_this.displayName,_this.city,_this.precision,_this.identityStatus,_this.photoUrl);
}

@override
String toString() {
  final _this = this as OwnerProfile;
  return 'OwnerProfile(displayName: ${_this.displayName}, city: ${_this.city}, precision: ${_this.precision}, identityStatus: ${_this.identityStatus}, photoUrl: ${_this.photoUrl})';
}


}

/// @nodoc
abstract mixin class $OwnerProfileCopyWith<$Res>  {
  factory $OwnerProfileCopyWith(OwnerProfile value, $Res Function(OwnerProfile) _then) = _$OwnerProfileCopyWithImpl;
@useResult
$Res call({
 String displayName, String city, LocationPrecision precision, String identityStatus, String? photoUrl
});




}
/// @nodoc
class _$OwnerProfileCopyWithImpl<$Res>
    implements $OwnerProfileCopyWith<$Res> {
  _$OwnerProfileCopyWithImpl(this._self, this._then);

  final OwnerProfile _self;
  final $Res Function(OwnerProfile) _then;

/// Create a copy of OwnerProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = null,Object? city = null,Object? precision = null,Object? identityStatus = null,Object? photoUrl = freezed,}) {
  return _then(OwnerProfile(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,precision: null == precision ? _self.precision : precision // ignore: cast_nullable_to_non_nullable
as LocationPrecision,identityStatus: null == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OwnerProfile].
extension OwnerProfilePatterns on OwnerProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OwnerProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OwnerProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OwnerProfile value)  $default,){
final _that = this;
switch (_that) {
case _OwnerProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OwnerProfile value)?  $default,){
final _that = this;
switch (_that) {
case _OwnerProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String displayName,  String city,  LocationPrecision precision,  String identityStatus,  String? photoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OwnerProfile() when $default != null:
return $default(_that.displayName,_that.city,_that.precision,_that.identityStatus,_that.photoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String displayName,  String city,  LocationPrecision precision,  String identityStatus,  String? photoUrl)  $default,) {final _that = this;
switch (_that) {
case _OwnerProfile():
return $default(_that.displayName,_that.city,_that.precision,_that.identityStatus,_that.photoUrl);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String displayName,  String city,  LocationPrecision precision,  String identityStatus,  String? photoUrl)?  $default,) {final _that = this;
switch (_that) {
case _OwnerProfile() when $default != null:
return $default(_that.displayName,_that.city,_that.precision,_that.identityStatus,_that.photoUrl);case _:
  return null;

}
}

}

/// @nodoc


class _OwnerProfile implements OwnerProfile {
  const _OwnerProfile({required this.displayName, required this.city, this.precision = LocationPrecision.city, this.identityStatus = 'not_submitted', this.photoUrl});
  

@override final  String displayName;
@override final  String city;
@override@JsonKey() final  LocationPrecision precision;
@override@JsonKey() final  String identityStatus;
@override final  String? photoUrl;

/// Create a copy of OwnerProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OwnerProfileCopyWith<_OwnerProfile> get copyWith => __$OwnerProfileCopyWithImpl<_OwnerProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OwnerProfile&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.city, city) || other.city == city)&&(identical(other.precision, precision) || other.precision == precision)&&(identical(other.identityStatus, identityStatus) || other.identityStatus == identityStatus)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,displayName,city,precision,identityStatus,photoUrl);
}

@override
String toString() {
    return 'OwnerProfile(displayName: $displayName, city: $city, precision: $precision, identityStatus: $identityStatus, photoUrl: $photoUrl)';
}


}

/// @nodoc
abstract mixin class _$OwnerProfileCopyWith<$Res> implements $OwnerProfileCopyWith<$Res> {
  factory _$OwnerProfileCopyWith(_OwnerProfile value, $Res Function(_OwnerProfile) _then) = __$OwnerProfileCopyWithImpl;
@override @useResult
$Res call({
 String displayName, String city, LocationPrecision precision, String identityStatus, String? photoUrl
});




}
/// @nodoc
class __$OwnerProfileCopyWithImpl<$Res>
    implements _$OwnerProfileCopyWith<$Res> {
  __$OwnerProfileCopyWithImpl(this._self, this._then);

  final _OwnerProfile _self;
  final $Res Function(_OwnerProfile) _then;

/// Create a copy of OwnerProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = null,Object? city = null,Object? precision = null,Object? identityStatus = null,Object? photoUrl = freezed,}) {
  return _then(_OwnerProfile(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,precision: null == precision ? _self.precision : precision // ignore: cast_nullable_to_non_nullable
as LocationPrecision,identityStatus: null == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
