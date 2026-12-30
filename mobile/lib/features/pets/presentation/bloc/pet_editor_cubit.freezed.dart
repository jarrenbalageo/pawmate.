// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet_editor_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetEditorState {

 PetCatalog? get catalog; Pet get draft; Pet get saved; Map<PetMode, Map<String, Object?>> get details; PetStep get step; bool get busy; bool get done; Failure? get loadFailure; Failure? get failure;
/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetEditorStateCopyWith<PetEditorState> get copyWith => _$PetEditorStateCopyWithImpl<PetEditorState>(this as PetEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetEditorState&&(identical(other.catalog, _this.catalog) || other.catalog == _this.catalog)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&const DeepCollectionEquality().equals(other.details, _this.details)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as PetEditorState;
  return Object.hash(runtimeType,_this.catalog,_this.draft,_this.saved,const DeepCollectionEquality().hash(_this.details),_this.step,_this.busy,_this.done,_this.loadFailure,_this.failure);
}

@override
String toString() {
  final _this = this as PetEditorState;
  return 'PetEditorState(catalog: ${_this.catalog}, draft: ${_this.draft}, saved: ${_this.saved}, details: ${_this.details}, step: ${_this.step}, busy: ${_this.busy}, done: ${_this.done}, loadFailure: ${_this.loadFailure}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $PetEditorStateCopyWith<$Res>  {
  factory $PetEditorStateCopyWith(PetEditorState value, $Res Function(PetEditorState) _then) = _$PetEditorStateCopyWithImpl;
@useResult
$Res call({
 PetCatalog? catalog, Pet draft, Pet saved, Map<PetMode, Map<String, Object?>> details, PetStep step, bool busy, bool done, Failure? loadFailure, Failure? failure
});


$PetCopyWith<$Res> get draft;$PetCopyWith<$Res> get saved;

}
/// @nodoc
class _$PetEditorStateCopyWithImpl<$Res>
    implements $PetEditorStateCopyWith<$Res> {
  _$PetEditorStateCopyWithImpl(this._self, this._then);

  final PetEditorState _self;
  final $Res Function(PetEditorState) _then;

/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? catalog = freezed,Object? draft = null,Object? saved = null,Object? details = null,Object? step = null,Object? busy = null,Object? done = null,Object? loadFailure = freezed,Object? failure = freezed,}) {
  return _then(PetEditorState(
catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as PetCatalog?,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as Pet,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Pet,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as Map<PetMode, Map<String, Object?>>,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as PetStep,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetCopyWith<$Res> get draft {
  
  return $PetCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetCopyWith<$Res> get saved {
  
  return $PetCopyWith<$Res>(_self.saved, (value) {
    return _then(_self.copyWith(saved: value));
  });
}
}


/// Adds pattern-matching-related methods to [PetEditorState].
extension PetEditorStatePatterns on PetEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetEditorState value)  $default,){
final _that = this;
switch (_that) {
case _PetEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _PetEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PetCatalog? catalog,  Pet draft,  Pet saved,  Map<PetMode, Map<String, Object?>> details,  PetStep step,  bool busy,  bool done,  Failure? loadFailure,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetEditorState() when $default != null:
return $default(_that.catalog,_that.draft,_that.saved,_that.details,_that.step,_that.busy,_that.done,_that.loadFailure,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PetCatalog? catalog,  Pet draft,  Pet saved,  Map<PetMode, Map<String, Object?>> details,  PetStep step,  bool busy,  bool done,  Failure? loadFailure,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _PetEditorState():
return $default(_that.catalog,_that.draft,_that.saved,_that.details,_that.step,_that.busy,_that.done,_that.loadFailure,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PetCatalog? catalog,  Pet draft,  Pet saved,  Map<PetMode, Map<String, Object?>> details,  PetStep step,  bool busy,  bool done,  Failure? loadFailure,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _PetEditorState() when $default != null:
return $default(_that.catalog,_that.draft,_that.saved,_that.details,_that.step,_that.busy,_that.done,_that.loadFailure,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _PetEditorState extends PetEditorState {
  const _PetEditorState({this.catalog, this.draft = const Pet(), this.saved = const Pet(),  Map<PetMode, Map<String, Object?>> details = const {}, this.step = PetStep.basics, this.busy = false, this.done = false, this.loadFailure, this.failure}): _details = details,super._();
  

@override final  PetCatalog? catalog;
@override@JsonKey() final  Pet draft;
@override@JsonKey() final  Pet saved;
 final  Map<PetMode, Map<String, Object?>> _details;
@override@JsonKey() Map<PetMode, Map<String, Object?>> get details {
  if (_details is EqualUnmodifiableMapView) return _details;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_details);
}

@override@JsonKey() final  PetStep step;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  bool done;
@override final  Failure? loadFailure;
@override final  Failure? failure;

/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetEditorStateCopyWith<_PetEditorState> get copyWith => __$PetEditorStateCopyWithImpl<_PetEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetEditorState&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.saved, saved) || other.saved == saved)&&const DeepCollectionEquality().equals(other.details, _details)&&(identical(other.step, step) || other.step == step)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.done, done) || other.done == done)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,catalog,draft,saved,const DeepCollectionEquality().hash(_details),step,busy,done,loadFailure,failure);
}

@override
String toString() {
    return 'PetEditorState(catalog: $catalog, draft: $draft, saved: $saved, details: $details, step: $step, busy: $busy, done: $done, loadFailure: $loadFailure, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$PetEditorStateCopyWith<$Res> implements $PetEditorStateCopyWith<$Res> {
  factory _$PetEditorStateCopyWith(_PetEditorState value, $Res Function(_PetEditorState) _then) = __$PetEditorStateCopyWithImpl;
@override @useResult
$Res call({
 PetCatalog? catalog, Pet draft, Pet saved, Map<PetMode, Map<String, Object?>> details, PetStep step, bool busy, bool done, Failure? loadFailure, Failure? failure
});


@override $PetCopyWith<$Res> get draft;@override $PetCopyWith<$Res> get saved;

}
/// @nodoc
class __$PetEditorStateCopyWithImpl<$Res>
    implements _$PetEditorStateCopyWith<$Res> {
  __$PetEditorStateCopyWithImpl(this._self, this._then);

  final _PetEditorState _self;
  final $Res Function(_PetEditorState) _then;

/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? catalog = freezed,Object? draft = null,Object? saved = null,Object? details = null,Object? step = null,Object? busy = null,Object? done = null,Object? loadFailure = freezed,Object? failure = freezed,}) {
  return _then(_PetEditorState(
catalog: freezed == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as PetCatalog?,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as Pet,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Pet,details: null == details ? _self._details : details // ignore: cast_nullable_to_non_nullable
as Map<PetMode, Map<String, Object?>>,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as PetStep,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetCopyWith<$Res> get draft {
  
  return $PetCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of PetEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PetCopyWith<$Res> get saved {
  
  return $PetCopyWith<$Res>(_self.saved, (value) {
    return _then(_self.copyWith(saved: value));
  });
}
}

// dart format on
