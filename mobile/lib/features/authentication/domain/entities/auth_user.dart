import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../owner_profile/domain/owner_profile.dart';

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
    OwnerProfile? profile,
    PendingConsent? healthConsent,
    @Default(false) bool healthConsentGranted,
  }) = _AuthUser;
}
