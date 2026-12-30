// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingConsent {

 String get type; String get version;
/// Create a copy of PendingConsent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingConsentCopyWith<PendingConsent> get copyWith => _$PendingConsentCopyWithImpl<PendingConsent>(this as PendingConsent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingConsent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingConsent&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.version, _this.version) || other.version == _this.version));
}


@override
int get hashCode {
  final _this = this as PendingConsent;
  return Object.hash(runtimeType,_this.type,_this.version);
}

@override
String toString() {
  final _this = this as PendingConsent;
  return 'PendingConsent(type: ${_this.type}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $PendingConsentCopyWith<$Res>  {
  factory $PendingConsentCopyWith(PendingConsent value, $Res Function(PendingConsent) _then) = _$PendingConsentCopyWithImpl;
@useResult
$Res call({
 String type, String version
});




}
/// @nodoc
class _$PendingConsentCopyWithImpl<$Res>
    implements $PendingConsentCopyWith<$Res> {
  _$PendingConsentCopyWithImpl(this._self, this._then);

  final PendingConsent _self;
  final $Res Function(PendingConsent) _then;

/// Create a copy of PendingConsent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? version = null,}) {
  return _then(PendingConsent(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingConsent].
extension PendingConsentPatterns on PendingConsent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingConsent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingConsent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingConsent value)  $default,){
final _that = this;
switch (_that) {
case _PendingConsent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingConsent value)?  $default,){
final _that = this;
switch (_that) {
case _PendingConsent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  String version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingConsent() when $default != null:
return $default(_that.type,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  String version)  $default,) {final _that = this;
switch (_that) {
case _PendingConsent():
return $default(_that.type,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  String version)?  $default,) {final _that = this;
switch (_that) {
case _PendingConsent() when $default != null:
return $default(_that.type,_that.version);case _:
  return null;

}
}

}

/// @nodoc


class _PendingConsent implements PendingConsent {
  const _PendingConsent({required this.type, required this.version});
  

@override final  String type;
@override final  String version;

/// Create a copy of PendingConsent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingConsentCopyWith<_PendingConsent> get copyWith => __$PendingConsentCopyWithImpl<_PendingConsent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingConsent&&(identical(other.type, type) || other.type == type)&&(identical(other.version, version) || other.version == version));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,version);
}

@override
String toString() {
    return 'PendingConsent(type: $type, version: $version)';
}


}

/// @nodoc
abstract mixin class _$PendingConsentCopyWith<$Res> implements $PendingConsentCopyWith<$Res> {
  factory _$PendingConsentCopyWith(_PendingConsent value, $Res Function(_PendingConsent) _then) = __$PendingConsentCopyWithImpl;
@override @useResult
$Res call({
 String type, String version
});




}
/// @nodoc
class __$PendingConsentCopyWithImpl<$Res>
    implements _$PendingConsentCopyWith<$Res> {
  __$PendingConsentCopyWithImpl(this._self, this._then);

  final _PendingConsent _self;
  final $Res Function(_PendingConsent) _then;

/// Create a copy of PendingConsent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? version = null,}) {
  return _then(_PendingConsent(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AuthUser {

 String get id; String get email; bool get emailVerified; List<PendingConsent> get pendingConsents; OwnerProfile? get profile; PendingConsent? get healthConsent; bool get healthConsentGranted;
/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUserCopyWith<AuthUser> get copyWith => _$AuthUserCopyWithImpl<AuthUser>(this as AuthUser, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.emailVerified, _this.emailVerified) || other.emailVerified == _this.emailVerified)&&const DeepCollectionEquality().equals(other.pendingConsents, _this.pendingConsents)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.healthConsent, _this.healthConsent) || other.healthConsent == _this.healthConsent)&&(identical(other.healthConsentGranted, _this.healthConsentGranted) || other.healthConsentGranted == _this.healthConsentGranted));
}


@override
int get hashCode {
  final _this = this as AuthUser;
  return Object.hash(runtimeType,_this.id,_this.email,_this.emailVerified,const DeepCollectionEquality().hash(_this.pendingConsents),_this.profile,_this.healthConsent,_this.healthConsentGranted);
}

@override
String toString() {
  final _this = this as AuthUser;
  return 'AuthUser(id: ${_this.id}, email: ${_this.email}, emailVerified: ${_this.emailVerified}, pendingConsents: ${_this.pendingConsents}, profile: ${_this.profile}, healthConsent: ${_this.healthConsent}, healthConsentGranted: ${_this.healthConsentGranted})';
}


}

/// @nodoc
abstract mixin class $AuthUserCopyWith<$Res>  {
  factory $AuthUserCopyWith(AuthUser value, $Res Function(AuthUser) _then) = _$AuthUserCopyWithImpl;
@useResult
$Res call({
 String id, String email, bool emailVerified, List<PendingConsent> pendingConsents, OwnerProfile? profile, PendingConsent? healthConsent, bool healthConsentGranted
});


$OwnerProfileCopyWith<$Res>? get profile;$PendingConsentCopyWith<$Res>? get healthConsent;

}
/// @nodoc
class _$AuthUserCopyWithImpl<$Res>
    implements $AuthUserCopyWith<$Res> {
  _$AuthUserCopyWithImpl(this._self, this._then);

  final AuthUser _self;
  final $Res Function(AuthUser) _then;

/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? emailVerified = null,Object? pendingConsents = null,Object? profile = freezed,Object? healthConsent = freezed,Object? healthConsentGranted = null,}) {
  return _then(AuthUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,emailVerified: null == emailVerified ? _self.emailVerified : emailVerified // ignore: cast_nullable_to_non_nullable
as bool,pendingConsents: null == pendingConsents ? _self.pendingConsents : pendingConsents // ignore: cast_nullable_to_non_nullable
as List<PendingConsent>,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as OwnerProfile?,healthConsent: freezed == healthConsent ? _self.healthConsent : healthConsent // ignore: cast_nullable_to_non_nullable
as PendingConsent?,healthConsentGranted: null == healthConsentGranted ? _self.healthConsentGranted : healthConsentGranted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OwnerProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $OwnerProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingConsentCopyWith<$Res>? get healthConsent {
    if (_self.healthConsent == null) {
    return null;
  }

  return $PendingConsentCopyWith<$Res>(_self.healthConsent!, (value) {
    return _then(_self.copyWith(healthConsent: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthUser].
extension AuthUserPatterns on AuthUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthUser value)  $default,){
final _that = this;
switch (_that) {
case _AuthUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthUser value)?  $default,){
final _that = this;
switch (_that) {
case _AuthUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String email,  bool emailVerified,  List<PendingConsent> pendingConsents,  OwnerProfile? profile,  PendingConsent? healthConsent,  bool healthConsentGranted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthUser() when $default != null:
return $default(_that.id,_that.email,_that.emailVerified,_that.pendingConsents,_that.profile,_that.healthConsent,_that.healthConsentGranted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String email,  bool emailVerified,  List<PendingConsent> pendingConsents,  OwnerProfile? profile,  PendingConsent? healthConsent,  bool healthConsentGranted)  $default,) {final _that = this;
switch (_that) {
case _AuthUser():
return $default(_that.id,_that.email,_that.emailVerified,_that.pendingConsents,_that.profile,_that.healthConsent,_that.healthConsentGranted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String email,  bool emailVerified,  List<PendingConsent> pendingConsents,  OwnerProfile? profile,  PendingConsent? healthConsent,  bool healthConsentGranted)?  $default,) {final _that = this;
switch (_that) {
case _AuthUser() when $default != null:
return $default(_that.id,_that.email,_that.emailVerified,_that.pendingConsents,_that.profile,_that.healthConsent,_that.healthConsentGranted);case _:
  return null;

}
}

}

/// @nodoc


class _AuthUser implements AuthUser {
  const _AuthUser({required this.id, required this.email, required this.emailVerified,  List<PendingConsent> pendingConsents = const [], this.profile, this.healthConsent, this.healthConsentGranted = false}): _pendingConsents = pendingConsents;
  

@override final  String id;
@override final  String email;
@override final  bool emailVerified;
 final  List<PendingConsent> _pendingConsents;
@override@JsonKey() List<PendingConsent> get pendingConsents {
  if (_pendingConsents is EqualUnmodifiableListView) return _pendingConsents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingConsents);
}

@override final  OwnerProfile? profile;
@override final  PendingConsent? healthConsent;
@override@JsonKey() final  bool healthConsentGranted;

/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthUserCopyWith<_AuthUser> get copyWith => __$AuthUserCopyWithImpl<_AuthUser>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthUser&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailVerified, emailVerified) || other.emailVerified == emailVerified)&&const DeepCollectionEquality().equals(other.pendingConsents, _pendingConsents)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.healthConsent, healthConsent) || other.healthConsent == healthConsent)&&(identical(other.healthConsentGranted, healthConsentGranted) || other.healthConsentGranted == healthConsentGranted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,email,emailVerified,const DeepCollectionEquality().hash(_pendingConsents),profile,healthConsent,healthConsentGranted);
}

@override
String toString() {
    return 'AuthUser(id: $id, email: $email, emailVerified: $emailVerified, pendingConsents: $pendingConsents, profile: $profile, healthConsent: $healthConsent, healthConsentGranted: $healthConsentGranted)';
}


}

/// @nodoc
abstract mixin class _$AuthUserCopyWith<$Res> implements $AuthUserCopyWith<$Res> {
  factory _$AuthUserCopyWith(_AuthUser value, $Res Function(_AuthUser) _then) = __$AuthUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String email, bool emailVerified, List<PendingConsent> pendingConsents, OwnerProfile? profile, PendingConsent? healthConsent, bool healthConsentGranted
});


@override $OwnerProfileCopyWith<$Res>? get profile;@override $PendingConsentCopyWith<$Res>? get healthConsent;

}
/// @nodoc
class __$AuthUserCopyWithImpl<$Res>
    implements _$AuthUserCopyWith<$Res> {
  __$AuthUserCopyWithImpl(this._self, this._then);

  final _AuthUser _self;
  final $Res Function(_AuthUser) _then;

/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? emailVerified = null,Object? pendingConsents = null,Object? profile = freezed,Object? healthConsent = freezed,Object? healthConsentGranted = null,}) {
  return _then(_AuthUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,emailVerified: null == emailVerified ? _self.emailVerified : emailVerified // ignore: cast_nullable_to_non_nullable
as bool,pendingConsents: null == pendingConsents ? _self._pendingConsents : pendingConsents // ignore: cast_nullable_to_non_nullable
as List<PendingConsent>,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as OwnerProfile?,healthConsent: freezed == healthConsent ? _self.healthConsent : healthConsent // ignore: cast_nullable_to_non_nullable
as PendingConsent?,healthConsentGranted: null == healthConsentGranted ? _self.healthConsentGranted : healthConsentGranted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OwnerProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $OwnerProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}/// Create a copy of AuthUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingConsentCopyWith<$Res>? get healthConsent {
    if (_self.healthConsent == null) {
    return null;
  }

  return $PendingConsentCopyWith<$Res>(_self.healthConsent!, (value) {
    return _then(_self.copyWith(healthConsent: value));
  });
}
}

// dart format on
