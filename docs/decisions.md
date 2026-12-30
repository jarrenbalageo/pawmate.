# Decisions and open items

## Layout
- `mobile/`: Flutter app. `api/`: Laravel API. `admin/` (Next.js) arrives in a later phase.
- `lib/app` holds the app, DI, router, and theme. `lib/core` holds shared code. `lib/features` is feature-first.
- Features with data use `data`, `domain`, and `presentation`. UI-only onboarding has only `presentation`.

## Status
Built: design system, shared components, routing, welcome and policy screens, MVP database schema, authentication, and consent records.

Not built: owner profile, pet creation, and every main tab. Signed-in users land on a holding screen.

## Assumptions
- The product name is **Pawmate**, set in `AppBrand` (`lib/core/config/app_config.dart`) and the platform manifests.
- `com.pawmate.pawmate` is a temporary bundle ID.
- Font is Manrope (latin subset, OFL). Icons are Material rounded/outlined.
- Logo and welcome illustration are interim drawings.
- Darker text variants and a stronger control border were added in `app_colors.dart` to meet 4.5:1 and 3:1 contrast. Spec tokens are unchanged.
- `Result<T>` is a sealed class, which avoids a dartz dependency.
- Web is enabled for local preview only.

### Backend and auth
- Email verification and password reset use 6-digit codes, which avoids deep-link setup.
- Consent is collected after email verification. Policy versions live in `api/config/pawmate.php`.
- Registration reveals whether an email is taken. Password reset does not.
- Pedigree, subscription, and breeding-record tables are deferred with their P1 features.
- Mode-specific pet details are stored as JSON until those fields are settled.
- `eligibility_rules` starts empty. No veterinary rules or species are seeded.
- `audit_logs` rejects updates and deletes at the database level.
- Mail is sent synchronously for now. Move it to a queue before launch.

## TODO
- Serve policy text from the server so the accepted version always matches what was shown.
- Replace draft policy copy with counsel-reviewed text.
- Decide retention for consents, reports, and audit logs when accounts are deleted.
- Replace the interim logo and illustration, and add an app icon.
- Dark theme, after the light theme is stable.

## Open product questions
- Launch area and supported species and breeds.
- Veterinary-reviewed eligibility rules. Until then, show "insufficient data for a breeding assessment".
- Pedigree and breeding history in the MVP (proposed: "Not provided").
- Mapping between record sources, verification states, and UI labels.
- Whether ineligible candidates are hidden (proposed) or shown, and whether undo exists (proposed: no).
- How Companion mode differs from Playdate mode.
- Provider for phone and identity verification.
