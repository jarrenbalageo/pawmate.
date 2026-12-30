import '../../../core/network/api_client.dart';
import '../../owner_profile/domain/owner_profile.dart';
import '../domain/entities/auth_user.dart';

PendingConsent _consent(Json c) =>
    PendingConsent(type: c['type'] as String, version: c['version'] as String);

AuthUser authUserFromJson(Json json) {
  final profile = json['profile'] as Json?;
  final health = json['health_records_consent'] as Json?;
  return AuthUser(
    id: json['id'] as String,
    email: json['email'] as String,
    emailVerified: json['email_verified'] as bool,
    pendingConsents: [
      for (final c in (json['pending_consents'] as List).cast<Json>())
        _consent(c),
    ],
    healthConsent: health == null ? null : _consent(health),
    healthConsentGranted: health?['granted'] == true,
    profile: profile == null
        ? null
        : OwnerProfile(
            displayName: profile['display_name'] as String,
            city: profile['city_or_service_area'] as String? ?? '',
            precision: LocationPrecision.values.byName(
              profile['location_precision'] as String,
            ),
            identityStatus: profile['identity_status'] as String,
            photoUrl: profile['photo_url'] as String?,
          ),
  );
}

Json consentToJson(PendingConsent consent) => {
  'type': consent.type,
  'version': consent.version,
};
