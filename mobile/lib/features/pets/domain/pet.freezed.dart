// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetPhoto {

 String get id; String get url; String get thumbnailUrl; String get moderationStatus;
/// Create a copy of PetPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetPhotoCopyWith<PetPhoto> get copyWith => _$PetPhotoCopyWithImpl<PetPhoto>(this as PetPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetPhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbnailUrl, _this.thumbnailUrl) || other.thumbnailUrl == _this.thumbnailUrl)&&(identical(other.moderationStatus, _this.moderationStatus) || other.moderationStatus == _this.moderationStatus));
}


@override
int get hashCode {
  final _this = this as PetPhoto;
  return Object.hash(runtimeType,_this.id,_this.url,_this.thumbnailUrl,_this.moderationStatus);
}

@override
String toString() {
  final _this = this as PetPhoto;
  return 'PetPhoto(id: ${_this.id}, url: ${_this.url}, thumbnailUrl: ${_this.thumbnailUrl}, moderationStatus: ${_this.moderationStatus})';
}


}

/// @nodoc
abstract mixin class $PetPhotoCopyWith<$Res>  {
  factory $PetPhotoCopyWith(PetPhoto value, $Res Function(PetPhoto) _then) = _$PetPhotoCopyWithImpl;
@useResult
$Res call({
 String id, String url, String thumbnailUrl, String moderationStatus
});




}
/// @nodoc
class _$PetPhotoCopyWithImpl<$Res>
    implements $PetPhotoCopyWith<$Res> {
  _$PetPhotoCopyWithImpl(this._self, this._then);

  final PetPhoto _self;
  final $Res Function(PetPhoto) _then;

/// Create a copy of PetPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? url = null,Object? thumbnailUrl = null,Object? moderationStatus = null,}) {
  return _then(PetPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: null == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String,moderationStatus: null == moderationStatus ? _self.moderationStatus : moderationStatus // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PetPhoto].
extension PetPhotoPatterns on PetPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetPhoto value)  $default,){
final _that = this;
switch (_that) {
case _PetPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _PetPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String url,  String thumbnailUrl,  String moderationStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetPhoto() when $default != null:
return $default(_that.id,_that.url,_that.thumbnailUrl,_that.moderationStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String url,  String thumbnailUrl,  String moderationStatus)  $default,) {final _that = this;
switch (_that) {
case _PetPhoto():
return $default(_that.id,_that.url,_that.thumbnailUrl,_that.moderationStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String url,  String thumbnailUrl,  String moderationStatus)?  $default,) {final _that = this;
switch (_that) {
case _PetPhoto() when $default != null:
return $default(_that.id,_that.url,_that.thumbnailUrl,_that.moderationStatus);case _:
  return null;

}
}

}

/// @nodoc


class _PetPhoto implements PetPhoto {
  const _PetPhoto({required this.id, required this.url, required this.thumbnailUrl, required this.moderationStatus});
  

@override final  String id;
@override final  String url;
@override final  String thumbnailUrl;
@override final  String moderationStatus;

/// Create a copy of PetPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetPhotoCopyWith<_PetPhoto> get copyWith => __$PetPhotoCopyWithImpl<_PetPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetPhoto&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.moderationStatus, moderationStatus) || other.moderationStatus == moderationStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,url,thumbnailUrl,moderationStatus);
}

@override
String toString() {
    return 'PetPhoto(id: $id, url: $url, thumbnailUrl: $thumbnailUrl, moderationStatus: $moderationStatus)';
}


}

/// @nodoc
abstract mixin class _$PetPhotoCopyWith<$Res> implements $PetPhotoCopyWith<$Res> {
  factory _$PetPhotoCopyWith(_PetPhoto value, $Res Function(_PetPhoto) _then) = __$PetPhotoCopyWithImpl;
@override @useResult
$Res call({
 String id, String url, String thumbnailUrl, String moderationStatus
});




}
/// @nodoc
class __$PetPhotoCopyWithImpl<$Res>
    implements _$PetPhotoCopyWith<$Res> {
  __$PetPhotoCopyWithImpl(this._self, this._then);

  final _PetPhoto _self;
  final $Res Function(_PetPhoto) _then;

/// Create a copy of PetPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? thumbnailUrl = null,Object? moderationStatus = null,}) {
  return _then(_PetPhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: null == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String,moderationStatus: null == moderationStatus ? _self.moderationStatus : moderationStatus // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PetModeSettings {

 PetMode get mode; bool get isActive; bool get shareDetails; Map<String, Object?> get details;
/// Create a copy of PetModeSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetModeSettingsCopyWith<PetModeSettings> get copyWith => _$PetModeSettingsCopyWithImpl<PetModeSettings>(this as PetModeSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetModeSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetModeSettings&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.shareDetails, _this.shareDetails) || other.shareDetails == _this.shareDetails)&&const DeepCollectionEquality().equals(other.details, _this.details));
}


@override
int get hashCode {
  final _this = this as PetModeSettings;
  return Object.hash(runtimeType,_this.mode,_this.isActive,_this.shareDetails,const DeepCollectionEquality().hash(_this.details));
}

@override
String toString() {
  final _this = this as PetModeSettings;
  return 'PetModeSettings(mode: ${_this.mode}, isActive: ${_this.isActive}, shareDetails: ${_this.shareDetails}, details: ${_this.details})';
}


}

/// @nodoc
abstract mixin class $PetModeSettingsCopyWith<$Res>  {
  factory $PetModeSettingsCopyWith(PetModeSettings value, $Res Function(PetModeSettings) _then) = _$PetModeSettingsCopyWithImpl;
@useResult
$Res call({
 PetMode mode, bool isActive, bool shareDetails, Map<String, Object?> details
});




}
/// @nodoc
class _$PetModeSettingsCopyWithImpl<$Res>
    implements $PetModeSettingsCopyWith<$Res> {
  _$PetModeSettingsCopyWithImpl(this._self, this._then);

  final PetModeSettings _self;
  final $Res Function(PetModeSettings) _then;

/// Create a copy of PetModeSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? isActive = null,Object? shareDetails = null,Object? details = null,}) {
  return _then(PetModeSettings(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,shareDetails: null == shareDetails ? _self.shareDetails : shareDetails // ignore: cast_nullable_to_non_nullable
as bool,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [PetModeSettings].
extension PetModeSettingsPatterns on PetModeSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetModeSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetModeSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetModeSettings value)  $default,){
final _that = this;
switch (_that) {
case _PetModeSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetModeSettings value)?  $default,){
final _that = this;
switch (_that) {
case _PetModeSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PetMode mode,  bool isActive,  bool shareDetails,  Map<String, Object?> details)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetModeSettings() when $default != null:
return $default(_that.mode,_that.isActive,_that.shareDetails,_that.details);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PetMode mode,  bool isActive,  bool shareDetails,  Map<String, Object?> details)  $default,) {final _that = this;
switch (_that) {
case _PetModeSettings():
return $default(_that.mode,_that.isActive,_that.shareDetails,_that.details);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PetMode mode,  bool isActive,  bool shareDetails,  Map<String, Object?> details)?  $default,) {final _that = this;
switch (_that) {
case _PetModeSettings() when $default != null:
return $default(_that.mode,_that.isActive,_that.shareDetails,_that.details);case _:
  return null;

}
}

}

/// @nodoc


class _PetModeSettings implements PetModeSettings {
  const _PetModeSettings({required this.mode, required this.isActive, this.shareDetails = false,  Map<String, Object?> details = const {}}): _details = details;
  

@override final  PetMode mode;
@override final  bool isActive;
@override@JsonKey() final  bool shareDetails;
 final  Map<String, Object?> _details;
@override@JsonKey() Map<String, Object?> get details {
  if (_details is EqualUnmodifiableMapView) return _details;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_details);
}


/// Create a copy of PetModeSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetModeSettingsCopyWith<_PetModeSettings> get copyWith => __$PetModeSettingsCopyWithImpl<_PetModeSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetModeSettings&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.shareDetails, shareDetails) || other.shareDetails == shareDetails)&&const DeepCollectionEquality().equals(other.details, _details));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,isActive,shareDetails,const DeepCollectionEquality().hash(_details));
}

@override
String toString() {
    return 'PetModeSettings(mode: $mode, isActive: $isActive, shareDetails: $shareDetails, details: $details)';
}


}

/// @nodoc
abstract mixin class _$PetModeSettingsCopyWith<$Res> implements $PetModeSettingsCopyWith<$Res> {
  factory _$PetModeSettingsCopyWith(_PetModeSettings value, $Res Function(_PetModeSettings) _then) = __$PetModeSettingsCopyWithImpl;
@override @useResult
$Res call({
 PetMode mode, bool isActive, bool shareDetails, Map<String, Object?> details
});




}
/// @nodoc
class __$PetModeSettingsCopyWithImpl<$Res>
    implements _$PetModeSettingsCopyWith<$Res> {
  __$PetModeSettingsCopyWithImpl(this._self, this._then);

  final _PetModeSettings _self;
  final $Res Function(_PetModeSettings) _then;

/// Create a copy of PetModeSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? isActive = null,Object? shareDetails = null,Object? details = null,}) {
  return _then(_PetModeSettings(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,shareDetails: null == shareDetails ? _self.shareDetails : shareDetails // ignore: cast_nullable_to_non_nullable
as bool,details: null == details ? _self._details : details // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc
mixin _$HealthRecord {

 String get id; String get type; String get name; DateTime? get recordedOn; String? get issuer; String? get notes; String get source; String get verification; bool get shared; List<RecordDocument> get documents; RecordReview? get review;
/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthRecordCopyWith<HealthRecord> get copyWith => _$HealthRecordCopyWithImpl<HealthRecord>(this as HealthRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HealthRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.recordedOn, _this.recordedOn) || other.recordedOn == _this.recordedOn)&&(identical(other.issuer, _this.issuer) || other.issuer == _this.issuer)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.verification, _this.verification) || other.verification == _this.verification)&&(identical(other.shared, _this.shared) || other.shared == _this.shared)&&const DeepCollectionEquality().equals(other.documents, _this.documents)&&(identical(other.review, _this.review) || other.review == _this.review));
}


@override
int get hashCode {
  final _this = this as HealthRecord;
  return Object.hash(runtimeType,_this.id,_this.type,_this.name,_this.recordedOn,_this.issuer,_this.notes,_this.source,_this.verification,_this.shared,const DeepCollectionEquality().hash(_this.documents),_this.review);
}

@override
String toString() {
  final _this = this as HealthRecord;
  return 'HealthRecord(id: ${_this.id}, type: ${_this.type}, name: ${_this.name}, recordedOn: ${_this.recordedOn}, issuer: ${_this.issuer}, notes: ${_this.notes}, source: ${_this.source}, verification: ${_this.verification}, shared: ${_this.shared}, documents: ${_this.documents}, review: ${_this.review})';
}


}

/// @nodoc
abstract mixin class $HealthRecordCopyWith<$Res>  {
  factory $HealthRecordCopyWith(HealthRecord value, $Res Function(HealthRecord) _then) = _$HealthRecordCopyWithImpl;
@useResult
$Res call({
 String id, String type, String name, DateTime? recordedOn, String? issuer, String? notes, String source, String verification, bool shared, List<RecordDocument> documents, RecordReview? review
});




}
/// @nodoc
class _$HealthRecordCopyWithImpl<$Res>
    implements $HealthRecordCopyWith<$Res> {
  _$HealthRecordCopyWithImpl(this._self, this._then);

  final HealthRecord _self;
  final $Res Function(HealthRecord) _then;

/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? name = null,Object? recordedOn = freezed,Object? issuer = freezed,Object? notes = freezed,Object? source = null,Object? verification = null,Object? shared = null,Object? documents = null,Object? review = freezed,}) {
  return _then(HealthRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,recordedOn: freezed == recordedOn ? _self.recordedOn : recordedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,issuer: freezed == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as String,shared: null == shared ? _self.shared : shared // ignore: cast_nullable_to_non_nullable
as bool,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<RecordDocument>,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as RecordReview?,
  ));
}

}


/// Adds pattern-matching-related methods to [HealthRecord].
extension HealthRecordPatterns on HealthRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthRecord value)  $default,){
final _that = this;
switch (_that) {
case _HealthRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthRecord value)?  $default,){
final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String name,  DateTime? recordedOn,  String? issuer,  String? notes,  String source,  String verification,  bool shared,  List<RecordDocument> documents,  RecordReview? review)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.recordedOn,_that.issuer,_that.notes,_that.source,_that.verification,_that.shared,_that.documents,_that.review);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String name,  DateTime? recordedOn,  String? issuer,  String? notes,  String source,  String verification,  bool shared,  List<RecordDocument> documents,  RecordReview? review)  $default,) {final _that = this;
switch (_that) {
case _HealthRecord():
return $default(_that.id,_that.type,_that.name,_that.recordedOn,_that.issuer,_that.notes,_that.source,_that.verification,_that.shared,_that.documents,_that.review);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String name,  DateTime? recordedOn,  String? issuer,  String? notes,  String source,  String verification,  bool shared,  List<RecordDocument> documents,  RecordReview? review)?  $default,) {final _that = this;
switch (_that) {
case _HealthRecord() when $default != null:
return $default(_that.id,_that.type,_that.name,_that.recordedOn,_that.issuer,_that.notes,_that.source,_that.verification,_that.shared,_that.documents,_that.review);case _:
  return null;

}
}

}

/// @nodoc


class _HealthRecord extends HealthRecord {
  const _HealthRecord({this.id = '', required this.type, required this.name, this.recordedOn, this.issuer, this.notes, this.source = 'owner_provided', this.verification = 'not_submitted', this.shared = false,  List<RecordDocument> documents = const [], this.review}): _documents = documents,super._();
  

@override@JsonKey() final  String id;
@override final  String type;
@override final  String name;
@override final  DateTime? recordedOn;
@override final  String? issuer;
@override final  String? notes;
@override@JsonKey() final  String source;
@override@JsonKey() final  String verification;
@override@JsonKey() final  bool shared;
 final  List<RecordDocument> _documents;
@override@JsonKey() List<RecordDocument> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

@override final  RecordReview? review;

/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthRecordCopyWith<_HealthRecord> get copyWith => __$HealthRecordCopyWithImpl<_HealthRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&(identical(other.recordedOn, recordedOn) || other.recordedOn == recordedOn)&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.source, source) || other.source == source)&&(identical(other.verification, verification) || other.verification == verification)&&(identical(other.shared, shared) || other.shared == shared)&&const DeepCollectionEquality().equals(other.documents, _documents)&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,name,recordedOn,issuer,notes,source,verification,shared,const DeepCollectionEquality().hash(_documents),review);
}

@override
String toString() {
    return 'HealthRecord(id: $id, type: $type, name: $name, recordedOn: $recordedOn, issuer: $issuer, notes: $notes, source: $source, verification: $verification, shared: $shared, documents: $documents, review: $review)';
}


}

/// @nodoc
abstract mixin class _$HealthRecordCopyWith<$Res> implements $HealthRecordCopyWith<$Res> {
  factory _$HealthRecordCopyWith(_HealthRecord value, $Res Function(_HealthRecord) _then) = __$HealthRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String name, DateTime? recordedOn, String? issuer, String? notes, String source, String verification, bool shared, List<RecordDocument> documents, RecordReview? review
});




}
/// @nodoc
class __$HealthRecordCopyWithImpl<$Res>
    implements _$HealthRecordCopyWith<$Res> {
  __$HealthRecordCopyWithImpl(this._self, this._then);

  final _HealthRecord _self;
  final $Res Function(_HealthRecord) _then;

/// Create a copy of HealthRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? name = null,Object? recordedOn = freezed,Object? issuer = freezed,Object? notes = freezed,Object? source = null,Object? verification = null,Object? shared = null,Object? documents = null,Object? review = freezed,}) {
  return _then(_HealthRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,recordedOn: freezed == recordedOn ? _self.recordedOn : recordedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,issuer: freezed == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,verification: null == verification ? _self.verification : verification // ignore: cast_nullable_to_non_nullable
as String,shared: null == shared ? _self.shared : shared // ignore: cast_nullable_to_non_nullable
as bool,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<RecordDocument>,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as RecordReview?,
  ));
}


}

/// @nodoc
mixin _$Pet {

 String get id; String get name; int? get speciesId; String? get speciesName; int? get breedId; String? get breedName; String? get sex; DateTime? get dateOfBirth; String? get ageConfidence; String? get size; String? get city; bool get hasLocation; List<String> get temperament; String? get activity; String? get bio; PetStatus get status; int get completeness; List<String> get missingFields; List<PetPhoto> get photos; List<PetModeSettings> get modes; List<HealthRecord> get healthRecords;
/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetCopyWith<Pet> get copyWith => _$PetCopyWithImpl<Pet>(this as Pet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Pet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.speciesId, _this.speciesId) || other.speciesId == _this.speciesId)&&(identical(other.speciesName, _this.speciesName) || other.speciesName == _this.speciesName)&&(identical(other.breedId, _this.breedId) || other.breedId == _this.breedId)&&(identical(other.breedName, _this.breedName) || other.breedName == _this.breedName)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.ageConfidence, _this.ageConfidence) || other.ageConfidence == _this.ageConfidence)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.hasLocation, _this.hasLocation) || other.hasLocation == _this.hasLocation)&&const DeepCollectionEquality().equals(other.temperament, _this.temperament)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.completeness, _this.completeness) || other.completeness == _this.completeness)&&const DeepCollectionEquality().equals(other.missingFields, _this.missingFields)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&const DeepCollectionEquality().equals(other.modes, _this.modes)&&const DeepCollectionEquality().equals(other.healthRecords, _this.healthRecords));
}


@override
int get hashCode {
  final _this = this as Pet;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.speciesId,_this.speciesName,_this.breedId,_this.breedName,_this.sex,_this.dateOfBirth,_this.ageConfidence,_this.size,_this.city,_this.hasLocation,const DeepCollectionEquality().hash(_this.temperament),_this.activity,_this.bio,_this.status,_this.completeness,const DeepCollectionEquality().hash(_this.missingFields),const DeepCollectionEquality().hash(_this.photos),const DeepCollectionEquality().hash(_this.modes),const DeepCollectionEquality().hash(_this.healthRecords)]);
}

@override
String toString() {
  final _this = this as Pet;
  return 'Pet(id: ${_this.id}, name: ${_this.name}, speciesId: ${_this.speciesId}, speciesName: ${_this.speciesName}, breedId: ${_this.breedId}, breedName: ${_this.breedName}, sex: ${_this.sex}, dateOfBirth: ${_this.dateOfBirth}, ageConfidence: ${_this.ageConfidence}, size: ${_this.size}, city: ${_this.city}, hasLocation: ${_this.hasLocation}, temperament: ${_this.temperament}, activity: ${_this.activity}, bio: ${_this.bio}, status: ${_this.status}, completeness: ${_this.completeness}, missingFields: ${_this.missingFields}, photos: ${_this.photos}, modes: ${_this.modes}, healthRecords: ${_this.healthRecords})';
}


}

/// @nodoc
abstract mixin class $PetCopyWith<$Res>  {
  factory $PetCopyWith(Pet value, $Res Function(Pet) _then) = _$PetCopyWithImpl;
@useResult
$Res call({
 String id, String name, int? speciesId, String? speciesName, int? breedId, String? breedName, String? sex, DateTime? dateOfBirth, String? ageConfidence, String? size, String? city, bool hasLocation, List<String> temperament, String? activity, String? bio, PetStatus status, int completeness, List<String> missingFields, List<PetPhoto> photos, List<PetModeSettings> modes, List<HealthRecord> healthRecords
});




}
/// @nodoc
class _$PetCopyWithImpl<$Res>
    implements $PetCopyWith<$Res> {
  _$PetCopyWithImpl(this._self, this._then);

  final Pet _self;
  final $Res Function(Pet) _then;

/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? speciesId = freezed,Object? speciesName = freezed,Object? breedId = freezed,Object? breedName = freezed,Object? sex = freezed,Object? dateOfBirth = freezed,Object? ageConfidence = freezed,Object? size = freezed,Object? city = freezed,Object? hasLocation = null,Object? temperament = null,Object? activity = freezed,Object? bio = freezed,Object? status = null,Object? completeness = null,Object? missingFields = null,Object? photos = null,Object? modes = null,Object? healthRecords = null,}) {
  return _then(Pet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,speciesId: freezed == speciesId ? _self.speciesId : speciesId // ignore: cast_nullable_to_non_nullable
as int?,speciesName: freezed == speciesName ? _self.speciesName : speciesName // ignore: cast_nullable_to_non_nullable
as String?,breedId: freezed == breedId ? _self.breedId : breedId // ignore: cast_nullable_to_non_nullable
as int?,breedName: freezed == breedName ? _self.breedName : breedName // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,ageConfidence: freezed == ageConfidence ? _self.ageConfidence : ageConfidence // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,hasLocation: null == hasLocation ? _self.hasLocation : hasLocation // ignore: cast_nullable_to_non_nullable
as bool,temperament: null == temperament ? _self.temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<String>,activity: freezed == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PetStatus,completeness: null == completeness ? _self.completeness : completeness // ignore: cast_nullable_to_non_nullable
as int,missingFields: null == missingFields ? _self.missingFields : missingFields // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<PetPhoto>,modes: null == modes ? _self.modes : modes // ignore: cast_nullable_to_non_nullable
as List<PetModeSettings>,healthRecords: null == healthRecords ? _self.healthRecords : healthRecords // ignore: cast_nullable_to_non_nullable
as List<HealthRecord>,
  ));
}

}


/// Adds pattern-matching-related methods to [Pet].
extension PetPatterns on Pet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pet value)  $default,){
final _that = this;
switch (_that) {
case _Pet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pet value)?  $default,){
final _that = this;
switch (_that) {
case _Pet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int? speciesId,  String? speciesName,  int? breedId,  String? breedName,  String? sex,  DateTime? dateOfBirth,  String? ageConfidence,  String? size,  String? city,  bool hasLocation,  List<String> temperament,  String? activity,  String? bio,  PetStatus status,  int completeness,  List<String> missingFields,  List<PetPhoto> photos,  List<PetModeSettings> modes,  List<HealthRecord> healthRecords)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pet() when $default != null:
return $default(_that.id,_that.name,_that.speciesId,_that.speciesName,_that.breedId,_that.breedName,_that.sex,_that.dateOfBirth,_that.ageConfidence,_that.size,_that.city,_that.hasLocation,_that.temperament,_that.activity,_that.bio,_that.status,_that.completeness,_that.missingFields,_that.photos,_that.modes,_that.healthRecords);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int? speciesId,  String? speciesName,  int? breedId,  String? breedName,  String? sex,  DateTime? dateOfBirth,  String? ageConfidence,  String? size,  String? city,  bool hasLocation,  List<String> temperament,  String? activity,  String? bio,  PetStatus status,  int completeness,  List<String> missingFields,  List<PetPhoto> photos,  List<PetModeSettings> modes,  List<HealthRecord> healthRecords)  $default,) {final _that = this;
switch (_that) {
case _Pet():
return $default(_that.id,_that.name,_that.speciesId,_that.speciesName,_that.breedId,_that.breedName,_that.sex,_that.dateOfBirth,_that.ageConfidence,_that.size,_that.city,_that.hasLocation,_that.temperament,_that.activity,_that.bio,_that.status,_that.completeness,_that.missingFields,_that.photos,_that.modes,_that.healthRecords);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int? speciesId,  String? speciesName,  int? breedId,  String? breedName,  String? sex,  DateTime? dateOfBirth,  String? ageConfidence,  String? size,  String? city,  bool hasLocation,  List<String> temperament,  String? activity,  String? bio,  PetStatus status,  int completeness,  List<String> missingFields,  List<PetPhoto> photos,  List<PetModeSettings> modes,  List<HealthRecord> healthRecords)?  $default,) {final _that = this;
switch (_that) {
case _Pet() when $default != null:
return $default(_that.id,_that.name,_that.speciesId,_that.speciesName,_that.breedId,_that.breedName,_that.sex,_that.dateOfBirth,_that.ageConfidence,_that.size,_that.city,_that.hasLocation,_that.temperament,_that.activity,_that.bio,_that.status,_that.completeness,_that.missingFields,_that.photos,_that.modes,_that.healthRecords);case _:
  return null;

}
}

}

/// @nodoc


class _Pet extends Pet {
  const _Pet({this.id = '', this.name = '', this.speciesId, this.speciesName, this.breedId, this.breedName, this.sex, this.dateOfBirth, this.ageConfidence, this.size, this.city, this.hasLocation = false,  List<String> temperament = const [], this.activity, this.bio, this.status = PetStatus.draft, this.completeness = 0,  List<String> missingFields = const [],  List<PetPhoto> photos = const [],  List<PetModeSettings> modes = const [],  List<HealthRecord> healthRecords = const []}): _temperament = temperament,_missingFields = missingFields,_photos = photos,_modes = modes,_healthRecords = healthRecords,super._();
  

@override@JsonKey() final  String id;
@override@JsonKey() final  String name;
@override final  int? speciesId;
@override final  String? speciesName;
@override final  int? breedId;
@override final  String? breedName;
@override final  String? sex;
@override final  DateTime? dateOfBirth;
@override final  String? ageConfidence;
@override final  String? size;
@override final  String? city;
@override@JsonKey() final  bool hasLocation;
 final  List<String> _temperament;
@override@JsonKey() List<String> get temperament {
  if (_temperament is EqualUnmodifiableListView) return _temperament;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_temperament);
}

@override final  String? activity;
@override final  String? bio;
@override@JsonKey() final  PetStatus status;
@override@JsonKey() final  int completeness;
 final  List<String> _missingFields;
@override@JsonKey() List<String> get missingFields {
  if (_missingFields is EqualUnmodifiableListView) return _missingFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingFields);
}

 final  List<PetPhoto> _photos;
@override@JsonKey() List<PetPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

 final  List<PetModeSettings> _modes;
@override@JsonKey() List<PetModeSettings> get modes {
  if (_modes is EqualUnmodifiableListView) return _modes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_modes);
}

 final  List<HealthRecord> _healthRecords;
@override@JsonKey() List<HealthRecord> get healthRecords {
  if (_healthRecords is EqualUnmodifiableListView) return _healthRecords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_healthRecords);
}


/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetCopyWith<_Pet> get copyWith => __$PetCopyWithImpl<_Pet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pet&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.speciesId, speciesId) || other.speciesId == speciesId)&&(identical(other.speciesName, speciesName) || other.speciesName == speciesName)&&(identical(other.breedId, breedId) || other.breedId == breedId)&&(identical(other.breedName, breedName) || other.breedName == breedName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.ageConfidence, ageConfidence) || other.ageConfidence == ageConfidence)&&(identical(other.size, size) || other.size == size)&&(identical(other.city, city) || other.city == city)&&(identical(other.hasLocation, hasLocation) || other.hasLocation == hasLocation)&&const DeepCollectionEquality().equals(other.temperament, _temperament)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.status, status) || other.status == status)&&(identical(other.completeness, completeness) || other.completeness == completeness)&&const DeepCollectionEquality().equals(other.missingFields, _missingFields)&&const DeepCollectionEquality().equals(other.photos, _photos)&&const DeepCollectionEquality().equals(other.modes, _modes)&&const DeepCollectionEquality().equals(other.healthRecords, _healthRecords));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,speciesId,speciesName,breedId,breedName,sex,dateOfBirth,ageConfidence,size,city,hasLocation,const DeepCollectionEquality().hash(_temperament),activity,bio,status,completeness,const DeepCollectionEquality().hash(_missingFields),const DeepCollectionEquality().hash(_photos),const DeepCollectionEquality().hash(_modes),const DeepCollectionEquality().hash(_healthRecords)]);
}

@override
String toString() {
    return 'Pet(id: $id, name: $name, speciesId: $speciesId, speciesName: $speciesName, breedId: $breedId, breedName: $breedName, sex: $sex, dateOfBirth: $dateOfBirth, ageConfidence: $ageConfidence, size: $size, city: $city, hasLocation: $hasLocation, temperament: $temperament, activity: $activity, bio: $bio, status: $status, completeness: $completeness, missingFields: $missingFields, photos: $photos, modes: $modes, healthRecords: $healthRecords)';
}


}

/// @nodoc
abstract mixin class _$PetCopyWith<$Res> implements $PetCopyWith<$Res> {
  factory _$PetCopyWith(_Pet value, $Res Function(_Pet) _then) = __$PetCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int? speciesId, String? speciesName, int? breedId, String? breedName, String? sex, DateTime? dateOfBirth, String? ageConfidence, String? size, String? city, bool hasLocation, List<String> temperament, String? activity, String? bio, PetStatus status, int completeness, List<String> missingFields, List<PetPhoto> photos, List<PetModeSettings> modes, List<HealthRecord> healthRecords
});




}
/// @nodoc
class __$PetCopyWithImpl<$Res>
    implements _$PetCopyWith<$Res> {
  __$PetCopyWithImpl(this._self, this._then);

  final _Pet _self;
  final $Res Function(_Pet) _then;

/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? speciesId = freezed,Object? speciesName = freezed,Object? breedId = freezed,Object? breedName = freezed,Object? sex = freezed,Object? dateOfBirth = freezed,Object? ageConfidence = freezed,Object? size = freezed,Object? city = freezed,Object? hasLocation = null,Object? temperament = null,Object? activity = freezed,Object? bio = freezed,Object? status = null,Object? completeness = null,Object? missingFields = null,Object? photos = null,Object? modes = null,Object? healthRecords = null,}) {
  return _then(_Pet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,speciesId: freezed == speciesId ? _self.speciesId : speciesId // ignore: cast_nullable_to_non_nullable
as int?,speciesName: freezed == speciesName ? _self.speciesName : speciesName // ignore: cast_nullable_to_non_nullable
as String?,breedId: freezed == breedId ? _self.breedId : breedId // ignore: cast_nullable_to_non_nullable
as int?,breedName: freezed == breedName ? _self.breedName : breedName // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String?,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,ageConfidence: freezed == ageConfidence ? _self.ageConfidence : ageConfidence // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,hasLocation: null == hasLocation ? _self.hasLocation : hasLocation // ignore: cast_nullable_to_non_nullable
as bool,temperament: null == temperament ? _self._temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<String>,activity: freezed == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PetStatus,completeness: null == completeness ? _self.completeness : completeness // ignore: cast_nullable_to_non_nullable
as int,missingFields: null == missingFields ? _self._missingFields : missingFields // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<PetPhoto>,modes: null == modes ? _self._modes : modes // ignore: cast_nullable_to_non_nullable
as List<PetModeSettings>,healthRecords: null == healthRecords ? _self._healthRecords : healthRecords // ignore: cast_nullable_to_non_nullable
as List<HealthRecord>,
  ));
}


}

// dart format on
