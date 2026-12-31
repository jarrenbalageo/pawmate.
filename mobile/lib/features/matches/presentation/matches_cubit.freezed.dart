// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matches_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchesState {

 PetMode? get mode; List<PetMatch>? get matches; int get page; bool get hasMore; bool get busy; Failure? get loadFailure; Failure? get actionFailure;
/// Create a copy of MatchesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchesStateCopyWith<MatchesState> get copyWith => _$MatchesStateCopyWithImpl<MatchesState>(this as MatchesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MatchesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchesState&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.matches, _this.matches)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure));
}


@override
int get hashCode {
  final _this = this as MatchesState;
  return Object.hash(runtimeType,_this.mode,const DeepCollectionEquality().hash(_this.matches),_this.page,_this.hasMore,_this.busy,_this.loadFailure,_this.actionFailure);
}

@override
String toString() {
  final _this = this as MatchesState;
  return 'MatchesState(mode: ${_this.mode}, matches: ${_this.matches}, page: ${_this.page}, hasMore: ${_this.hasMore}, busy: ${_this.busy}, loadFailure: ${_this.loadFailure}, actionFailure: ${_this.actionFailure})';
}


}

/// @nodoc
abstract mixin class $MatchesStateCopyWith<$Res>  {
  factory $MatchesStateCopyWith(MatchesState value, $Res Function(MatchesState) _then) = _$MatchesStateCopyWithImpl;
@useResult
$Res call({
 PetMode? mode, List<PetMatch>? matches, int page, bool hasMore, bool busy, Failure? loadFailure, Failure? actionFailure
});




}
/// @nodoc
class _$MatchesStateCopyWithImpl<$Res>
    implements $MatchesStateCopyWith<$Res> {
  _$MatchesStateCopyWithImpl(this._self, this._then);

  final MatchesState _self;
  final $Res Function(MatchesState) _then;

/// Create a copy of MatchesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = freezed,Object? matches = freezed,Object? page = null,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? actionFailure = freezed,}) {
  return _then(MatchesState(
mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode?,matches: freezed == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<PetMatch>?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchesState].
extension MatchesStatePatterns on MatchesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchesState value)  $default,){
final _that = this;
switch (_that) {
case _MatchesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchesState value)?  $default,){
final _that = this;
switch (_that) {
case _MatchesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PetMode? mode,  List<PetMatch>? matches,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchesState() when $default != null:
return $default(_that.mode,_that.matches,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PetMode? mode,  List<PetMatch>? matches,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure)  $default,) {final _that = this;
switch (_that) {
case _MatchesState():
return $default(_that.mode,_that.matches,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PetMode? mode,  List<PetMatch>? matches,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure)?  $default,) {final _that = this;
switch (_that) {
case _MatchesState() when $default != null:
return $default(_that.mode,_that.matches,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure);case _:
  return null;

}
}

}

/// @nodoc


class _MatchesState implements MatchesState {
  const _MatchesState({this.mode,  List<PetMatch>? matches, this.page = 1, this.hasMore = false, this.busy = false, this.loadFailure, this.actionFailure}): _matches = matches;
  

@override final  PetMode? mode;
 final  List<PetMatch>? _matches;
@override List<PetMatch>? get matches {
  final value = _matches;
  if (value == null) return null;
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool busy;
@override final  Failure? loadFailure;
@override final  Failure? actionFailure;

/// Create a copy of MatchesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchesStateCopyWith<_MatchesState> get copyWith => __$MatchesStateCopyWithImpl<_MatchesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchesState&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.matches, _matches)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,const DeepCollectionEquality().hash(_matches),page,hasMore,busy,loadFailure,actionFailure);
}

@override
String toString() {
    return 'MatchesState(mode: $mode, matches: $matches, page: $page, hasMore: $hasMore, busy: $busy, loadFailure: $loadFailure, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class _$MatchesStateCopyWith<$Res> implements $MatchesStateCopyWith<$Res> {
  factory _$MatchesStateCopyWith(_MatchesState value, $Res Function(_MatchesState) _then) = __$MatchesStateCopyWithImpl;
@override @useResult
$Res call({
 PetMode? mode, List<PetMatch>? matches, int page, bool hasMore, bool busy, Failure? loadFailure, Failure? actionFailure
});




}
/// @nodoc
class __$MatchesStateCopyWithImpl<$Res>
    implements _$MatchesStateCopyWith<$Res> {
  __$MatchesStateCopyWithImpl(this._self, this._then);

  final _MatchesState _self;
  final $Res Function(_MatchesState) _then;

/// Create a copy of MatchesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = freezed,Object? matches = freezed,Object? page = null,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? actionFailure = freezed,}) {
  return _then(_MatchesState(
mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PetMode?,matches: freezed == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<PetMatch>?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
