// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pets_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetsState {

 List<Pet>? get pets; Failure? get loadFailure; Failure? get actionFailure; Set<String> get busy;
/// Create a copy of PetsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetsStateCopyWith<PetsState> get copyWith => _$PetsStateCopyWithImpl<PetsState>(this as PetsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetsState&&const DeepCollectionEquality().equals(other.pets, _this.pets)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&const DeepCollectionEquality().equals(other.busy, _this.busy));
}


@override
int get hashCode {
  final _this = this as PetsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pets),_this.loadFailure,_this.actionFailure,const DeepCollectionEquality().hash(_this.busy));
}

@override
String toString() {
  final _this = this as PetsState;
  return 'PetsState(pets: ${_this.pets}, loadFailure: ${_this.loadFailure}, actionFailure: ${_this.actionFailure}, busy: ${_this.busy})';
}


}

/// @nodoc
abstract mixin class $PetsStateCopyWith<$Res>  {
  factory $PetsStateCopyWith(PetsState value, $Res Function(PetsState) _then) = _$PetsStateCopyWithImpl;
@useResult
$Res call({
 List<Pet>? pets, Failure? loadFailure, Failure? actionFailure, Set<String> busy
});




}
/// @nodoc
class _$PetsStateCopyWithImpl<$Res>
    implements $PetsStateCopyWith<$Res> {
  _$PetsStateCopyWithImpl(this._self, this._then);

  final PetsState _self;
  final $Res Function(PetsState) _then;

/// Create a copy of PetsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pets = freezed,Object? loadFailure = freezed,Object? actionFailure = freezed,Object? busy = null,}) {
  return _then(PetsState(
pets: freezed == pets ? _self.pets : pets // ignore: cast_nullable_to_non_nullable
as List<Pet>?,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PetsState].
extension PetsStatePatterns on PetsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetsState value)  $default,){
final _that = this;
switch (_that) {
case _PetsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetsState value)?  $default,){
final _that = this;
switch (_that) {
case _PetsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Pet>? pets,  Failure? loadFailure,  Failure? actionFailure,  Set<String> busy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetsState() when $default != null:
return $default(_that.pets,_that.loadFailure,_that.actionFailure,_that.busy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Pet>? pets,  Failure? loadFailure,  Failure? actionFailure,  Set<String> busy)  $default,) {final _that = this;
switch (_that) {
case _PetsState():
return $default(_that.pets,_that.loadFailure,_that.actionFailure,_that.busy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Pet>? pets,  Failure? loadFailure,  Failure? actionFailure,  Set<String> busy)?  $default,) {final _that = this;
switch (_that) {
case _PetsState() when $default != null:
return $default(_that.pets,_that.loadFailure,_that.actionFailure,_that.busy);case _:
  return null;

}
}

}

/// @nodoc


class _PetsState implements PetsState {
  const _PetsState({ List<Pet>? pets, this.loadFailure, this.actionFailure,  Set<String> busy = const {}}): _pets = pets,_busy = busy;
  

 final  List<Pet>? _pets;
@override List<Pet>? get pets {
  final value = _pets;
  if (value == null) return null;
  if (_pets is EqualUnmodifiableListView) return _pets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  Failure? loadFailure;
@override final  Failure? actionFailure;
 final  Set<String> _busy;
@override@JsonKey() Set<String> get busy {
  if (_busy is EqualUnmodifiableSetView) return _busy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_busy);
}


/// Create a copy of PetsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetsStateCopyWith<_PetsState> get copyWith => __$PetsStateCopyWithImpl<_PetsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetsState&&const DeepCollectionEquality().equals(other.pets, _pets)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&const DeepCollectionEquality().equals(other.busy, _busy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pets),loadFailure,actionFailure,const DeepCollectionEquality().hash(_busy));
}

@override
String toString() {
    return 'PetsState(pets: $pets, loadFailure: $loadFailure, actionFailure: $actionFailure, busy: $busy)';
}


}

/// @nodoc
abstract mixin class _$PetsStateCopyWith<$Res> implements $PetsStateCopyWith<$Res> {
  factory _$PetsStateCopyWith(_PetsState value, $Res Function(_PetsState) _then) = __$PetsStateCopyWithImpl;
@override @useResult
$Res call({
 List<Pet>? pets, Failure? loadFailure, Failure? actionFailure, Set<String> busy
});




}
/// @nodoc
class __$PetsStateCopyWithImpl<$Res>
    implements _$PetsStateCopyWith<$Res> {
  __$PetsStateCopyWithImpl(this._self, this._then);

  final _PetsState _self;
  final $Res Function(_PetsState) _then;

/// Create a copy of PetsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pets = freezed,Object? loadFailure = freezed,Object? actionFailure = freezed,Object? busy = null,}) {
  return _then(_PetsState(
pets: freezed == pets ? _self._pets : pets // ignore: cast_nullable_to_non_nullable
as List<Pet>?,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,busy: null == busy ? _self._busy : busy // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
