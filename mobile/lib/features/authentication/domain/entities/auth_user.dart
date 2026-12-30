import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

@freezed
abstract class PendingConsent with _$PendingConsent {
  const factory PendingConsent({
    required String type,
    required String version,
  }) = _PendingConsent;
}

@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String email,
    required bool emailVerified,
    @Default([]) List<PendingConsent> pendingConsents,
  }) = _AuthUser;
}
