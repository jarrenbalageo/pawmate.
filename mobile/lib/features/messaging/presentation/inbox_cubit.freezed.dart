// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inbox_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InboxState implements DiagnosticableTreeMixin {

 List<Conversation>? get conversations; int get page; bool get hasMore; bool get busy; Failure? get loadFailure; Failure? get actionFailure; Map<String, int> get unread; ActivityAlert? get alert;/// A tapped push notification waiting for navigation.
 AlertTarget? get opened;
/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxStateCopyWith<InboxState> get copyWith => _$InboxStateCopyWithImpl<InboxState>(this as InboxState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as InboxState;
  properties
    ..add(DiagnosticsProperty('type', 'InboxState'))
    ..add(DiagnosticsProperty('conversations', _this.conversations))..add(DiagnosticsProperty('page', _this.page))..add(DiagnosticsProperty('hasMore', _this.hasMore))..add(DiagnosticsProperty('busy', _this.busy))..add(DiagnosticsProperty('loadFailure', _this.loadFailure))..add(DiagnosticsProperty('actionFailure', _this.actionFailure))..add(DiagnosticsProperty('unread', _this.unread))..add(DiagnosticsProperty('alert', _this.alert))..add(DiagnosticsProperty('opened', _this.opened));
}

@override
bool operator ==(Object other) {
  final _this = this as InboxState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxState&&const DeepCollectionEquality().equals(other.conversations, _this.conversations)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.loadFailure, _this.loadFailure) || other.loadFailure == _this.loadFailure)&&(identical(other.actionFailure, _this.actionFailure) || other.actionFailure == _this.actionFailure)&&const DeepCollectionEquality().equals(other.unread, _this.unread)&&(identical(other.alert, _this.alert) || other.alert == _this.alert)&&(identical(other.opened, _this.opened) || other.opened == _this.opened));
}


@override
int get hashCode {
  final _this = this as InboxState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.conversations),_this.page,_this.hasMore,_this.busy,_this.loadFailure,_this.actionFailure,const DeepCollectionEquality().hash(_this.unread),_this.alert,_this.opened);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as InboxState;
  return 'InboxState(conversations: ${_this.conversations}, page: ${_this.page}, hasMore: ${_this.hasMore}, busy: ${_this.busy}, loadFailure: ${_this.loadFailure}, actionFailure: ${_this.actionFailure}, unread: ${_this.unread}, alert: ${_this.alert}, opened: ${_this.opened})';
}


}

/// @nodoc
abstract mixin class $InboxStateCopyWith<$Res>  {
  factory $InboxStateCopyWith(InboxState value, $Res Function(InboxState) _then) = _$InboxStateCopyWithImpl;
@useResult
$Res call({
 List<Conversation>? conversations, int page, bool hasMore, bool busy, Failure? loadFailure, Failure? actionFailure, Map<String, int> unread, ActivityAlert? alert, AlertTarget? opened
});


$ActivityAlertCopyWith<$Res>? get alert;

}
/// @nodoc
class _$InboxStateCopyWithImpl<$Res>
    implements $InboxStateCopyWith<$Res> {
  _$InboxStateCopyWithImpl(this._self, this._then);

  final InboxState _self;
  final $Res Function(InboxState) _then;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversations = freezed,Object? page = null,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? actionFailure = freezed,Object? unread = null,Object? alert = freezed,Object? opened = freezed,}) {
  return _then(InboxState(
conversations: freezed == conversations ? _self.conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<Conversation>?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as Map<String, int>,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as ActivityAlert?,opened: freezed == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as AlertTarget?,
  ));
}
/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityAlertCopyWith<$Res>? get alert {
    if (_self.alert == null) {
    return null;
  }

  return $ActivityAlertCopyWith<$Res>(_self.alert!, (value) {
    return _then(_self.copyWith(alert: value));
  });
}
}


/// Adds pattern-matching-related methods to [InboxState].
extension InboxStatePatterns on InboxState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxState value)  $default,){
final _that = this;
switch (_that) {
case _InboxState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxState value)?  $default,){
final _that = this;
switch (_that) {
case _InboxState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Conversation>? conversations,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure,  Map<String, int> unread,  ActivityAlert? alert,  AlertTarget? opened)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxState() when $default != null:
return $default(_that.conversations,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure,_that.unread,_that.alert,_that.opened);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Conversation>? conversations,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure,  Map<String, int> unread,  ActivityAlert? alert,  AlertTarget? opened)  $default,) {final _that = this;
switch (_that) {
case _InboxState():
return $default(_that.conversations,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure,_that.unread,_that.alert,_that.opened);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Conversation>? conversations,  int page,  bool hasMore,  bool busy,  Failure? loadFailure,  Failure? actionFailure,  Map<String, int> unread,  ActivityAlert? alert,  AlertTarget? opened)?  $default,) {final _that = this;
switch (_that) {
case _InboxState() when $default != null:
return $default(_that.conversations,_that.page,_that.hasMore,_that.busy,_that.loadFailure,_that.actionFailure,_that.unread,_that.alert,_that.opened);case _:
  return null;

}
}

}

/// @nodoc


class _InboxState extends InboxState with DiagnosticableTreeMixin {
  const _InboxState({ List<Conversation>? conversations, this.page = 1, this.hasMore = false, this.busy = false, this.loadFailure, this.actionFailure,  Map<String, int> unread = const {}, this.alert, this.opened}): _conversations = conversations,_unread = unread,super._();
  

 final  List<Conversation>? _conversations;
@override List<Conversation>? get conversations {
  final value = _conversations;
  if (value == null) return null;
  if (_conversations is EqualUnmodifiableListView) return _conversations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool busy;
@override final  Failure? loadFailure;
@override final  Failure? actionFailure;
 final  Map<String, int> _unread;
@override@JsonKey() Map<String, int> get unread {
  if (_unread is EqualUnmodifiableMapView) return _unread;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_unread);
}

@override final  ActivityAlert? alert;
/// A tapped push notification waiting for navigation.
@override final  AlertTarget? opened;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxStateCopyWith<_InboxState> get copyWith => __$InboxStateCopyWithImpl<_InboxState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InboxState'))
    ..add(DiagnosticsProperty('conversations', conversations))..add(DiagnosticsProperty('page', page))..add(DiagnosticsProperty('hasMore', hasMore))..add(DiagnosticsProperty('busy', busy))..add(DiagnosticsProperty('loadFailure', loadFailure))..add(DiagnosticsProperty('actionFailure', actionFailure))..add(DiagnosticsProperty('unread', unread))..add(DiagnosticsProperty('alert', alert))..add(DiagnosticsProperty('opened', opened));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxState&&const DeepCollectionEquality().equals(other.conversations, _conversations)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.loadFailure, loadFailure) || other.loadFailure == loadFailure)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&const DeepCollectionEquality().equals(other.unread, _unread)&&(identical(other.alert, alert) || other.alert == alert)&&(identical(other.opened, opened) || other.opened == opened));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_conversations),page,hasMore,busy,loadFailure,actionFailure,const DeepCollectionEquality().hash(_unread),alert,opened);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InboxState(conversations: $conversations, page: $page, hasMore: $hasMore, busy: $busy, loadFailure: $loadFailure, actionFailure: $actionFailure, unread: $unread, alert: $alert, opened: $opened)';
}


}

/// @nodoc
abstract mixin class _$InboxStateCopyWith<$Res> implements $InboxStateCopyWith<$Res> {
  factory _$InboxStateCopyWith(_InboxState value, $Res Function(_InboxState) _then) = __$InboxStateCopyWithImpl;
@override @useResult
$Res call({
 List<Conversation>? conversations, int page, bool hasMore, bool busy, Failure? loadFailure, Failure? actionFailure, Map<String, int> unread, ActivityAlert? alert, AlertTarget? opened
});


@override $ActivityAlertCopyWith<$Res>? get alert;

}
/// @nodoc
class __$InboxStateCopyWithImpl<$Res>
    implements _$InboxStateCopyWith<$Res> {
  __$InboxStateCopyWithImpl(this._self, this._then);

  final _InboxState _self;
  final $Res Function(_InboxState) _then;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversations = freezed,Object? page = null,Object? hasMore = null,Object? busy = null,Object? loadFailure = freezed,Object? actionFailure = freezed,Object? unread = null,Object? alert = freezed,Object? opened = freezed,}) {
  return _then(_InboxState(
conversations: freezed == conversations ? _self._conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<Conversation>?,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,loadFailure: freezed == loadFailure ? _self.loadFailure : loadFailure // ignore: cast_nullable_to_non_nullable
as Failure?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,unread: null == unread ? _self._unread : unread // ignore: cast_nullable_to_non_nullable
as Map<String, int>,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as ActivityAlert?,opened: freezed == opened ? _self.opened : opened // ignore: cast_nullable_to_non_nullable
as AlertTarget?,
  ));
}

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActivityAlertCopyWith<$Res>? get alert {
    if (_self.alert == null) {
    return null;
  }

  return $ActivityAlertCopyWith<$Res>(_self.alert!, (value) {
    return _then(_self.copyWith(alert: value));
  });
}
}

// dart format on
