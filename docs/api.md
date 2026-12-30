# API contract

Base path `/api/v1`. Send `Accept: application/json` and, when signed in, `Authorization: Bearer <token>`.

## Conventions
- Success: `{ "data": ... }` or `204` with no body.
- Lists are paginated: `{ "data": [...], "current_page", "last_page", "per_page", "total" }`.
- Error: `{ "error": { "code", "message", "fields": { "field": "message" }, "request_id" } }`.
- Every response has an `X-Request-Id` header.
- IDs are UUIDs. Ownership always comes from the token.
- Limits: 120 requests/min overall, 10/min per identity on auth routes, 5 code emails/hour per identity.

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

`user` is `{ id, email, email_verified, pending_consents: [{ type, version }] }`.

- Passwords need 8–72 characters with a letter and a number.
- Codes are 6 digits, single use, valid 15 minutes, and lock after 5 wrong tries. Resend cooldown is 60 seconds.
- Tokens expire after 30 days.
- Consent types: `terms`, `privacy`, `community_rules`, `animal_welfare` (required) and `health_records` (optional).

Error codes: `validation_failed`, `invalid_credentials`, `unauthenticated`, `account_restricted`, `email_unverified`, `consent_required`, `invalid_code`, `code_recently_sent`, `policy_outdated`, `consent_not_withdrawable`, `rate_limited`, `not_found`, `forbidden`, `server_error`.

## Planned
All of these require a verified email and current consents (`account:consented`). Request shapes are settled in each phase.

- **Owner and pets:** `PATCH /me`, `GET|POST /pets`, `GET|PATCH|DELETE /pets/{pet}`, `POST /pets/{pet}/photos`, `DELETE /pets/{pet}/photos/{photo}`, `PUT /pets/{pet}/modes/{mode}`, `PUT /pets/{pet}/modes/{mode}/preferences`, `GET /species`, `GET /species/{species}/breeds`
- **Discovery:** `GET /discovery?mode=&pet_id=`, `GET /pets/{pet}/recommendations`, `POST /swipes`, `GET /matches`, `GET /matches/{match}`
- **Messaging:** `GET /conversations`, `GET|POST /conversations/{conversation}/messages`, `POST /conversations/{conversation}/read`, `POST|DELETE /device-tokens`
- **Records:** `GET|POST /pets/{pet}/health-records`, `PATCH /health-records/{record}`, `POST /health-records/{record}/documents`, `POST /pets/{pet}/verification-requests`
- **Safety:** `POST /reports`, `GET|POST /blocks`, `DELETE /blocks/{block}`, `POST /matches/{match}/unmatch`, `DELETE /me`, `POST /me/export`
- **Admin:** `GET /admin/reports`, `PATCH /admin/reports/{report}`, `GET /admin/verifications`, `PATCH /admin/verifications/{verification}`, `GET /admin/audit-logs`
