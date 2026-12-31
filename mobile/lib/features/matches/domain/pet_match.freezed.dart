// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet_match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetMatch {

 String get id; PetMode get mode; DateTime get matchedAt; String get petId; String get petName; Candidate get candidate;
/// Create a copy of PetMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetMatchCopyWith<PetMatch> get copyWith => _$PetMatchCopyWithImpl<PetMatch>(this as PetMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetMatch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.matchedAt, _this.matchedAt) || other.matchedAt == _this.matchedAt)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.petName, _this.petName) || other.petName == _this.petName)&&(identical(other.candidate, _this.candidate) || other.candidate == _this.candidate));
}


@override
int get hashCode {
  final _this = this as PetMatch;
  return Object.hash(runtimeType,_this.id,_this.mode,_this.matchedAt,_this.petId,_this.petName,_this.candidate);
}

@override
String toString() {
  final _this = this as PetMatch;
  return 'PetMatch(id: ${_this.id}, mode: ${_this.mode}, matchedAt: ${_this.matchedAt}, petId: ${_this.petId}, petName: ${_this.petName}, candidate: ${_this.candidate})';
}


}

/// @nodoc
abstract mixin class $PetMatchCopyWith<$Res>  {
  factory $PetMatchCopyWith(PetMatch value, $Res Function(PetMatch) _then) = _$PetMatchCopyWithImpl;
@useResult
$Res call({
 String id, PetMode mode, DateTime matchedAt, String petId, String petName, Candidate candidate
});


$CandidateCopyWith<$Res> get candidate;

}
/// @nodoc
class _$PetMatchCopyWithImpl<$Res>
    implements $PetMatchCopyWith<$Res> {
  _$PetMatchCopyWithImpl(this._self, this._then);

  final PetMatch _self;
  final $Res Function(PetMatch) _then;

/// Create a copy of PetMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? mode = null,Object? matchedAt = null,Object? petId = null,Object? petName = null,Object? candidate = null,}) {
  return _then(PetMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode,matchedAt: null == matchedAt ? _self.matchedAt : matchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,petName: null == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String,candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as Candidate,
  ));
}
/// Create a copy of PetMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CandidateCopyWith<$Res> get candidate {
  
  return $CandidateCopyWith<$Res>(_self.candidate, (value) {
    return _then(_self.copyWith(candidate: value));
  });
}
}


/// Adds pattern-matching-related methods to [PetMatch].
extension PetMatchPatterns on PetMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetMatch value)  $default,){
final _that = this;
switch (_that) {
case _PetMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetMatch value)?  $default,){
final _that = this;
switch (_that) {
case _PetMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PetMode mode,  DateTime matchedAt,  String petId,  String petName,  Candidate candidate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetMatch() when $default != null:
return $default(_that.id,_that.mode,_that.matchedAt,_that.petId,_that.petName,_that.candidate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PetMode mode,  DateTime matchedAt,  String petId,  String petName,  Candidate candidate)  $default,) {final _that = this;
switch (_that) {
case _PetMatch():
return $default(_that.id,_that.mode,_that.matchedAt,_that.petId,_that.petName,_that.candidate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PetMode mode,  DateTime matchedAt,  String petId,  String petName,  Candidate candidate)?  $default,) {final _that = this;
switch (_that) {
case _PetMatch() when $default != null:
return $default(_that.id,_that.mode,_that.matchedAt,_that.petId,_that.petName,_that.candidate);case _:
  return null;

}
}

}

/// @nodoc


class _PetMatch implements PetMatch {
  const _PetMatch({required this.id, required this.mode, required this.matchedAt, required this.petId, required this.petName, required this.candidate});
  

@override final  String id;
@override final  PetMode mode;
@override final  DateTime matchedAt;
@override final  String petId;
@override final  String petName;
@override final  Candidate candidate;

/// Create a copy of PetMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetMatchCopyWith<_PetMatch> get copyWith => __$PetMatchCopyWithImpl<_PetMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetMatch&&(identical(other.id, id) || other.id == id)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.matchedAt, matchedAt) || other.matchedAt == matchedAt)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.petName, petName) || other.petName == petName)&&(identical(other.candidate, candidate) || other.candidate == candidate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,mode,matchedAt,petId,petName,candidate);
}

@override
String toString() {
    return 'PetMatch(id: $id, mode: $mode, matchedAt: $matchedAt, petId: $petId, petName: $petName, candidate: $candidate)';
}


}

/// @nodoc
abstract mixin class _$PetMatchCopyWith<$Res> implements $PetMatchCopyWith<$Res> {
  factory _$PetMatchCopyWith(_PetMatch value, $Res Function(_PetMatch) _then) = __$PetMatchCopyWithImpl;
@override @useResult
$Res call({
 String id, PetMode mode, DateTime matchedAt, String petId, String petName, Candidate candidate
});


@override $CandidateCopyWith<$Res> get candidate;

}
/// @nodoc
class __$PetMatchCopyWithImpl<$Res>
    implements _$PetMatchCopyWith<$Res> {
  __$PetMatchCopyWithImpl(this._self, this._then);

  final _PetMatch _self;
  final $Res Function(_PetMatch) _then;

/// Create a copy of PetMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? mode = null,Object? matchedAt = null,Object? petId = null,Object? petName = null,Object? candidate = null,}) {
  return _then(_PetMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode,matchedAt: null == matchedAt ? _self.matchedAt : matchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,petName: null == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String,candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as Candidate,
  ));
}

/// Create a copy of PetMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CandidateCopyWith<$Res> get candidate {
  
  return $CandidateCopyWith<$Res>(_self.candidate, (value) {
    return _then(_self.copyWith(candidate: value));
  });
}
}

// dart format on
