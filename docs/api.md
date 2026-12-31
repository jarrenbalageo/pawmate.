# API contract

Base path `/api/v1`. Send `Accept: application/json` and, when signed in, `Authorization: Bearer <token>`.

## Conventions
- Success: `{ "data": ... }` or `204` with no body.
- Lists are paginated: `{ "data": [...], "current_page", "last_page", "per_page", "total" }`. Admin lists use their own shape.
- Error: `{ "error": { "code", "message", "fields": { "field": "message" }, "request_id" } }`.
- Every response has an `X-Request-Id` header.
- IDs are UUIDs, except species and breeds. Ownership always comes from the token.
- Limits: 120 requests/min overall, 20 photo uploads/min, 20 location updates/hour, 10/min per identity on auth routes, 5 code emails/hour per identity.

## Implemented

| Method | Path | Body | Result |
|---|---|---|---|
| POST | `/auth/register` | `email`, `password`, `device_name?` | 201 `{ token, user }` |
| POST | `/auth/login` | `email`, `password`, `device_name?` | 200 `{ token, user }` |
| POST | `/auth/logout` | | 204 |
| POST | `/auth/forgot-password` | `email` | 202, same for unknown emails |
| POST | `/auth/reset-password` | `email`, `code`, `password` | 204, revokes all tokens |
| POST | `/auth/verify-email` | `code` | 200 `user` |
| POST | `/auth/resend-verification` | | 202 |
| GET | `/me` | | 200 `user` |
| GET | `/consents` | | 200 consent history |
| POST | `/consents` | `consents: [{ type, version }]` | 200 `user` |
| DELETE | `/consents/{type}` | | 200 `user`, optional types only |

`user` is `{ id, email, email_verified, pending_consents: [{ type, version }], health_records_consent: { type, version, granted }, profile }`.
`profile` is null until set up, then `{ display_name, city_or_service_area, location_precision, identity_status, photo_url }`.

- Passwords need 8–72 characters with a letter and a number.
- Codes are 6 digits, single use, valid 15 minutes, and lock after 5 wrong tries. Resend cooldown is 60 seconds.
- Tokens expire after 30 days.
- Consent types: `terms`, `privacy`, `community_rules`, `animal_welfare` (required) and `health_records` (optional).

Error codes: `validation_failed`, `invalid_credentials`, `unauthenticated`, `account_restricted`, `email_unverified`, `consent_required`, `invalid_code`, `code_recently_sent`, `policy_outdated`, `consent_not_withdrawable`, `profile_required`, `profile_incomplete`, `pet_limit`, `pet_suspended`, `photo_limit`, `record_limit`, `health_consent_required`, `document_limit`, `document_required`, `verification_exists`, `pet_not_discoverable`, `candidate_unavailable`, `already_swiped`, `incorrect_password`, `rate_limited`, `not_found`, `forbidden`, `server_error`.

### Owner and pets
These require a verified email and current consents (`account:consented`). Every pet route is owner-only.

| Method | Path | Body | Result |
|---|---|---|---|
| PATCH | `/me` | `display_name`, `city_or_service_area`, `location_precision?` (`city` or `approximate`) | 200 `user` |
| GET | `/me/photo` | | JPEG |
| POST | `/me/photo` | multipart `photo` | 200 `user` |
| DELETE | `/me/photo` | | 200 `user` |
| GET | `/pet-options` | | 200 `{ species, options, modes, details, filters, max_photos }` |
| GET | `/pets` | | 200 all own pets, unpaginated |
| POST | `/pets` | `name`, other pet fields optional | 201 `pet` (draft) |
| GET | `/pets/{pet}` | | 200 `pet` |
| PATCH | `/pets/{pet}` | any pet field, `profile_status?` (`active` or `paused`) | 200 `pet` |
| DELETE | `/pets/{pet}` | | 204 |
| POST | `/pets/{pet}/photos` | multipart `photo` | 201 `pet` |
| GET | `/pets/{pet}/photos/{photo}` | `?size=thumb` optional | JPEG |
| DELETE | `/pets/{pet}/photos/{photo}` | | 200 `pet` |
| PUT | `/pets/{pet}/location` | `latitude`, `longitude` | 200 `pet` |
| PUT | `/pets/{pet}/modes/{mode}` | `is_active?`, `share_details?`, `details?` | 200 `pet` |
| DELETE | `/pets/{pet}/modes/{mode}` | | 200 `pet` |

- Pet fields: `name`, `species_id`, `breed_id` or free-text `breed_name`, `sex`, `date_of_birth`, `age_confidence`, `size_category`, `city_or_service_area`, `temperament_tags` (up to 5), `activity_level`, `bio`. Allowed values come from `/pet-options`.
- `pet` also includes `has_location`, `profile_status`, `completeness`, `missing_fields`, `photos`, `modes`, and `health_records`. See `api/app/Http/Resources/PetResource.php`.
- A pet can be activated only when `missing_fields` is empty. An active pet that loses a required field returns to `draft`.
- Modes are `breeding`, `playdate`, and `companion`. `details` replaces the whole set for that mode.
- Photos: JPEG, PNG, or WebP, up to 5 MB and 200–6000 px per side. They are re-encoded as JPEG without metadata. Photo URLs are relative to the base path and need the token.
- Limits: 10 pets per owner, 6 photos and 50 health records per pet.
- Location is rounded to 0.01° (about 1 km) before storage and is never returned.
- `share_details` defaults to false.

### Health records
Same access rules as pets. Every route returns the `pet`, except document downloads.

| Method | Path | Body | Result |
|---|---|---|---|
| POST | `/pets/{pet}/health-records` | `record_type`, `name`, `recorded_on?`, `issuer?`, `notes?` | 201 `pet` |
| DELETE | `/pets/{pet}/health-records/{record}` | | 200 `pet` |
| PATCH | `/health-records/{record}` | any record field, `share_summary?` | 200 `pet` |
| POST | `/health-records/{record}/documents` | multipart `photo` | 201 `pet` |
| GET | `/health-records/{record}/documents/{document}` | | JPEG, not cached |
| DELETE | `/health-records/{record}/documents/{document}` | | 200 `pet` |
| POST | `/pets/{pet}/verification-requests` | `health_record_id` | 201 `pet` |

- A record includes `source` (`owner_provided`, `document_uploaded`, `professionally_verified`), `verification_status` (`not_submitted`, `submitted`, `under_review`, `verified`, `rejected`, `expired`, `revoked`), `documents: [{ id, url }]`, and `review: { scope, reason, decided_at, expires_at }` or null.
- Documents follow the photo rules, up to 3 per record. Deleting a record or pet deletes its files.
- A verification request needs a document. One open or approved request is allowed per record.
- Changing a record's details or documents resets verification. Changing `share_summary` does not.
- `share_summary` defaults to false. Candidates show only `id`, `record_type`, `name`, `recorded_on`, and `source`, which is `owner_provided` after a rejection or revocation.
- Everything except viewing, deleting, and unsharing needs `health_records` consent. Withdrawing it unshares all records and cancels open requests.
- Reviewers decide through the [admin routes](#admin) or `php artisan verification:review`.

### Discovery
Requires `account:consented`.

| Method | Path | Body | Result |
|---|---|---|---|
| GET | `/discovery?pet_id=&mode=&page=` | | 200 paginated candidates, plus `preferences` and `default_distance_km` |
| GET | `/discovery/pets/{pet}/photos/{photo}` | `?size=thumb` optional | JPEG, approved photos only |
| PUT | `/pets/{pet}/modes/{mode}/preferences` | `max_distance_km?`, `min_age_months?`, `max_age_months?`, `filters?` | 200 preferences |

- `filters` holds `breed_ids` and the mode's keys from `/pet-options`, each a list. `PUT` replaces all preferences.
- A candidate includes its public details, shared records, and `compatibility: { status, factors, warnings, disclaimer }`. See `api/app/Http/Resources/CandidateResource.php`.
- `status` is `profile_fit`, `more_info`, or `vet_review`. `distance_km` is rounded, and null unless the other owner shares approximate distance.

Pets already swiped or matched in that mode are left out, so fetch page 1 again for more.

### Matching
Requires `account:consented`.

| Method | Path | Body | Result |
|---|---|---|---|
| POST | `/swipes` | `pet_id`, `target_pet_id`, `mode`, `action` (`like` or `pass`) | 200 `{ action, match }` |
| GET | `/matches?mode=&page=` | | 200 paginated matches, newest first |
| GET | `/matches/{match}` | | 200 `match` |
| POST | `/matches/{match}/unmatch` | | 204 |

- `match` is `{ id, mode, matched_at, pet: { id, name }, candidate }`. `POST /swipes` returns null unless the like is mutual.
- Swipes are final. Repeating the same action is safe; a different one returns `already_swiped`.

### Messaging and notifications
Requires `account:consented`. Conversations are addressed by match id and return `not_found` once the match ends or is hidden.

| Method | Path | Body | Result |
|---|---|---|---|
| GET | `/conversations?page=` | | 200 paginated matches, each with `last_message` and `unread`, most recent activity first |
| GET | `/conversations/{match}/messages?before=` | | 200 `{ data, has_more }`, 30 messages, newest first |
| POST | `/conversations/{match}/messages` | `body` (up to 2000 characters), `client_id` (UUID) | 201 `message`, or 200 when `client_id` was already used |
| POST | `/conversations/{match}/read` | | 204 |
| GET | `/notifications` | | 200 `{ alerts, unread }`, with `unread` mapping match ids to counts |
| POST | `/notifications/read` | `ids?` | 204. Without `ids`, marks all read |
| POST | `/device-tokens` | `token`, `platform` (`android` or `ios`) | 204 |
| DELETE | `/device-tokens` | | 204, removes this session's device |

- `message` is `{ id, client_id, body, mine, read, sent_at }`. `client_id` is null on received messages. `before` takes a message id.
- Sending is limited to 30 messages a minute.
- An alert is `{ id, type, match_id, title, body, created_at }`. `type` is `new_match` or `new_message`. Push notifications carry `type` and `match_id`.
- A `review_decided` alert carries `pet_id` and `record_id` in place of `match_id`, in push too. It is sent when a record is verified, rejected, or revoked, and its text names neither the record nor the outcome.
- `token` is the device's Firebase Installation ID. It belongs to the session that registered it and is removed on logout.

### Safety and account
Reporting and blocking require `account:consented`. `subject_type` and `subject_id` name what the user is looking at, and the server finds the owner behind it.

| Method | Path | Body | Result |
|---|---|---|---|
| POST | `/reports` | `subject_type` (`pet`, `match`, `message`), `subject_id`, `reason`, `details?`, `block?` | 201 `{ id, status }`, or 200 when one is already open |
| GET | `/blocks?page=` | | 200 paginated `{ id, display_name, blocked_at }` |
| POST | `/blocks` | `subject_type` (`pet`, `match`), `subject_id` | 201 block, or 200 when already blocked |
| DELETE | `/blocks/{block}` | | 204 |
| POST | `/me/export` | | 204, emails a JSON file. Requires `account:verified` |
| DELETE | `/me` | `password` | 204. Works before verification or consent |

- `reason` is `animal_abuse`, `harassment`, `scam`, `fake_profile`, `inappropriate`, `spam`, or `other`. `animal_abuse` is urgent and emails active moderators and admins. Reports are limited to 20 an hour.
- Only visible pets, the user's own matches, and messages they received can be reported.
- Blocking ends every match between the two owners. Unblocking doesn't restore them.
- Moderators act through the [admin routes](#admin) or `php artisan reports:review`.

### Admin
These require a token from `/admin/login`. Tokens from `/auth/login` get 401, and a role without the permission gets 403. Moderators have `moderate`, reviewers have `verify`, and admins have both plus `audit`.

| Method | Path | Permission | `status` filter | `action` values |
|---|---|---|---|---|
| POST | `/admin/login` | | | |
| POST | `/admin/logout` | any | | |
| GET | `/admin/me` | any | | |
| GET | `/admin/overview` | any | | |
| GET, PATCH | `/admin/reports[/{report}]` | `moderate` | `open`, `urgent`, `resolved`, `dismissed` | `dismiss`, `suspend_pet`, `suspend_account`, `ban_account`, `restore` |
| GET, PATCH | `/admin/accounts[/{account}]` | `moderate` | `active`, `suspended`, `banned` | `suspend_account`, `ban_account`, `restore` |
| GET, PATCH | `/admin/pets[/{pet}]` | `moderate` | `draft`, `active`, `paused`, `suspended` | `suspend_pet`, `restore` |
| GET, PATCH | `/admin/photos[/{photo}]` | `moderate` | `pending`, `approved`, `rejected` | `approve_photo`, `reject_photo` |
| GET | `/admin/photos/{photo}/file?size=thumb` | `moderate` | | |
| GET, PATCH | `/admin/verifications[/{verification}]` | `verify` | `open`, `verified`, `rejected`, `revoked`, `expired` | `verified`, `rejected`, `revoked` |
| GET | `/admin/verifications/{verification}/documents/{document}` | `verify` | | |
| GET | `/admin/audit-logs` | `audit` | `moderation`, `verification`, `staff`, `account` | |

- Login takes `email` and `password` and returns `{ token, expires_at, user }`. The token lasts 8 hours. `user` is `{ id, email, role, permissions }`.
- `/admin/overview` returns only the counts the role can see: `urgent_reports`, `open_reports`, `pending_photos`, `pending_verifications`.
- Lists take `q`, `status`, and `page` and return `{ "data": [...], "meta": { "page", "last_page", "total" } }`.
- Details and photos include `actions`, the ones available now. A single photo has no GET route. File URLs are relative to `/admin`.
- Every PATCH takes `action` and `reason` (up to 1000 characters) and returns the updated item. Approving a verification also takes `expires?` (`Y-m-d`, after today).
- Documents are available only for a record's latest request while the owner consents. Each view is logged.
- Error codes: `forbidden`, `report_closed`, `action_unavailable`, `verification_closed`, `health_consent_required`.
