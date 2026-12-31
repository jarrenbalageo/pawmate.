// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'safety_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SafetyState {

 List<BlockedAccount>? get accounts; int get page; bool get hasMore; bool get busy; Failure? get loadFailure;/// Goes up whenever a block changes who is visible.
 int get revision;
/// Create a copy of SafetyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SafetyStateCopyWith<SafetyState> get copyWith => _$SafetyStateCopyWithImpl<SafetyState>(this as SafetyState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SafetyState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SafetyState&&const DeepCollectionEquality().equals(other.accounts, _this.accounts)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.revision, _this.revision) || other.revision == _this.revision));
}


@override
int get hashCode {
  final _this = this as SafetyState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.accounts),_this.page,_this.hasMore,_this.busy,_this.loadFailure,_this.revision);
}

@override
String toString() {
  final _this = this as SafetyState;
  return 'SafetyState(accounts: ${_this.accounts}, page: ${_this.page}, hasMore: ${_this.hasMore}, busy: ${_this.busy}, loadFailure: ${_this.loadFailure}, revision: ${_this.revision})';
}


}

/// @nodoc
abstract mixin class $SafetyStateCopyWith<$Res>  {
  factory $SafetyStateCopyWith(SafetyState value, $Res Function(SafetyState) _then) = _$SafetyStateCopyWithImpl;
@useResult
$Res call({
 List<BlockedAccount>? accounts, int page, bool hasMore, bool busy, Failure? loadFailure, int revision
});




}
/// @nodoc
class _$SafetyStateCopyWithImpl<$Res>
    implements $SafetyStateCopyWith<$Res> {
  _$SafetyStateCopyWithImpl(this._self, this._then);

  final SafetyState _self;
  final $Res Function(SafetyState) _then;

/// Create a copy of SafetyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accounts = freezed,Object? page = null,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? revision = null,}) {
  return _then(SafetyState(
accounts: freezed == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<BlockedAccount>?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SafetyState].
extension SafetyStatePatterns on SafetyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SafetyState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SafetyState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SafetyState value)  $default,){
final _that = this;
switch (_that) {
case _SafetyState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SafetyState value)?  $default,){
final _that = this;
switch (_that) {
case _SafetyState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BlockedAccount>? accounts,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  int revision)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SafetyState() when $default != null:
return $default(_that.accounts,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.revision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BlockedAccount>? accounts,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  int revision)  $default,) {final _that = this;
switch (_that) {
case _SafetyState():
return $default(_that.accounts,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.revision);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BlockedAccount>? accounts,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  int revision)?  $default,) {final _that = this;
switch (_that) {
case _SafetyState() when $default != null:
return $default(_that.accounts,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.revision);case _:
  return null;

}
}

}

/// @nodoc


class _SafetyState implements SafetyState {
  const _SafetyState({ List<BlockedAccount>? accounts, this.page = 1, this.hasMore = false, this.busy = false, this.loadFailure, this.revision = 0}): _accounts = accounts;
  

 final  List<BlockedAccount>? _accounts;
@override List<BlockedAccount>? get accounts {
  final value = _accounts;
  if (value == null) return null;
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool busy;
@override final  Failure? loadFailure;
/// Goes up whenever a block changes who is visible.
@override@JsonKey() final  int revision;

/// Create a copy of SafetyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SafetyStateCopyWith<_SafetyState> get copyWith => __$SafetyStateCopyWithImpl<_SafetyState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SafetyState&&const DeepCollectionEquality().equals(other.accounts, _accounts)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.revision, revision) || other.revision == revision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_accounts),page,hasMore,busy,loadFailure,revision);
}

@override
String toString() {
    return 'SafetyState(accounts: $accounts, page: $page, hasMore: $hasMore, busy: $busy, loadFailure: $loadFailure, revision: $revision)';
}


}

/// @nodoc
abstract mixin class _$SafetyStateCopyWith<$Res> implements $SafetyStateCopyWith<$Res> {
  factory _$SafetyStateCopyWith(_SafetyState value, $Res Function(_SafetyState) _then) = __$SafetyStateCopyWithImpl;
@override @useResult
$Res call({
 List<BlockedAccount>? accounts, int page, bool hasMore, bool busy, Failure? loadFailure, int revision
});




}
/// @nodoc
class __$SafetyStateCopyWithImpl<$Res>
    implements _$SafetyStateCopyWith<$Res> {
  __$SafetyStateCopyWithImpl(this._self, this._then);

  final _SafetyState _self;
  final $Res Function(_SafetyState) _then;

/// Create a copy of SafetyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accounts = freezed,Object? page = null,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? revision = null,}) {
  return _then(_SafetyState(
accounts: freezed == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<BlockedAccount>?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
