# Decisions and open items

## Layout
- `mobile/`: Flutter app. `api/` (Laravel) and `admin/` (Next.js) arrive in later phases.
- `lib/app` holds the app, DI, router, and theme. `lib/core` holds shared code. `lib/features` is feature-first.
- Features with data use `data`, `domain`, and `presentation`. UI-only onboarding has only `presentation`.

## Phase 1 status
Built: design tokens, light theme, shared components, routing, welcome and policy screens, auth shell.

Not built: backend, sessions, owner profile, pet creation, and every main tab.

## Assumptions
- The product name is **Pawmate**, set in `AppBrand` (`lib/core/config/app_config.dart`) and the platform manifests.
- `com.pawmate.pawmate` is a temporary bundle ID.
- Font is Manrope (latin subset, OFL). Icons are Material rounded/outlined.
- Logo and welcome illustration are interim drawings.
- Darker text variants and a stronger control border were added in `app_colors.dart` to meet 4.5:1 and 3:1 contrast. Spec tokens are unchanged.
- Consent is collected after email verification, following the spec's onboarding order.
- Minimum password length is 8 until the API defines a policy.
- `Result<T>` is a sealed class, which avoids a dartz dependency.
- Web is enabled for local preview only.

## TODO
- Replace `UnavailableAuthRepository` and add a session guard to the router.
- Add a resend-verification endpoint to the API contract.
- Replace draft policy copy with counsel-reviewed text.
- Replace the interim logo and illustration, and add an app icon.
- Dark theme, after the light theme is stable.

## Open product questions
- Launch area and supported species and breeds.
- Veterinary-reviewed eligibility rules. Until then, show "insufficient data for a breeding assessment".
- Pedigree and breeding history in the MVP (proposed: "Not provided").
- Mapping between record sources, verification states, and UI labels.
- Whether ineligible candidates are hidden (proposed) or shown, and whether undo exists (proposed: no).
- How Companion mode differs from Playdate mode.
- API endpoints for consents, account deletion, data export, preferences, species and breeds, push tokens, and phone and identity verification.
