import '../../../core/network/api_client.dart';
import '../domain/entities/auth_user.dart';

AuthUser authUserFromJson(Json json) => AuthUser(
  id: json['id'] as String,
  email: json['email'] as String,
  emailVerified: json['email_verified'] as bool,
  pendingConsents: [
    for (final c in (json['pending_consents'] as List).cast<Json>())
      PendingConsent(
        type: c['type'] as String,
        version: c['version'] as String,
      ),
  ],
);

Json consentToJson(PendingConsent consent) => {
  'type': consent.type,
  'version': consent.version,
};
