---
name: eve-compatibility-versioning
description: Load before pinning or raising the ESI compatibility date, adopting a route released after the pin, or migrating code from versioned paths (/v1/, /latest/, /dev/, /legacy/) or removed endpoints (/status.json, /verify, Swagger 2 specs, static /universe routes).
---

# EVE compatibility and versioning

ESI versions by date, not by path (https://developers.eveonline.com/docs/services/esi/overview/, https://developers.eveonline.com/blog/changing-versions-v42-was-getting-out-of-hand):

- Send `X-Compatibility-Date: YYYY-MM-DD` (or `?compatibility_date=` where custom headers cannot be set) on every request. It means "this application's ESI implementation was updated or reviewed at this date – give me the API behavior as it was at that date". Without one ESI uses the oldest available date (2020-01-01 as of 2026-12-01). The response header `X-Compatibility-Date` shows the date the request matched.
- Any date from the minimum up to the API's current date is valid, not only the dates `/meta/compatibility-dates` lists (those mark where behavior changed). The date cannot be in the future (400) or below the minimum; CCP announces a raised minimum in dev blogs. The API's date changes at 11:00 UTC, so today's API date is `now() - 11 hours` (UTC).
- Always under a new date: new routes; added or changed required request parameters; type changes of request parameters, response fields or response headers; removed request parameters; removed response fields, response headers or enum values. Always under existing dates: new optional request parameters and new response fields, response headers or enum values — so clients must ignore unknown fields and headers and tolerate unknown enum values at the pinned date.
- The list of dates is `GET /meta/compatibility-dates`; the changelog `GET /meta/changelog` groups entries by date; requested with a compatibility date of 2025-09-26 or later each entry has a `type` (`new`, `changed`, `breaking`, `removed`), with an older date an `is_breaking` flag.
- Versioned paths (`/v1/…`, `/latest/…`, `/dev/…`, `/legacy/…`) still answer, but all versions are merged and new routes exist only unversioned. Call unversioned paths. CCP aims to keep at least one year of backwards compatibility.

Removed (calls fail; replace them): `/status.json` → `GET /meta/status` (date 2025-11-06 or later); `/swagger.json`, `/latest/swagger.json` and other Swagger 2 specs → `/meta/openapi.json`; `/verify` → local JWT validation against the SSO JWKS (`eve-sso-auth`; CCP deprecated the verify-endpoint pattern in https://developers.eveonline.com/blog/sso-endpoint-deprecations-2 — do not call `/v2/oauth/verify`); `GET /route/{origin}/{destination}` → `POST /route/{origin_system_id}/{destination_system_id}` at 2025-09-30; static `/universe/*` routes at 2026-11-19 → the SDE (`eve-static-data`).

Raising the pin (design-gated):

1. Read every changelog entry between the current pin and the target date for the routes the application calls, plus removed scopes (`eve-scopes`).
2. Diff the spec at both dates for those routes (`jq` on `paths[route]`): renamed or removed fields (for example `GET /characters/{character_id}` renamed `title` to `corporation_title` at 2026-06-09; `GET /corporations/{corporation_id}` moved `tax_rate` to `tax_rates.isk` and renamed `faction_id` to `enlisted_faction_id` at 2026-07-21).
3. Update models, re-record fixtures at the new date, run the verification command, and change the pin in `.claude/local/eve.toml` in the same change. The new pin may be any reviewed date up to today's API date; a listed date is the usual choice because it names the behavior the review covered.

If the minimum date rises past the pin (announced in a dev blog), requests at the pin stop being valid: raise the pin before that day.

Never mix dates within one client unless an ADR says why; a route released after the pin returns 404 at the pin.
