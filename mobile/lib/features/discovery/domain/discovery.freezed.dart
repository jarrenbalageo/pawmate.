// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discovery.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Candidate {

 String get id; String get name; String get species; String get breed; String get sex; int? get ageMonths; String? get ageConfidence; String get size; String get city; int? get distanceKm; List<String> get temperament; String get activity; String get bio; List<PetPhoto> get photos; Map<String, Object?> get details; List<HealthRecord> get healthRecords; String get ownerName; bool get ownerVerified; FitStatus get fit; List<FitFactor> get factors; List<String> get warnings; String get disclaimer;
/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CandidateCopyWith<Candidate> get copyWith => _$CandidateCopyWithImpl<Candidate>(this as Candidate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Candidate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Candidate&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.species, _this.species) || other.species == _this.species)&&(identical(other.breed, _this.breed) || other.breed == _this.breed)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.ageMonths, _this.ageMonths) || other.ageMonths == _this.ageMonths)&&(identical(other.ageConfidence, _this.ageConfidence) || other.ageConfidence == _this.ageConfidence)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm)&&const DeepCollectionEquality().equals(other.temperament, _this.temperament)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&const DeepCollectionEquality().equals(other.details, _this.details)&&const DeepCollectionEquality().equals(other.healthRecords, _this.healthRecords)&&(identical(other.ownerName, _this.ownerName) || other.ownerName == _this.ownerName)&&(identical(other.ownerVerified, _this.ownerVerified) || other.ownerVerified == _this.ownerVerified)&&(identical(other.fit, _this.fit) || other.fit == _this.fit)&&const DeepCollectionEquality().equals(other.factors, _this.factors)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&(identical(other.disclaimer, _this.disclaimer) || other.disclaimer == _this.disclaimer));
}


@override
int get hashCode {
  final _this = this as Candidate;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.species,_this.breed,_this.sex,_this.ageMonths,_this.ageConfidence,_this.size,_this.city,_this.distanceKm,const DeepCollectionEquality().hash(_this.temperament),_this.activity,_this.bio,const DeepCollectionEquality().hash(_this.photos),const DeepCollectionEquality().hash(_this.details),const DeepCollectionEquality().hash(_this.healthRecords),_this.ownerName,_this.ownerVerified,_this.fit,const DeepCollectionEquality().hash(_this.factors),const DeepCollectionEquality().hash(_this.warnings),_this.disclaimer]);
}

@override
String toString() {
  final _this = this as Candidate;
  return 'Candidate(id: ${_this.id}, name: ${_this.name}, species: ${_this.species}, breed: ${_this.breed}, sex: ${_this.sex}, ageMonths: ${_this.ageMonths}, ageConfidence: ${_this.ageConfidence}, size: ${_this.size}, city: ${_this.city}, distanceKm: ${_this.distanceKm}, temperament: ${_this.temperament}, activity: ${_this.activity}, bio: ${_this.bio}, photos: ${_this.photos}, details: ${_this.details}, healthRecords: ${_this.healthRecords}, ownerName: ${_this.ownerName}, ownerVerified: ${_this.ownerVerified}, fit: ${_this.fit}, factors: ${_this.factors}, warnings: ${_this.warnings}, disclaimer: ${_this.disclaimer})';
}


}

/// @nodoc
abstract mixin class $CandidateCopyWith<$Res>  {
  factory $CandidateCopyWith(Candidate value, $Res Function(Candidate) _then) = _$CandidateCopyWithImpl;
@useResult
$Res call({
 String id, String name, String species, String breed, String sex, int? ageMonths, String? ageConfidence, String size, String city, int? distanceKm, List<String> temperament, String activity, String bio, List<PetPhoto> photos, Map<String, Object?> details, List<HealthRecord> healthRecords, String ownerName, bool ownerVerified, FitStatus fit, List<FitFactor> factors, List<String> warnings, String disclaimer
});




}
/// @nodoc
class _$CandidateCopyWithImpl<$Res>
    implements $CandidateCopyWith<$Res> {
  _$CandidateCopyWithImpl(this._self, this._then);

  final Candidate _self;
  final $Res Function(Candidate) _then;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? species = null,Object? breed = null,Object? sex = null,Object? ageMonths = freezed,Object? ageConfidence = freezed,Object? size = null,Object? city = null,Object? distanceKm = freezed,Object? temperament = null,Object? activity = null,Object? bio = null,Object? photos = null,Object? details = null,Object? healthRecords = null,Object? ownerName = null,Object? ownerVerified = null,Object? fit = null,Object? factors = null,Object? warnings = null,Object? disclaimer = null,}) {
  return _then(Candidate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,species: null == species ? _self.species : species // ignore: cast_nullable_to_non_nullable
as String,breed: null == breed ? _self.breed : breed // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String,ageMonths: freezed == ageMonths ? _self.ageMonths : ageMonths // ignore: cast_nullable_to_non_nullable
as int?,ageConfidence: freezed == ageConfidence ? _self.ageConfidence : ageConfidence // ignore: cast_nullable_to_non_nullable
as String?,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as int?,temperament: null == temperament ? _self.temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<String>,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<PetPhoto>,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,healthRecords: null == healthRecords ? _self.healthRecords : healthRecords // ignore: cast_nullable_to_non_nullable
as List<HealthRecord>,ownerName: null == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String,ownerVerified: null == ownerVerified ? _self.ownerVerified : ownerVerified // ignore: cast_nullable_to_non_nullable
as bool,fit: null == fit ? _self.fit : fit // ignore: cast_nullable_to_non_nullable
as FitStatus,factors: null == factors ? _self.factors : factors // ignore: cast_nullable_to_non_nullable
as List<FitFactor>,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,disclaimer: null == disclaimer ? _self.disclaimer : disclaimer // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Candidate].
extension CandidatePatterns on Candidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Candidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Candidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Candidate value)  $default,){
final _that = this;
switch (_that) {
case _Candidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Candidate value)?  $default,){
final _that = this;
switch (_that) {
case _Candidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String species,  String breed,  String sex,  int? ageMonths,  String? ageConfidence,  String size,  String city,  int? distanceKm,  List<String> temperament,  String activity,  String bio,  List<PetPhoto> photos,  Map<String, Object?> details,  List<HealthRecord> healthRecords,  String ownerName,  bool ownerVerified,  FitStatus fit,  List<FitFactor> factors,  List<String> warnings,  String disclaimer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Candidate() when $default != null:
return $default(_that.id,_that.name,_that.species,_that.breed,_that.sex,_that.ageMonths,_that.ageConfidence,_that.size,_that.city,_that.distanceKm,_that.temperament,_that.activity,_that.bio,_that.photos,_that.details,_that.healthRecords,_that.ownerName,_that.ownerVerified,_that.fit,_that.factors,_that.warnings,_that.disclaimer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String species,  String breed,  String sex,  int? ageMonths,  String? ageConfidence,  String size,  String city,  int? distanceKm,  List<String> temperament,  String activity,  String bio,  List<PetPhoto> photos,  Map<String, Object?> details,  List<HealthRecord> healthRecords,  String ownerName,  bool ownerVerified,  FitStatus fit,  List<FitFactor> factors,  List<String> warnings,  String disclaimer)  $default,) {final _that = this;
switch (_that) {
case _Candidate():
return $default(_that.id,_that.name,_that.species,_that.breed,_that.sex,_that.ageMonths,_that.ageConfidence,_that.size,_that.city,_that.distanceKm,_that.temperament,_that.activity,_that.bio,_that.photos,_that.details,_that.healthRecords,_that.ownerName,_that.ownerVerified,_that.fit,_that.factors,_that.warnings,_that.disclaimer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String species,  String breed,  String sex,  int? ageMonths,  String? ageConfidence,  String size,  String city,  int? distanceKm,  List<String> temperament,  String activity,  String bio,  List<PetPhoto> photos,  Map<String, Object?> details,  List<HealthRecord> healthRecords,  String ownerName,  bool ownerVerified,  FitStatus fit,  List<FitFactor> factors,  List<String> warnings,  String disclaimer)?  $default,) {final _that = this;
switch (_that) {
case _Candidate() when $default != null:
return $default(_that.id,_that.name,_that.species,_that.breed,_that.sex,_that.ageMonths,_that.ageConfidence,_that.size,_that.city,_that.distanceKm,_that.temperament,_that.activity,_that.bio,_that.photos,_that.details,_that.healthRecords,_that.ownerName,_that.ownerVerified,_that.fit,_that.factors,_that.warnings,_that.disclaimer);case _:
  return null;

}
}

}

/// @nodoc


class _Candidate implements Candidate {
  const _Candidate({required this.id, required this.name, required this.species, required this.breed, required this.sex, this.ageMonths, this.ageConfidence, required this.size, required this.city, this.distanceKm,  List<String> temperament = const [], required this.activity, required this.bio,  List<PetPhoto> photos = const [],  Map<String, Object?> details = const {},  List<HealthRecord> healthRecords = const [], required this.ownerName, this.ownerVerified = false, required this.fit,  List<FitFactor> factors = const [],  List<String> warnings = const [], required this.disclaimer}): _temperament = temperament,_photos = photos,_details = details,_healthRecords = healthRecords,_factors = factors,_warnings = warnings;
  

@override final  String id;
@override final  String name;
@override final  String species;
@override final  String breed;
@override final  String sex;
@override final  int? ageMonths;
@override final  String? ageConfidence;
@override final  String size;
@override final  String city;
@override final  int? distanceKm;
 final  List<String> _temperament;
@override@JsonKey() List<String> get temperament {
  if (_temperament is EqualUnmodifiableListView) return _temperament;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_temperament);
}

@override final  String activity;
@override final  String bio;
 final  List<PetPhoto> _photos;
@override@JsonKey() List<PetPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

 final  Map<String, Object?> _details;
@override@JsonKey() Map<String, Object?> get details {
  if (_details is EqualUnmodifiableMapView) return _details;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_details);
}

 final  List<HealthRecord> _healthRecords;
@override@JsonKey() List<HealthRecord> get healthRecords {
  if (_healthRecords is EqualUnmodifiableListView) return _healthRecords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_healthRecords);
}

@override final  String ownerName;
@override@JsonKey() final  bool ownerVerified;
@override final  FitStatus fit;
 final  List<FitFactor> _factors;
@override@JsonKey() List<FitFactor> get factors {
  if (_factors is EqualUnmodifiableListView) return _factors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_factors);
}

 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}

@override final  String disclaimer;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CandidateCopyWith<_Candidate> get copyWith => __$CandidateCopyWithImpl<_Candidate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Candidate&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.species, species) || other.species == species)&&(identical(other.breed, breed) || other.breed == breed)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.ageMonths, ageMonths) || other.ageMonths == ageMonths)&&(identical(other.ageConfidence, ageConfidence) || other.ageConfidence == ageConfidence)&&(identical(other.size, size) || other.size == size)&&(identical(other.city, city) || other.city == city)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&const DeepCollectionEquality().equals(other.temperament, _temperament)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.bio, bio) || other.bio == bio)&&const DeepCollectionEquality().equals(other.photos, _photos)&&const DeepCollectionEquality().equals(other.details, _details)&&const DeepCollectionEquality().equals(other.healthRecords, _healthRecords)&&(identical(other.ownerName, ownerName) || other.ownerName == ownerName)&&(identical(other.ownerVerified, ownerVerified) || other.ownerVerified == ownerVerified)&&(identical(other.fit, fit) || other.fit == fit)&&const DeepCollectionEquality().equals(other.factors, _factors)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&(identical(other.disclaimer, disclaimer) || other.disclaimer == disclaimer));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,species,breed,sex,ageMonths,ageConfidence,size,city,distanceKm,const DeepCollectionEquality().hash(_temperament),activity,bio,const DeepCollectionEquality().hash(_photos),const DeepCollectionEquality().hash(_details),const DeepCollectionEquality().hash(_healthRecords),ownerName,ownerVerified,fit,const DeepCollectionEquality().hash(_factors),const DeepCollectionEquality().hash(_warnings),disclaimer]);
}

@override
String toString() {
    return 'Candidate(id: $id, name: $name, species: $species, breed: $breed, sex: $sex, ageMonths: $ageMonths, ageConfidence: $ageConfidence, size: $size, city: $city, distanceKm: $distanceKm, temperament: $temperament, activity: $activity, bio: $bio, photos: $photos, details: $details, healthRecords: $healthRecords, ownerName: $ownerName, ownerVerified: $ownerVerified, fit: $fit, factors: $factors, warnings: $warnings, disclaimer: $disclaimer)';
}


}

/// @nodoc
abstract mixin class _$CandidateCopyWith<$Res> implements $CandidateCopyWith<$Res> {
  factory _$CandidateCopyWith(_Candidate value, $Res Function(_Candidate) _then) = __$CandidateCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String species, String breed, String sex, int? ageMonths, String? ageConfidence, String size, String city, int? distanceKm, List<String> temperament, String activity, String bio, List<PetPhoto> photos, Map<String, Object?> details, List<HealthRecord> healthRecords, String ownerName, bool ownerVerified, FitStatus fit, List<FitFactor> factors, List<String> warnings, String disclaimer
});




}
/// @nodoc
class __$CandidateCopyWithImpl<$Res>
    implements _$CandidateCopyWith<$Res> {
  __$CandidateCopyWithImpl(this._self, this._then);

  final _Candidate _self;
  final $Res Function(_Candidate) _then;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? species = null,Object? breed = null,Object? sex = null,Object? ageMonths = freezed,Object? ageConfidence = freezed,Object? size = null,Object? city = null,Object? distanceKm = freezed,Object? temperament = null,Object? activity = null,Object? bio = null,Object? photos = null,Object? details = null,Object? healthRecords = null,Object? ownerName = null,Object? ownerVerified = null,Object? fit = null,Object? factors = null,Object? warnings = null,Object? disclaimer = null,}) {
  return _then(_Candidate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,species: null == species ? _self.species : species // ignore: cast_nullable_to_non_nullable
as String,breed: null == breed ? _self.breed : breed // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String,ageMonths: freezed == ageMonths ? _self.ageMonths : ageMonths // ignore: cast_nullable_to_non_nullable
as int?,ageConfidence: freezed == ageConfidence ? _self.ageConfidence : ageConfidence // ignore: cast_nullable_to_non_nullable
as String?,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as int?,temperament: null == temperament ? _self._temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<String>,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as String,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<PetPhoto>,details: null == details ? _self._details : details // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,healthRecords: null == healthRecords ? _self._healthRecords : healthRecords // ignore: cast_nullable_to_non_nullable
as List<HealthRecord>,ownerName: null == ownerName ? _self.ownerName : ownerName // ignore: cast_nullable_to_non_nullable
as String,ownerVerified: null == ownerVerified ? _self.ownerVerified : ownerVerified // ignore: cast_nullable_to_non_nullable
as bool,fit: null == fit ? _self.fit : fit // ignore: cast_nullable_to_non_nullable
as FitStatus,factors: null == factors ? _self._factors : factors // ignore: cast_nullable_to_non_nullable
as List<FitFactor>,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,disclaimer: null == disclaimer ? _self.disclaimer : disclaimer // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$DiscoveryFilters {

 int? get maxDistanceKm; int? get minAgeMonths; int? get maxAgeMonths; Set<int> get breedIds; Map<String, Set<String>> get choices;
/// Create a copy of DiscoveryFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoveryFiltersCopyWith<DiscoveryFilters> get copyWith => _$DiscoveryFiltersCopyWithImpl<DiscoveryFilters>(this as DiscoveryFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoveryFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoveryFilters&&(identical(other.maxDistanceKm, _this.maxDistanceKm) || other.maxDistanceKm == _this.maxDistanceKm)&&(identical(other.minAgeMonths, _this.minAgeMonths) || other.minAgeMonths == _this.minAgeMonths)&&(identical(other.maxAgeMonths, _this.maxAgeMonths) || other.maxAgeMonths == _this.maxAgeMonths)&&const DeepCollectionEquality().equals(other.breedIds, _this.breedIds)&&const DeepCollectionEquality().equals(other.choices, _this.choices));
}


@override
int get hashCode {
  final _this = this as DiscoveryFilters;
  return Object.hash(runtimeType,_this.maxDistanceKm,_this.minAgeMonths,_this.maxAgeMonths,const DeepCollectionEquality().hash(_this.breedIds),const DeepCollectionEquality().hash(_this.choices));
}

@override
String toString() {
  final _this = this as DiscoveryFilters;
  return 'DiscoveryFilters(maxDistanceKm: ${_this.maxDistanceKm}, minAgeMonths: ${_this.minAgeMonths}, maxAgeMonths: ${_this.maxAgeMonths}, breedIds: ${_this.breedIds}, choices: ${_this.choices})';
}


}

/// @nodoc
abstract mixin class $DiscoveryFiltersCopyWith<$Res>  {
  factory $DiscoveryFiltersCopyWith(DiscoveryFilters value, $Res Function(DiscoveryFilters) _then) = _$DiscoveryFiltersCopyWithImpl;
@useResult
$Res call({
 int? maxDistanceKm, int? minAgeMonths, int? maxAgeMonths, Set<int> breedIds, Map<String, Set<String>> choices
});




}
/// @nodoc
class _$DiscoveryFiltersCopyWithImpl<$Res>
    implements $DiscoveryFiltersCopyWith<$Res> {
  _$DiscoveryFiltersCopyWithImpl(this._self, this._then);

  final DiscoveryFilters _self;
  final $Res Function(DiscoveryFilters) _then;

/// Create a copy of DiscoveryFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxDistanceKm = freezed,Object? minAgeMonths = freezed,Object? maxAgeMonths = freezed,Object? breedIds = null,Object? choices = null,}) {
  return _then(DiscoveryFilters(
maxDistanceKm: freezed == maxDistanceKm ? _self.maxDistanceKm : maxDistanceKm // ignore: cast_nullable_to_non_nullable
as int?,minAgeMonths: freezed == minAgeMonths ? _self.minAgeMonths : minAgeMonths // ignore: cast_nullable_to_non_nullable
as int?,maxAgeMonths: freezed == maxAgeMonths ? _self.maxAgeMonths : maxAgeMonths // ignore: cast_nullable_to_non_nullable
as int?,breedIds: null == breedIds ? _self.breedIds : breedIds // ignore: cast_nullable_to_non_nullable
as Set<int>,choices: null == choices ? _self.choices : choices // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [DiscoveryFilters].
extension DiscoveryFiltersPatterns on DiscoveryFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoveryFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoveryFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoveryFilters value)  $default,){
final _that = this;
switch (_that) {
case _DiscoveryFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoveryFilters value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoveryFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? maxDistanceKm,  int? minAgeMonths,  int? maxAgeMonths,  Set<int> breedIds,  Map<String, Set<String>> choices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoveryFilters() when $default != null:
return $default(_that.maxDistanceKm,_that.minAgeMonths,_that.maxAgeMonths,_that.breedIds,_that.choices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? maxDistanceKm,  int? minAgeMonths,  int? maxAgeMonths,  Set<int> breedIds,  Map<String, Set<String>> choices)  $default,) {final _that = this;
switch (_that) {
case _DiscoveryFilters():
return $default(_that.maxDistanceKm,_that.minAgeMonths,_that.maxAgeMonths,_that.breedIds,_that.choices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? maxDistanceKm,  int? minAgeMonths,  int? maxAgeMonths,  Set<int> breedIds,  Map<String, Set<String>> choices)?  $default,) {final _that = this;
switch (_that) {
case _DiscoveryFilters() when $default != null:
return $default(_that.maxDistanceKm,_that.minAgeMonths,_that.maxAgeMonths,_that.breedIds,_that.choices);case _:
  return null;

}
}

}

/// @nodoc


class _DiscoveryFilters extends DiscoveryFilters {
  const _DiscoveryFilters({this.maxDistanceKm, this.minAgeMonths, this.maxAgeMonths,  Set<int> breedIds = const {},  Map<String, Set<String>> choices = const {}}): _breedIds = breedIds,_choices = choices,super._();
  

@override final  int? maxDistanceKm;
@override final  int? minAgeMonths;
@override final  int? maxAgeMonths;
 final  Set<int> _breedIds;
@override@JsonKey() Set<int> get breedIds {
  if (_breedIds is EqualUnmodifiableSetView) return _breedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_breedIds);
}

 final  Map<String, Set<String>> _choices;
@override@JsonKey() Map<String, Set<String>> get choices {
  if (_choices is EqualUnmodifiableMapView) return _choices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_choices);
}


/// Create a copy of DiscoveryFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoveryFiltersCopyWith<_DiscoveryFilters> get copyWith => __$DiscoveryFiltersCopyWithImpl<_DiscoveryFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoveryFilters&&(identical(other.maxDistanceKm, maxDistanceKm) || other.maxDistanceKm == maxDistanceKm)&&(identical(other.minAgeMonths, minAgeMonths) || other.minAgeMonths == minAgeMonths)&&(identical(other.maxAgeMonths, maxAgeMonths) || other.maxAgeMonths == maxAgeMonths)&&const DeepCollectionEquality().equals(other.breedIds, _breedIds)&&const DeepCollectionEquality().equals(other.choices, _choices));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maxDistanceKm,minAgeMonths,maxAgeMonths,const DeepCollectionEquality().hash(_breedIds),const DeepCollectionEquality().hash(_choices));
}

@override
String toString() {
    return 'DiscoveryFilters(maxDistanceKm: $maxDistanceKm, minAgeMonths: $minAgeMonths, maxAgeMonths: $maxAgeMonths, breedIds: $breedIds, choices: $choices)';
}


}

/// @nodoc
abstract mixin class _$DiscoveryFiltersCopyWith<$Res> implements $DiscoveryFiltersCopyWith<$Res> {
  factory _$DiscoveryFiltersCopyWith(_DiscoveryFilters value, $Res Function(_DiscoveryFilters) _then) = __$DiscoveryFiltersCopyWithImpl;
@override @useResult
$Res call({
 int? maxDistanceKm, int? minAgeMonths, int? maxAgeMonths, Set<int> breedIds, Map<String, Set<String>> choices
});




}
/// @nodoc
class __$DiscoveryFiltersCopyWithImpl<$Res>
    implements _$DiscoveryFiltersCopyWith<$Res> {
  __$DiscoveryFiltersCopyWithImpl(this._self, this._then);

  final _DiscoveryFilters _self;
  final $Res Function(_DiscoveryFilters) _then;

/// Create a copy of DiscoveryFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxDistanceKm = freezed,Object? minAgeMonths = freezed,Object? maxAgeMonths = freezed,Object? breedIds = null,Object? choices = null,}) {
  return _then(_DiscoveryFilters(
maxDistanceKm: freezed == maxDistanceKm ? _self.maxDistanceKm : maxDistanceKm // ignore: cast_nullable_to_non_nullable
as int?,minAgeMonths: freezed == minAgeMonths ? _self.minAgeMonths : minAgeMonths // ignore: cast_nullable_to_non_nullable
as int?,maxAgeMonths: freezed == maxAgeMonths ? _self.maxAgeMonths : maxAgeMonths // ignore: cast_nullable_to_non_nullable
as int?,breedIds: null == breedIds ? _self._breedIds : breedIds // ignore: cast_nullable_to_non_nullable
as Set<int>,choices: null == choices ? _self._choices : choices // ignore: cast_nullable_to_non_nullable
as Map<String, Set<String>>,
  ));
}


}

// dart format on
