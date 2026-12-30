# Decisions and open items

## Layout
- `mobile/`: Flutter app. `api/`: Laravel API. `admin/` (Next.js) arrives in a later phase.
- `lib/app` holds the app, DI, router, and theme. `lib/core` holds shared code. `lib/features` is feature-first.
- Features with data use `data`, `domain`, and `presentation`. UI-only onboarding has only `presentation`.

## Status
Built: design system, shared components, routing, welcome and policy screens, MVP database schema, authentication, consent records, owner profile, pet creation and editing, photos, per-mode opt-in, and owner-provided health records.

Not built: Discover, Matches, and Messages. Signed-in users land on My Pets.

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
- `eligibility_rules` starts empty. No veterinary rules are seeded.
- `audit_logs` rejects updates and deletes at the database level.
- Mail is sent synchronously for now. Move it to a queue before launch.

### Owner and pet profiles
- Dogs, cats, and a short sample breed list are seeded. Owners can type a breed that isn't listed.
- Only a city or area and a sharing preference are stored. Device location waits for discovery.
- Phone verification is skipped until an SMS provider is chosen.
- Mode-specific details are JSON, defined in `api/app/Support/PetOptions.php`, and visible only to the owner for now.
- Pet photos start as pending moderation. Discovery must show only approved photos and use a narrower resource than `PetResource`.
- Health records are owner-provided text only. Document upload and verification come later.
- CRUD features call repositories directly from cubits, without pass-through use cases.

## TODO
- Move photos to object storage and add a moderation workflow before launch.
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
