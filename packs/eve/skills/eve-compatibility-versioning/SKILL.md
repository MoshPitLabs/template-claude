---
name: eve-compatibility-versioning
description: Load before pinning or raising the ESI compatibility date, adopting a route released after the pin, or migrating code from versioned paths (/v1/, /latest/, /dev/, /legacy/) or removed endpoints (/status.json, /verify, Swagger 2 specs, static /universe routes).
---

# EVE compatibility and versioning

ESI versions by date, not by path (https://developers.eveonline.com/docs/services/esi/overview/, https://developers.eveonline.com/blog/changing-versions-v42-was-getting-out-of-hand):

- Send `X-Compatibility-Date: YYYY-MM-DD` (or `?compatibility_date=`) on every request. Without one ESI uses the oldest date (2020-01-01). The response header `X-Compatibility-Date` shows the date the request matched. A future date returns 400; the API's date changes at 11:00 UTC.
- A new date is published for breaking changes only: new routes, new required parameters, type changes, renames and removals. Optional parameters, new fields and new enum values arrive under existing dates, so clients must ignore unknown fields and tolerate unknown enum values.
- The list of dates is `GET /meta/compatibility-dates`; the changelog `GET /meta/changelog` groups entries by date with a `type` (for example `new`, `removed`) at dates from 2025-09-26 on (`is_breaking` before).
- Versioned paths (`/v1/…`, `/latest/…`, `/dev/…`, `/legacy/…`) still answer, but all versions are merged and new routes exist only unversioned. Call unversioned paths. CCP aims to keep at least one year of backwards compatibility.

Removed (calls fail; replace them): `/status.json` → `GET /meta/status` (date 2025-11-06 or later); `/swagger.json`, `/latest/swagger.json` and other Swagger 2 specs → `/meta/openapi.json`; `/verify` → `https://login.eveonline.com/v2/oauth/verify` or local JWT validation (`eve-sso-auth`); `GET /route/{origin}/{destination}` → `POST /route/{origin_system_id}/{destination_system_id}` at 2025-09-30; static `/universe/*` routes at 2026-11-19 → the SDE (`eve-static-data`).

Raising the pin (design-gated):

1. Read every changelog entry between the current pin and the target date for the routes the application calls, plus removed scopes (`eve-scopes`).
2. Diff the spec at both dates for those routes (`jq` on `paths[route]`): renamed or removed fields (for example `GET /characters/{character_id}` renamed `title` to `corporation_title` at 2026-06-09; `GET /corporations/{corporation_id}` moved `tax_rate` to `tax_rates.isk` and renamed `faction_id` to `enlisted_faction_id` at 2026-07-21).
3. Update models, re-record fixtures at the new date, run the verification command, and change the pin in `.claude/local/eve.toml` in the same change.

Never mix dates within one client unless an ADR says why; a route released after the pin returns 404 at the pin.
