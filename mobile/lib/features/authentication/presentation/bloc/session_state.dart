import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/auth_user.dart';

part 'session_state.freezed.dart';

@freezed
sealed class SessionState with _$SessionState {
  const factory SessionState.loading() = SessionLoading;
  const factory SessionState.signedOut() = SignedOut;
  const factory SessionState.signedIn(AuthUser user) = SignedIn;
  const factory SessionState.failure(Failure failure) = SessionFailure;
}
