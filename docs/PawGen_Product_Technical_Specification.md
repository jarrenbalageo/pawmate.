# PawGen — Product & Technical Specification
**Version:** 1.0  
**Date:** December 30, 2026  
**Status:** MVP planning document  
**Working name:** PawGen (renameable)

## 1. Product vision

PawGen is a pet matchmaking platform whose primary purpose is to help responsible pet owners discover potential breeding partners using structured compatibility guidance. Its secondary purpose is to connect pets for playdates and companionship.

The product borrows the simple discovery interaction of swipe-based dating apps, but the matching logic must be purpose-built for animal welfare. A swipe or compatibility score is not proof that two animals are medically, genetically, behaviorally, or reproductively suitable for mating.

**Positioning:** Responsible breeding starts with better information.

## 2. Product goals

1. Help owners discover relevant potential breeding partners.
2. Make health, age, breed, pedigree, and relatedness information visible and understandable.
3. Encourage veterinary review before any breeding decision.
4. Support playdate and companion discovery as separate modes.
5. Build trust through owner identity checks, pet-record verification, reporting, and moderation.
6. Provide a polished, animated, mobile-first experience.

### Non-goals for the MVP

- Diagnosing disease or predicting offspring health.
- Certifying an animal as safe to breed.
- Replacing veterinarians, genetic laboratories, kennel clubs, or official pedigree registries.
- Automatically recommending a mating date or administering reproductive advice.
- Facilitating animal sales, puppy/kitten auctions, or unmoderated commercial breeding.
- Claiming that an algorithm can guarantee healthy offspring.

## 3. Target users

### Primary
- Responsible pet owners considering planned breeding.
- Experienced breeders seeking additional discovery and record-management tools.
- Owners seeking a suitable stud or dam, subject to veterinary guidance.

### Secondary
- Owners looking for compatible playmates.
- Owners seeking socialization and companionship opportunities.
- Veterinary clinics or qualified professionals participating in record verification.

### Initial market assumptions
Launch with a limited geographic market and a small set of supported species/breeds. Validate demand and local animal-welfare, privacy, and breeding regulations before expanding. Do not imply that all species or breeds have the same screening requirements.

## 4. Core product modes

### 4.1 Breeding
Primary mode. Users discover potential partners based on declared preferences and structured pet information. Results should show:
- Basic profile fit (species, breed, location, age range).
- Health-document status and the exact records supplied.
- Pedigree completeness and known relatedness, where data is available.
- Missing information and reasons a result is limited.
- Clear warnings that a match score is not veterinary clearance.

### 4.2 Playdate
Secondary mode. Prioritize location, size compatibility, energy level, temperament, social preferences, vaccination information, and owner availability. Avoid guaranteeing that animals will get along.

### 4.3 Companion
Secondary mode. Help owners find compatible social companions. Make it clear that owners must supervise introductions and assess animal behavior.

Each mode has its own filters, profile prompts, ranking logic, and safety messaging. A pet's participation in one mode must not automatically opt it into another.

## 5. MVP scope

### P0 — required for first release
- Email/password registration and login.
- Owner profile and basic identity/contact verification.
- Create, edit, pause, and delete pet profiles.
- Multiple pet photos with moderation/reporting.
- Species, breed, sex, age/date of birth, location radius, size, temperament, activity level.
- Mode selection: breeding, playdate, companion.
- Swipe-like discovery with accessible Like and Pass controls.
- Mutual match creation.
- In-app messaging for matched owners.
- Search filters and distance-based discovery.
- Basic explainable compatibility summary.
- Health-record metadata and document upload, with verification status.
- Report, block, unmatch, and account deletion.
- Admin moderation dashboard.
- Push notifications for matches and messages.
- Privacy settings and consent flows.
- Audit trail for verification and moderation actions.

### P1 — after MVP validation
- Pedigree/ancestry records and relationship warnings.
- Breed-specific screening checklist maintained with veterinary advisers.
- Verified breeder profile and professional credentials.
- Appointment or clinic referral links.
- Breeding history and litter outcome records.
- Playdate scheduling and event discovery.
- Premium subscriptions and profile boosts, with safeguards against paid placement overriding safety eligibility.

### Explicitly defer
- Automated genetic diagnosis.
- AI image-based breed or health diagnosis.
- Automated heat-cycle or mating-date advice.
- Public display of sensitive veterinary documents.
- Unverified pedigree claims presented as fact.

## 6. User journeys

### 6.1 Owner onboarding
1. Register and verify email.
2. Accept terms, privacy notice, community rules, and animal-welfare policy.
3. Create owner profile and choose location-sharing precision.
4. Add a pet.
5. Select intended mode(s).
6. Complete mode-specific profile fields.
7. Add available health records and consent to their processing.
8. View profile completeness and missing-information checklist.
9. Enter discovery only after required minimum fields are completed.

### 6.2 Breeding discovery
1. Select Breeding mode.
2. Select a pet and confirm it is active for discovery.
3. Set species/breed, distance, age-range, and other filters.
4. Browse candidate cards.
5. Open a detailed profile to review health-record status, pedigree data, and compatibility explanation.
6. Like or pass.
7. On mutual like, create a match and notify both owners.
8. Owners discuss details and arrange independent veterinary consultation.
9. Record outcome only if both parties consent.

### 6.3 Playdate discovery
1. Select Playdate mode.
2. Choose pet and availability.
3. Browse nearby pets using temperament, activity, size, and distance.
4. Mutual like opens chat.
5. Owners arrange a public, suitable meeting location and agree on supervision.

### 6.4 Safety and moderation
Users can report a profile, message, image, or interaction. Blocking immediately hides profiles and prevents further messaging. Reports enter a moderation queue with status, evidence, and an audit trail.

## 7. Pet profile data model

### Required common fields
- `id`
- `owner_id`
- `name`
- `species`
- `breed_id` or `breed_name` (including mixed/unknown)
- `sex` (including unknown/not disclosed where appropriate)
- `date_of_birth` or estimated age with confidence indicator
- `size_category`
- `city_or_service_area`
- `discovery_location` (coarse/approximate; never public exact coordinates)
- `temperament_tags`
- `activity_level`
- `bio`
- `photos`
- `active_modes`
- `profile_status`
- `created_at`, `updated_at`

### Breeding-specific fields
- Reproductive status and relevant history, voluntarily supplied.
- Pedigree source, registration identifier where applicable, and document status.
- Health screening entries: screening name, result category, date, issuing professional/lab, document reference, verification state, expiry/review date if applicable.
- Known hereditary conditions and family history, where documented.
- Previous breeding history, if voluntarily disclosed.
- Veterinary clearance status, date, professional/clinic reference, scope, and expiry/review date.

Do not infer a health result from an uploaded image or user-entered text. Distinguish `owner_provided`, `document_uploaded`, and `professionally_verified`.

### Playdate/companion fields
- Socialization experience.
- Comfortable with dogs/cats/other animals (owner-reported).
- Energy and play style.
- Size/strength considerations.
- Known triggers or handling notes, with privacy controls.
- Availability and preferred meeting radius.

### Owner fields
- Display name.
- Email and phone verification state.
- General location.
- Profile photo (optional).
- Identity verification state (not publicly exposing identity documents).
- Terms/policy acceptance timestamps.
- Account status and moderation flags.

## 8. Compatibility and ranking engine

### 8.1 Principles
- Use a transparent rules-based engine first; do not require an LLM.
- Separate hard eligibility/safety checks from ranking.
- Never convert missing data into a positive result.
- Do not show a single percentage as a medical or genetic probability.
- Show the factors considered, missing information, and limitations.
- Keep species-specific and breed-specific rules configurable and reviewed by qualified veterinary advisers.
- If reliable screening standards are not configured for a breed, show “insufficient data for a breeding assessment” rather than inventing a score.

### 8.2 Breeding eligibility gates
A candidate should be excluded or prominently flagged when:
- Species differs.
- Either pet is not the required sex for the owner's selected breeding intent.
- Either pet is below a configured, professionally reviewed maturity threshold.
- Either pet is marked spayed/neutered or otherwise unavailable for breeding.
- A known serious contraindication is recorded by a qualified professional.
- The pair is known to be too closely related under a validated pedigree rule.
- Required local policy or platform welfare rules are not met.

Unknown or unverified data must be labelled as unknown, not treated as a pass. The app should direct owners to a veterinarian for assessment.

### 8.3 Ranking after gates
For eligible or review-needed candidates, rank by:
- Species/breed preference fit.
- Geographic distance.
- Completeness and recency of relevant health records.
- Pedigree information availability and relatedness assessment.
- Owner preferences.

Do not score temperament as a proxy for genetic suitability. Do not let location, popularity, paid boosts, or photo engagement outweigh welfare-related warnings.

### 8.4 Result presentation
Use labels such as:
- `Profile fit` — preference and profile alignment only.
- `More information needed` — relevant records are missing or unverified.
- `Veterinary review recommended` — professional assessment is needed.
- `Potential relatedness concern` — pedigree data indicates a possible concern.
- `Not eligible` — a configured platform rule excludes this candidate.

Avoid “92% genetically compatible” or similar claims. If a numeric score is used for discovery ranking, label it “Profile fit” and explain that it is not a health, fertility, or offspring-outcome prediction.

### 8.5 Example pseudocode

```text
function evaluateBreedingCandidate(petA, petB, rules):
    if petA.species != petB.species:
        return EXCLUDED("Different species")

    gates = runConfiguredEligibilityChecks(petA, petB, rules)

    if gates.hasConfirmedDisqualifier:
        return EXCLUDED(gates.explanations)

    warnings = gates.unknowns + gates.reviewRequired

    ranking = rankProfileFit(
        preferences,
        breedPreference,
        distance,
        recordCompleteness,
        pedigreeDataAvailability
    )

    return RESULT(
        profileFit = ranking,
        status = warnings.isEmpty ? "Profile fit" : "More information needed",
        explanations = ranking.factors,
        warnings = warnings,
        disclaimer = "Not veterinary or genetic clearance"
    )
```

## 9. Suggested database entities

Use PostgreSQL with PostGIS for proximity queries.

- `users`
- `owner_profiles`
- `pets`
- `pet_photos`
- `species`
- `breeds`
- `pet_modes`
- `pet_preferences`
- `health_records`
- `health_record_documents`
- `pedigree_records`
- `pedigree_relationships` (only where supported by reliable data)
- `veterinary_verifications`
- `swipes`
- `matches`
- `conversations`
- `messages`
- `message_attachments`
- `reports`
- `blocks`
- `moderation_actions`
- `notifications`
- `consents`
- `audit_logs`
- `subscriptions` (later)
- `breeding_records` (later, consent-based)

### Key constraints
- One swipe per user/pet/mode/target pet, with updates allowed according to product rules.
- A match requires reciprocal likes in the same mode.
- Unique match pair per mode, regardless of swipe direction.
- Blocking invalidates discovery and messaging access.
- Health documents must be private by default.
- Store verification status separately from document upload status.
- Use soft deletion only where legally and operationally appropriate; honor valid deletion requests and retention obligations.

## 10. API outline

Base path: `/api/v1`

### Authentication
- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/logout`
- `POST /auth/forgot-password`
- `POST /auth/reset-password`
- `POST /auth/verify-email`

### Owner and pets
- `GET /me`
- `PATCH /me`
- `GET /pets`
- `POST /pets`
- `GET /pets/{pet}`
- `PATCH /pets/{pet}`
- `DELETE /pets/{pet}`
- `POST /pets/{pet}/photos`
- `DELETE /pets/{pet}/photos/{photo}`

### Discovery and matching
- `GET /discovery?mode=breeding&pet_id=...`
- `GET /pets/{pet}/recommendations`
- `POST /swipes`
- `GET /matches`
- `GET /matches/{match}`

### Messaging
- `GET /conversations`
- `GET /conversations/{conversation}/messages`
- `POST /conversations/{conversation}/messages`
- `POST /conversations/{conversation}/read`

### Records and verification
- `GET /pets/{pet}/health-records`
- `POST /pets/{pet}/health-records`
- `PATCH /health-records/{record}`
- `POST /health-records/{record}/documents`
- `POST /pets/{pet}/verification-requests`

### Safety
- `POST /reports`
- `POST /blocks`
- `DELETE /blocks/{block}`
- `POST /matches/{match}/unmatch`

### Admin
- `GET /admin/reports`
- `PATCH /admin/reports/{report}`
- `GET /admin/verifications`
- `PATCH /admin/verifications/{verification}`
- `GET /admin/audit-logs`

Use pagination, validation, authorization policies, rate limits, request IDs, and consistent error envelopes. Never trust a client-supplied owner ID; derive ownership from the authenticated session.

## 11. Recommended architecture

### Mobile
- Flutter
- BLoC/Cubit for state management
- GoRouter for navigation
- Dio for API communication
- Freezed/json_serializable for immutable models
- Cached image loading with moderation-aware placeholders
- Rive/Lottie for selected animations; Flutter animations for gesture and transition control

### Backend
- Laravel REST API
- PostgreSQL + PostGIS
- Laravel Reverb or another authenticated WebSocket service for chat
- Queue workers for notifications, image processing, and moderation workflows
- Private object storage for health documents
- Firebase Cloud Messaging for push notifications

### Admin web
- Next.js, TypeScript, Tailwind CSS, shadcn/ui
- Role-based access control
- Verification and moderation queues
- Audit history

### Deployment
Keep development, staging, and production separated. Use encrypted secrets, automated backups, database migrations, error monitoring, structured logs, and a documented restore process.

## 12. Security, privacy, and compliance

- Apply least-privilege authorization to every pet, message, and document endpoint.
- Encrypt traffic in transit and sensitive data at rest.
- Store health documents in private storage with short-lived signed access URLs.
- Do not expose exact home coordinates. Use approximate distance or area.
- Obtain explicit consent for processing pet health records and any owner personal data.
- Provide privacy notice, retention policy, account deletion, and data access/correction workflows.
- Add rate limits, spam detection, image moderation, and abuse reporting.
- Keep immutable or tamper-evident audit records for administrative access and verification decisions.
- Restrict access to veterinary documents to the owner and authorized reviewers.
- Review Philippine data-protection requirements and applicable animal-welfare, veterinary, and local breeding regulations with qualified counsel before launch.
- Provide an emergency escalation process for credible animal abuse reports.

## 13. Admin and verification workflow

Verification states:
- `not_submitted`
- `submitted`
- `under_review`
- `verified`
- `rejected`
- `expired`
- `revoked`

Admin reviewers must record:
- Reviewer ID.
- Decision and reason.
- Evidence reviewed.
- Timestamp.
- Any expiry or re-verification date.

A platform verification badge means only that the stated document or identity check was reviewed within the defined scope. It must not imply a blanket guarantee of health, pedigree authenticity, or breeding suitability.

## 14. Analytics and success metrics

Track privacy-conscious, aggregate metrics:
- Onboarding completion.
- Pet profile completion.
- Discovery-to-like rate.
- Mutual match rate.
- Match-to-conversation rate.
- Active users by mode and region.
- Health-record completion and verification turnaround.
- Report rate and moderation resolution time.
- Retention by mode.

Do not optimize solely for swipe volume or match count. Include welfare and trust metrics, such as verified-record coverage, safety reports, and repeat policy violations.

## 15. Acceptance criteria for MVP

- A user can register, verify email, and create an owner profile.
- An owner can create and manage multiple pet profiles.
- A pet can opt into breeding, playdate, or companion mode independently.
- Discovery respects mode, species, location, and configured eligibility rules.
- A user can like/pass and a reciprocal like creates one match.
- Blocking prevents discovery and messaging between the parties.
- Only matched owners can message each other.
- Health documents are private and have explicit verification states.
- Compatibility explanations identify factors and missing information.
- No UI presents a profile-fit score as genetic or veterinary clearance.
- Users can report profiles and messages.
- Admin actions are permission-controlled and audited.
- Exact home coordinates and private documents are never exposed publicly.

## 16. Cursor implementation instructions

Build incrementally. Do not generate the entire application in one pass.

1. Inspect the repository and report its current framework, conventions, and existing modules.
2. Propose a folder structure and implementation plan before modifying files.
3. Establish design tokens, routing, authentication shell, and reusable components.
4. Implement database migrations and API contracts.
5. Implement owner and pet profile flows.
6. Implement discovery and mode-specific filters.
7. Implement swipe interactions and reciprocal matching.
8. Implement messaging and notifications.
9. Implement health-record privacy and verification states.
10. Implement reporting, blocking, and admin moderation.
11. Add tests, seed data, loading/error/empty states, and accessibility checks.

For each phase:
- Keep TypeScript/Dart types explicit.
- Validate all inputs on the server.
- Add unit and integration tests.
- Include loading, empty, offline, and error states.
- Avoid placeholder functionality that appears production-ready.
- Document assumptions and TODOs.
- Never fabricate veterinary standards or genetic rules; make these configurable and require expert review.

## 17. Product disclaimer

PawGen helps owners discover and organize information about potential pet matches. It does not provide veterinary advice, genetic counselling, fertility assessment, or a guarantee of healthy offspring. Owners must consult a qualified veterinarian and comply with applicable laws and animal-welfare standards before breeding.
