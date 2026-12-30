// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthFormState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFormState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFormState()';
}


}

/// @nodoc
class $AuthFormStateCopyWith<$Res>  {
$AuthFormStateCopyWith(AuthFormState _, $Res Function(AuthFormState) __);
}


/// Adds pattern-matching-related methods to [AuthFormState].
extension AuthFormStatePatterns on AuthFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthFormIdle value)?  idle,TResult Function( AuthFormSubmitting value)?  submitting,TResult Function( AuthFormSuccess value)?  success,TResult Function( AuthFormFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthFormIdle() when idle != null:
return idle(_that);case AuthFormSubmitting() when submitting != null:
return submitting(_that);case AuthFormSuccess() when success != null:
return success(_that);case AuthFormFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthFormIdle value)  idle,required TResult Function( AuthFormSubmitting value)  submitting,required TResult Function( AuthFormSuccess value)  success,required TResult Function( AuthFormFailure value)  failure,}){
final _that = this;
switch (_that) {
case AuthFormIdle():
return idle(_that);case AuthFormSubmitting():
return submitting(_that);case AuthFormSuccess():
return success(_that);case AuthFormFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthFormIdle value)?  idle,TResult? Function( AuthFormSubmitting value)?  submitting,TResult? Function( AuthFormSuccess value)?  success,TResult? Function( AuthFormFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AuthFormIdle() when idle != null:
return idle(_that);case AuthFormSubmitting() when submitting != null:
return submitting(_that);case AuthFormSuccess() when success != null:
return success(_that);case AuthFormFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  submitting,TResult Function( String email)?  success,TResult Function( Failure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthFormIdle() when idle != null:
return idle();case AuthFormSubmitting() when submitting != null:
return submitting();case AuthFormSuccess() when success != null:
return success(_that.email);case AuthFormFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  submitting,required TResult Function( String email)  success,required TResult Function( Failure failure)  failure,}) {final _that = this;
switch (_that) {
case AuthFormIdle():
return idle();case AuthFormSubmitting():
return submitting();case AuthFormSuccess():
return success(_that.email);case AuthFormFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  submitting,TResult? Function( String email)?  success,TResult? Function( Failure failure)?  failure,}) {final _that = this;
switch (_that) {
case AuthFormIdle() when idle != null:
return idle();case AuthFormSubmitting() when submitting != null:
return submitting();case AuthFormSuccess() when success != null:
return success(_that.email);case AuthFormFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class AuthFormIdle implements AuthFormState {
  const AuthFormIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFormIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFormState.idle()';
}


}




/// @nodoc


class AuthFormSubmitting implements AuthFormState {
  const AuthFormSubmitting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFormSubmitting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthFormState.submitting()';
}


}




/// @nodoc


class AuthFormSuccess implements AuthFormState {
  const AuthFormSuccess(this.email);
  

 final  String email;

/// Create a copy of AuthFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthFormSuccessCopyWith<AuthFormSuccess> get copyWith => _$AuthFormSuccessCopyWithImpl<AuthFormSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFormSuccess&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode {
    return Object.hash(runtimeType,email);
}

@override
String toString() {
    return 'AuthFormState.success(email: $email)';
}


}

/// @nodoc
abstract mixin class $AuthFormSuccessCopyWith<$Res> implements $AuthFormStateCopyWith<$Res> {
  factory $AuthFormSuccessCopyWith(AuthFormSuccess value, $Res Function(AuthFormSuccess) _then) = _$AuthFormSuccessCopyWithImpl;
@useResult
$Res call({
 String email
});




}
/// @nodoc
class _$AuthFormSuccessCopyWithImpl<$Res>
    implements $AuthFormSuccessCopyWith<$Res> {
  _$AuthFormSuccessCopyWithImpl(this._self, this._then);

  final AuthFormSuccess _self;
  final $Res Function(AuthFormSuccess) _then;

/// Create a copy of AuthFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(AuthFormSuccess(
null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthFormFailure implements AuthFormState {
  const AuthFormFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of AuthFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthFormFailureCopyWith<AuthFormFailure> get copyWith => _$AuthFormFailureCopyWithImpl<AuthFormFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFormFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'AuthFormState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AuthFormFailureCopyWith<$Res> implements $AuthFormStateCopyWith<$Res> {
  factory $AuthFormFailureCopyWith(AuthFormFailure value, $Res Function(AuthFormFailure) _then) = _$AuthFormFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$AuthFormFailureCopyWithImpl<$Res>
    implements $AuthFormFailureCopyWith<$Res> {
  _$AuthFormFailureCopyWithImpl(this._self, this._then);

  final AuthFormFailure _self;
  final $Res Function(AuthFormFailure) _then;

/// Create a copy of AuthFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(AuthFormFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
