# Decisions and open items

## Layout
- `mobile/`: Flutter app. `api/`: Laravel API. `admin/`: Next.js staff dashboard with shadcn/ui.
- `lib/app` holds the app, DI, router, and theme. `lib/core` holds shared code. `lib/features` is feature-first.
- Features with data use `data`, `domain`, and `presentation`. UI-only onboarding has only `presentation`.

## Status
Built: design system, shared components, routing, welcome and policy screens, MVP database schema, authentication, consent records, owner profile, pet creation and editing, photos, per-mode opt-in, health records with private documents and verification, discovery with filters and compatibility explanations, swiping with mutual matching, messaging, in-app and push notifications, reporting, blocking, data export, account deletion, and the admin dashboard.

Not built: breeder verification and screening guidance. Signed-in users land on Discover.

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
- Phone verification is skipped until an SMS provider is chosen.
- Mode-specific details are JSON, defined in `api/app/Support/PetOptions.php`.
- Pet photos start as pending moderation, except in `APP_ENV=local`, where uploads are auto-approved unless `PHOTO_AUTO_APPROVE=false`.
- CRUD features call repositories directly from cubits, without pass-through use cases.

### Discovery
- Each result carries its full detail, which replaces a separate `/recommendations` endpoint.
- Device location is optional. Without it on either side, pets match on the city name. The default radius is 50 km.
- Owners who share only their city are matched on a coarser grid of about 11 km, and their distance is hidden.
- Mode details and health records are shared only by opt-in. Free text, issuers, notes, and owner photos stay private. The one exception is that a spayed or neutered pet is always excluded from breeding.
- Ineligible breeding candidates are hidden. Unknown sex or reproductive status is shown and flagged.
- `eligibility_rules` apply only once reviewed. Supported keys: `min_age_months` and `max_age_months` (`{"months": n}`) and `same_breed_only`. Other keys produce a review warning. Breeding always asks for more information because relatedness can't be assessed.
- Ranking weights are internal and provisional. Playdate favors shared availability and similar activity and size. Companion favors shared temperament and socialization.
- `DemoSeeder` adds local sample owners and pets around Baguio. It fills the admin queues once, so reruns keep decisions made in the dashboard.

### Matching
- Swipes are final and there is no undo. Unmatched pairs stay out of each other's discovery for that mode.
- A swipe rechecks species, blocks, and eligibility, but ignores the viewer's own filters.
- A match is hidden while the other pet is inactive, either side has the mode off, or the pair is no longer eligible. It returns when that changes.
- Likes received stay hidden until they become a match.
- Rerunning `DemoSeeder` makes about half the eligible demo pets like each real pet.

### Messaging and notifications
- Each match has one conversation, created with the first message. Messages are text only.
- Ending or hiding a match closes the chat for both owners. Messages are kept for moderation.
- The app polls every 4 seconds in an open chat and every 8 seconds elsewhere, and pauses in the background.
- Unsent messages live only while the chat is open.
- The owner who didn't complete the match gets an alert. A burst of unread messages produces one alert.
- In-app alerts show once as a banner. There is no notification history or settings screen yet.
- Push uses Firebase Cloud Messaging and never includes message text. It is sent after the response and stays off until configured.
- In `APP_ENV=local`, demo owners send one automatic reply.

### Health records and verification
- Records live inside the pets feature in the app.
- Documents are photos only, re-encoded without metadata. They are served through authenticated routes instead of signed URLs, to the owner and to reviewers.
- Verification is per record and covers only whether the document matches the record's details.
- Other owners see only the source label. Pending and expired reviews show as "Document uploaded", and rejected or revoked ones as "Owner provided".
- Editing a record or its documents resets verification, so a badge never covers content nobody reviewed.
- Expiry is optional and applied when a record is read.
- Owners get an in-app and push alert for each decision. Its text is generic, so the outcome and health details stay off the lock screen.
- Withdrawing consent unshares records and cancels open reviews. Records and past decisions stay until the owner deletes them.
- Reviewers decide in the admin dashboard or with `php artisan verification:review`. Every request, cancellation, and decision is written to `audit_logs`.

### Safety and account
- Blocking hides both owners from each other and permanently ends their matches. The blocked owner isn't told.
- Reports keep a snapshot of the reported owner name, pet, and message, so evidence survives deletion. Abuse reports are marked urgent and email every active moderator and admin except those involved. The email holds only a dashboard link. A failed send is logged and isn't retried.
- Moderators act in the admin dashboard or with `php artisan reports:review`. Actions go to `moderation_actions` and `audit_logs`. Suspensions last until restored.
- Account deletion is immediate and removes the profile, pets, files, consents, matches, and whole conversations. Reports, moderation actions, and audit logs are kept. This policy is provisional.
- Data export is a JSON file sent by email. It includes only the owner's own messages and lists photos and documents without attaching them.

### Admin dashboard
- Moderators handle reports, accounts, pets, and photos. Reviewers handle verifications. Admins do both and read audit logs. Roles are granted only with `php artisan staff:role`.
- The Next.js server makes every API call and keeps the token in an HttpOnly cookie, so the browser never sees it. Sessions last 8 hours and mobile tokens are refused.
- Every action needs a reason and confirmation and is written to `audit_logs`, along with staff logins, role changes, and each view of a health document.
- Accounts, pets, and photos can be moderated without a report. Staff can't act on their own content, and only admins can moderate other staff.
- Rejecting every photo of an active pet returns it to draft.
- Reviewers see documents only for a record's latest request, while the owner consents.

## Acceptance coverage
`api/tests/Feature/AcceptanceTest.php` walks through the spec's MVP criteria in one journey. These tests cover the details:

| Criterion | Covered by |
|---|---|
| Registration, verification, owner profile | `AuthTest`, `ProfileTest::test_owner_profile_and_photo` |
| Multiple pets, independent modes | `ProfileTest::test_pet_lifecycle`, `test_modes_are_independent` |
| Discovery rules | `DiscoveryTest::test_visibility_rules`, `test_location_is_coarsened_and_private`, `test_breeding_gates_and_rules` |
| One match per reciprocal like | `test_mutual_like_creates_one_match` |
| Blocking and match-only messaging | `test_blocking_hides_both_sides_and_ends_matches`, `test_messaging_flow` |
| Private health documents and states | `test_health_documents_and_verification` |
| Compatibility factors and missing information | `test_breeding_gates_and_rules`, `AcceptanceTest` |
| No score shown as clearance | `AcceptanceTest` checks that no score is exposed. The app shows fit labels and a disclaimer. |
| Reporting | `test_reports_and_moderation` |
| Permission-controlled, audited admin actions | `test_admin_access_is_limited_by_role`, `test_admin_moderation`, `test_admin_verification` |
| No exposed coordinates or documents | `test_location_is_coarsened_and_private`, `test_only_shared_data_is_exposed`, `AcceptanceTest` |

`mobile/test/screens_test.dart` checks tap targets, screen reader labels, contrast, large text, and recovery from load errors across the main screens.

## TODO
- Define an escalation process for animal abuse, including response times and who follows up.
- Consider PDF health documents.
- Set up APNs for iOS push (see the README).
- Move push and urgent report emails to a queue with retries, and consider WebSockets for chat, before launch.
- Move photos and health documents to object storage before launch.
- Add two-factor sign-in for staff and forward client IPs from the dashboard, whose logins share one per-IP limit.
- Serve policy text from the server so the accepted version always matches what was shown.
- Replace draft policy copy with counsel-reviewed text.
- Confirm the account deletion retention policy with counsel, and add a deletion path for suspended accounts.
- Replace the interim logo and illustration, and add an app icon.
- Dark theme, after the light theme is stable.

## Open product questions
- Launch area and supported species and breeds.
- Veterinary-reviewed eligibility rules. Until then, show "insufficient data for a breeding assessment".
- Pedigree and breeding history in the MVP (proposed: "Not provided").
- Whether the provisional Companion ranking is the right distinction from Playdate mode.
- Provider for phone and identity verification.
