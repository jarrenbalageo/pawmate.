// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'owner_profile_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OwnerProfileState {

 bool get saving; bool get saved; Uint8List? get newPhoto; bool get removePhoto; Failure? get failure;
/// Create a copy of OwnerProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OwnerProfileStateCopyWith<OwnerProfileState> get copyWith => _$OwnerProfileStateCopyWithImpl<OwnerProfileState>(this as OwnerProfileState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OwnerProfileState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnerProfileState&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&const DeepCollectionEquality().equals(other.newPhoto, _this.newPhoto)&&(identical(other.removePhoto, _this.removePhoto) || other.removePhoto == _this.removePhoto)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as OwnerProfileState;
  return Object.hash(runtimeType,_this.saving,_this.saved,const DeepCollectionEquality().hash(_this.newPhoto),_this.removePhoto,_this.failure);
}

@override
String toString() {
  final _this = this as OwnerProfileState;
  return 'OwnerProfileState(saving: ${_this.saving}, saved: ${_this.saved}, newPhoto: ${_this.newPhoto}, removePhoto: ${_this.removePhoto}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $OwnerProfileStateCopyWith<$Res>  {
  factory $OwnerProfileStateCopyWith(OwnerProfileState value, $Res Function(OwnerProfileState) _then) = _$OwnerProfileStateCopyWithImpl;
@useResult
$Res call({
 bool saving, bool saved, Uint8List? newPhoto, bool removePhoto, Failure? failure
});




}
/// @nodoc
class _$OwnerProfileStateCopyWithImpl<$Res>
    implements $OwnerProfileStateCopyWith<$Res> {
  _$OwnerProfileStateCopyWithImpl(this._self, this._then);

  final OwnerProfileState _self;
  final $Res Function(OwnerProfileState) _then;

/// Create a copy of OwnerProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? saving = null,Object? saved = null,Object? newPhoto = freezed,Object? removePhoto = null,Object? failure = freezed,}) {
  return _then(OwnerProfileState(
saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,newPhoto: freezed == newPhoto ? _self.newPhoto : newPhoto // ignore: cast_nullable_to_non_nullable
as Uint8List?,removePhoto: null == removePhoto ? _self.removePhoto : removePhoto // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [OwnerProfileState].
extension OwnerProfileStatePatterns on OwnerProfileState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OwnerProfileState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OwnerProfileState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OwnerProfileState value)  $default,){
final _that = this;
switch (_that) {
case _OwnerProfileState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OwnerProfileState value)?  $default,){
final _that = this;
switch (_that) {
case _OwnerProfileState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool saving,  bool saved,  Uint8List? newPhoto,  bool removePhoto,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OwnerProfileState() when $default != null:
return $default(_that.saving,_that.saved,_that.newPhoto,_that.removePhoto,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool saving,  bool saved,  Uint8List? newPhoto,  bool removePhoto,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _OwnerProfileState():
return $default(_that.saving,_that.saved,_that.newPhoto,_that.removePhoto,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool saving,  bool saved,  Uint8List? newPhoto,  bool removePhoto,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _OwnerProfileState() when $default != null:
return $default(_that.saving,_that.saved,_that.newPhoto,_that.removePhoto,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _OwnerProfileState implements OwnerProfileState {
  const _OwnerProfileState({this.saving = false, this.saved = false, this.newPhoto, this.removePhoto = false, this.failure});
  

@override@JsonKey() final  bool saving;
@override@JsonKey() final  bool saved;
@override final  Uint8List? newPhoto;
@override@JsonKey() final  bool removePhoto;
@override final  Failure? failure;

/// Create a copy of OwnerProfileState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OwnerProfileStateCopyWith<_OwnerProfileState> get copyWith => __$OwnerProfileStateCopyWithImpl<_OwnerProfileState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OwnerProfileState&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.saved, saved) || other.saved == saved)&&const DeepCollectionEquality().equals(other.newPhoto, newPhoto)&&(identical(other.removePhoto, removePhoto) || other.removePhoto == removePhoto)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,saving,saved,const DeepCollectionEquality().hash(newPhoto),removePhoto,failure);
}

@override
String toString() {
    return 'OwnerProfileState(saving: $saving, saved: $saved, newPhoto: $newPhoto, removePhoto: $removePhoto, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$OwnerProfileStateCopyWith<$Res> implements $OwnerProfileStateCopyWith<$Res> {
  factory _$OwnerProfileStateCopyWith(_OwnerProfileState value, $Res Function(_OwnerProfileState) _then) = __$OwnerProfileStateCopyWithImpl;
@override @useResult
$Res call({
 bool saving, bool saved, Uint8List? newPhoto, bool removePhoto, Failure? failure
});




}
/// @nodoc
class __$OwnerProfileStateCopyWithImpl<$Res>
    implements _$OwnerProfileStateCopyWith<$Res> {
  __$OwnerProfileStateCopyWithImpl(this._self, this._then);

  final _OwnerProfileState _self;
  final $Res Function(_OwnerProfileState) _then;

/// Create a copy of OwnerProfileState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? saving = null,Object? saved = null,Object? newPhoto = freezed,Object? removePhoto = null,Object? failure = freezed,}) {
  return _then(_OwnerProfileState(
saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,newPhoto: freezed == newPhoto ? _self.newPhoto : newPhoto // ignore: cast_nullable_to_non_nullable
as Uint8List?,removePhoto: null == removePhoto ? _self.removePhoto : removePhoto // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
