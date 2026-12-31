// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discovery_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DiscoveryState {

 Pet? get pet; PetMode? get mode; PetCatalog? get catalog; List<Candidate>? get candidates; DiscoveryFilters get filters; int get defaultDistanceKm; PetMatch? get newMatch; bool get hasMore; bool get busy; Failure? get loadFailure; Failure? get actionFailure;
/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoveryStateCopyWith<DiscoveryState> get copyWith => _$DiscoveryStateCopyWithImpl<DiscoveryState>(this as DiscoveryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoveryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoveryState&&(identical(other.pet, _this.pet) || other.pet == _this.pet)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.catalog, _this.catalog) || other.catalog == _this.catalog)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&(identical(other.filters, _this.filters) || other.filters == _this.filters)&&(identical(other.defaultDistanceKm, _this.defaultDistanceKm) || other.defaultDistanceKm == _this.defaultDistanceKm)&&(identical(other.newMatch, _this.newMatch) || other.newMatch == _this.newMatch)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure));
}


@override
int get hashCode {
  final _this = this as DiscoveryState;
  return Object.hash(runtimeType,_this.pet,_this.mode,_this.catalog,const DeepCollectionEquality().hash(_this.candidates),_this.filters,_this.defaultDistanceKm,_this.newMatch,_this.hasMore,_this.busy,_this.loadFailure,_this.actionFailure);
}

@override
String toString() {
  final _this = this as DiscoveryState;
  return 'DiscoveryState(pet: ${_this.pet}, mode: ${_this.mode}, catalog: ${_this.catalog}, candidates: ${_this.candidates}, filters: ${_this.filters}, defaultDistanceKm: ${_this.defaultDistanceKm}, newMatch: ${_this.newMatch}, hasMore: ${_this.hasMore}, busy: ${_this.busy}, loadFailure: ${_this.loadFailure}, actionFailure: ${_this.actionFailure})';
}


}

/// @nodoc
abstract mixin class $DiscoveryStateCopyWith<$Res>  {
  factory $DiscoveryStateCopyWith(DiscoveryState value, $Res Function(DiscoveryState) _then) = _$DiscoveryStateCopyWithImpl;
@useResult
$Res call({
 Pet? pet, PetMode? mode, PetCatalog? catalog, List<Candidate>? candidates, DiscoveryFilters filters, int defaultDistanceKm, PetMatch? newMatch, bool hasMore, bool busy, Failure? loadFailure, Failure? actionFailure
});


$PetCopyWith<$Res>? get pet;$DiscoveryFiltersCopyWith<$Res> get filters;$PetMatchCopyWith<$Res>? get newMatch;

}
/// @nodoc
class _$DiscoveryStateCopyWithImpl<$Res>
    implements $DiscoveryStateCopyWith<$Res> {
  _$DiscoveryStateCopyWithImpl(this._self, this._then);

  final DiscoveryState _self;
  final $Res Function(DiscoveryState) _then;

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pet = freezed,Object? mode = freezed,Object? catalog = freezed,Object? candidates = freezed,Object? filters = null,Object? defaultDistanceKm = null,Object? newMatch = freezed,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? actionFailure = freezed,}) {
  return _then(DiscoveryState(
pet: freezed == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as Pet?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode?,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as PetCatalog?,candidates: freezed == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<Candidate>?,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as DiscoveryFilters,defaultDistanceKm: null == defaultDistanceKm ? _self.defaultDistanceKm : defaultDistanceKm // ignore: cast_nullable_to_non_nullable
as int,newMatch: freezed == newMatch ? _self.newMatch : newMatch // ignore: cast_nullable_to_non_nullable
as PetMatch?,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetCopyWith<$Res>? get pet {
    if (_self.pet == null) {
    return null;
  }

  return $PetCopyWith<$Res>(_self.pet!, (value) {
    return _then(_self.copyWith(pet: value));
  });
}/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoveryFiltersCopyWith<$Res> get filters {
  
  return $DiscoveryFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetMatchCopyWith<$Res>? get newMatch {
    if (_self.newMatch == null) {
    return null;
  }

  return $PetMatchCopyWith<$Res>(_self.newMatch!, (value) {
    return _then(_self.copyWith(newMatch: value));
  });
}
}


/// Adds pattern-matching-related methods to [DiscoveryState].
extension DiscoveryStatePatterns on DiscoveryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoveryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoveryState value)  $default,){
final _that = this;
switch (_that) {
case _DiscoveryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoveryState value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Pet? pet,  PetMode? mode,  PetCatalog? catalog,  List<Candidate>? candidates,  DiscoveryFilters filters,  int defaultDistanceKm,  PetMatch? newMatch,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
return $default(_that.pet,_that.mode,_that.catalog,_that.candidates,_that.filters,_that.defaultDistanceKm,_that.newMatch,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Pet? pet,  PetMode? mode,  PetCatalog? catalog,  List<Candidate>? candidates,  DiscoveryFilters filters,  int defaultDistanceKm,  PetMatch? newMatch,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure)  $default,) {final _that = this;
switch (_that) {
case _DiscoveryState():
return $default(_that.pet,_that.mode,_that.catalog,_that.candidates,_that.filters,_that.defaultDistanceKm,_that.newMatch,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Pet? pet,  PetMode? mode,  PetCatalog? catalog,  List<Candidate>? candidates,  DiscoveryFilters filters,  int defaultDistanceKm,  PetMatch? newMatch,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure)?  $default,) {final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
return $default(_that.pet,_that.mode,_that.catalog,_that.candidates,_that.filters,_that.defaultDistanceKm,_that.newMatch,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure);case _:
  return null;

}
}

}

/// @nodoc


class _DiscoveryState implements DiscoveryState {
  const _DiscoveryState({this.pet, this.mode, this.catalog,  List<Candidate>? candidates, this.filters = const DiscoveryFilters(), this.defaultDistanceKm = 50, this.newMatch, this.hasMore = false, this.busy = false, this.loadFailure, this.actionFailure}): _candidates = candidates;
  

@override final  Pet? pet;
@override final  PetMode? mode;
@override final  PetCatalog? catalog;
 final  List<Candidate>? _candidates;
@override List<Candidate>? get candidates {
  final value = _candidates;
  if (value == null) return null;
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  DiscoveryFilters filters;
@override@JsonKey() final  int defaultDistanceKm;
@override final  PetMatch? newMatch;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool busy;
@override final  Failure? loadFailure;
@override final  Failure? actionFailure;

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoveryStateCopyWith<_DiscoveryState> get copyWith => __$DiscoveryStateCopyWithImpl<_DiscoveryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoveryState&&(identical(other.pet, pet) || other.pet == pet)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.filters, filters) || other.filters == filters)&&(identical(other.defaultDistanceKm, defaultDistanceKm) || other.defaultDistanceKm == defaultDistanceKm)&&(identical(other.newMatch, newMatch) || other.newMatch == newMatch)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pet,mode,catalog,const DeepCollectionEquality().hash(_candidates),filters,defaultDistanceKm,newMatch,hasMore,busy,loadFailure,actionFailure);
}

@override
String toString() {
    return 'DiscoveryState(pet: $pet, mode: $mode, catalog: $catalog, candidates: $candidates, filters: $filters, defaultDistanceKm: $defaultDistanceKm, newMatch: $newMatch, hasMore: $hasMore, busy: $busy, loadFailure: $loadFailure, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class _$DiscoveryStateCopyWith<$Res> implements $DiscoveryStateCopyWith<$Res> {
  factory _$DiscoveryStateCopyWith(_DiscoveryState value, $Res Function(_DiscoveryState) _then) = __$DiscoveryStateCopyWithImpl;
@override @useResult
$Res call({
 Pet? pet, PetMode? mode, PetCatalog? catalog, List<Candidate>? candidates, DiscoveryFilters filters, int defaultDistanceKm, PetMatch? newMatch, bool hasMore, bool busy, Failure? loadFailure, Failure? actionFailure
});


@override $PetCopyWith<$Res>? get pet;@override $DiscoveryFiltersCopyWith<$Res> get filters;@override $PetMatchCopyWith<$Res>? get newMatch;

}
/// @nodoc
class __$DiscoveryStateCopyWithImpl<$Res>
    implements _$DiscoveryStateCopyWith<$Res> {
  __$DiscoveryStateCopyWithImpl(this._self, this._then);

  final _DiscoveryState _self;
  final $Res Function(_DiscoveryState) _then;

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pet = freezed,Object? mode = freezed,Object? catalog = freezed,Object? candidates = freezed,Object? filters = null,Object? defaultDistanceKm = null,Object? newMatch = freezed,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? actionFailure = freezed,}) {
  return _then(_DiscoveryState(
pet: freezed == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as Pet?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode?,catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as PetCatalog?,candidates: freezed == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<Candidate>?,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as DiscoveryFilters,defaultDistanceKm: null == defaultDistanceKm ? _self.defaultDistanceKm : defaultDistanceKm // ignore: cast_nullable_to_non_nullable
as int,newMatch: freezed == newMatch ? _self.newMatch : newMatch // ignore: cast_nullable_to_non_nullable
as PetMatch?,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetCopyWith<$Res>? get pet {
    if (_self.pet == null) {
    return null;
  }

  return $PetCopyWith<$Res>(_self.pet!, (value) {
    return _then(_self.copyWith(pet: value));
  });
}/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiscoveryFiltersCopyWith<$Res> get filters {
  
  return $DiscoveryFiltersCopyWith<$Res>(_self.filters, (value) {
    return _then(_self.copyWith(filters: value));
  });
}/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetMatchCopyWith<$Res>? get newMatch {
    if (_self.newMatch == null) {
    return null;
  }

  return $PetMatchCopyWith<$Res>(_self.newMatch!, (value) {
    return _then(_self.copyWith(newMatch: value));
  });
}
}

// dart format on
