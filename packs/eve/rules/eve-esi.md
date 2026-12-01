# EVE Online ESI rules

Synced from `template-claude` (`packs/eve/`). Fills the extension points of `.claude/rules/team.md` for repositories that build applications on the EVE Online ESI (EVE Swagger Interface) and EVE SSO. Project specifics belong in this repository's `CLAUDE.md` or `.claude/local/`.

## Intake

- Read `.claude/local/eve.toml`: application client ID, registered callback URL(s), the scopes the application registration allows and the ones the code requests, the pinned compatibility date, the User-Agent, where the client secret and refresh tokens live (a location, never the value), the fixture directory and the lint, test and verify commands. If it is missing, create it from `.claude/skills/eve-api-lookups/references/local-eve-template.toml` and fill it from the repository's configuration; ask the user for anything only the developer portal shows.
- Locate the ESI client layer: where requests are built (headers, compatibility date, User-Agent), where tokens are refreshed and stored, how caching, rate-limit and error-limit headers are handled, and the recorded ESI responses the tests use.
- Read the relevant architecture records (`docs/adr/`), and the ESI changelog entries (`GET https://esi.evetech.net/meta/changelog`) for every route in scope between the pinned compatibility date and the newest one.
- For lookups that read a lot (the OpenAPI spec, the changelog, several developer docs pages), delegate to `scout` and carry its citations into `Verified routes so far`.

## Tier triggers

`design-gated` when the work touches the SSO flow (authorization request, `state`, PKCE, code exchange, the client secret), token storage, refresh or revocation, JWT validation, adding a scope (any scope; a write scope such as `esi-mail.send_mail.v1`, `esi-fittings.write_fittings.v1`, `esi-ui.*`, `esi-characters.write_contacts.v1`, `esi-fleets.write_fleet.v1` or `esi-calendar.respond_calendar_events.v1` always), raising the pinned compatibility date, the rate-limit, error-limit or caching layer, a crawler or scheduler that requests many pages, regions or characters, or a new storage schema for ESI data. Any of those also rules out `minor`. A new read route on an existing pattern, display or formatting changes stay `minor` when no scope, pin or request-volume change comes with them.

`security-engineer` joins (see `Specialists`) whenever the work touches the SSO flow, tokens, the client secret, JWT validation, scopes, or stores other players' authenticated data (wallets, assets, mail, location).

## Hard-stop triggers

A route, field, header, scope or rate-limit group that cannot be found in the ESI OpenAPI spec at the pinned compatibility date (return it with the sources checked and continue independent work); reading, printing, committing or copying the client secret, an access token or a refresh token (into code, fixtures, logs, the tracker or a report); adding a scope to the application registration or to the requested scope list without explicit user authorization; any live call that writes (`POST`, `PUT`, `DELETE` other than the read-only `POST /universe/names`, `POST /universe/ids`, `POST /characters/affiliation`, `POST /route/{origin_system_id}/{destination_system_id}`, `POST /characters/{character_id}/cspa` and the asset `names`/`locations` lookups) or that uses a real character's token; a response saying the application or IP is banned from ESI (it points to EVE Online support: stop all ESI calls and hand the user that response; never work around a ban, which CCP answers with further action up to a permanent ban of all the user's accounts); a change that bypasses ESI caching, spreads requests over extra IPs, applications or characters to escape limits, or otherwise conflicts with the EVE Developer License Agreement, EVE Online EULA or Terms of Service (commercial use, paywalled or donor-gated features for cash, gambling, tracking players without consent, client automation, botting, macros or input broadcasting, or real-money trading of ISK, items or accounts) — a refusal, not a design question; publishing or deploying a release, or touching production secrets, without scope authorization. Authorization already given stays valid.

## Brief domain fields

```text
  Compatibility date: <pinned X-Compatibility-Date from .claude/local/eve.toml, and whether this work raises it>
  Routes: <method path — rate-limit group or "error limit only", cache TTL, pagination: X-Pages | cursor | from_id | none>
  Scopes: <scopes the routes need, and which are new to the application, or "none">
  Corporation roles: <x-required-roles of the routes, or "none">
  Token handling: <SSO, refresh, storage or validation touched, or "none">
  Request volume: <expected calls per 15 minutes per group and bucket key, or "one-off">
  Fixtures: <recorded responses added or refreshed, and the compatibility date they were recorded at>
  Verification: <command, normally the verify_command in .claude/local/eve.toml>
  Live access authorized: <read-only public calls, a test character, or "none">
  Verified routes so far: <route or field — spec at compatibility date, or docs URL>
```

`Constraints` always names the client ID, callback URL, requested scopes, compatibility date and User-Agent that must not change, and the token store location. `Acceptance` names the checks that apply from `Acceptance evidence`.

## Domain rules

- Every request sends `X-Compatibility-Date: <pinned date>` (or the `compatibility_date` query parameter where headers cannot be set) and User-Agent information: the application name and version and an email address (both "strongly preferred"), optionally a source URL, Discord username or EVE character (`AppName/1.2.3 (contact@example.com; +https://github.com/org/repo)`). A plugin or a library-based client lists its products narrow to broad and always names the code that generates the request (`PluginName/1.2.3 (…) AppName/1.2.3 LibraryName/1.2.3`). Browser code sends `X-User-Agent` (Chromium drops `User-Agent` from fetch requests); only a client that cannot set headers uses the URL-encoded `user_agent` query parameter. The date states when the application's ESI implementation was last updated or reviewed; without one ESI uses the oldest available date (2020-01-01 as of 2026-12-01), where newer routes return 404. Send the pin, never a date in the future (400) or below the minimum CCP announces in dev blogs; the API's date changes at 11:00 UTC. Source: https://developers.eveonline.com/docs/services/esi/overview/, https://developers.eveonline.com/docs/services/esi/best-practices/.
- Call unversioned paths (`/status`, not `/v1/status/` or `/latest/status/`). Versioned paths still answer but new routes exist only under compatibility dates. The Swagger 2 specs, `/status.json`, `/verify`, `/versions/` and `/diff/` are removed; the spec is `https://esi.evetech.net/meta/openapi.json?compatibility_date=<date>` and route health is `GET /meta/status`. `eve-compatibility-versioning`.
- The spec at the pinned date is the authority for routes, parameters, fields, scopes (`components.securitySchemes.OAuth2`), corporation roles (`x-required-roles`), rate-limit groups (`x-rate-limit`) and cache TTLs (`x-client-cache-ttl`). Never invent a route, header, field, scope or role; a forum post, a community library or an older ESI client is a hypothesis until the spec confirms it.
- Budgets: routes with rate limiting (the spec's `x-rate-limit`; not all routes yet) spend tokens from a bucket per rate-limit group and user (`<applicationID>:<characterID>` for authenticated calls, `<sourceIP>` or `<sourceIP>:<applicationID>` otherwise) over a floating window (15 minutes for every group at 2026-11-19): 2XX costs 2, 3XX 1, 4XX 5 (not 429), 5XX 0. A 429 carries `Retry-After`; honor it (some routes also return 429 from a server-side limiter without rate-limit headers). Routes without rate limiting are under the older error limit: at most 100 non-2xx/3xx responses in a fixed one-minute window, after which ESI returns 420 on all routes, rate-limited ones included, until `X-ESI-Error-Limit-Reset`. A response carries either the `X-Ratelimit-*` or the `X-ESI-Error-Limit-*` headers; read whichever is present, slow down as the remainder nears zero, spread requests instead of bursting every window, and back off instead of retrying in a loop. Ignoring these signals can get the application banned. `eve-rate-limits-caching`.
- Respect the cache: do not request a resource again before it expires, send `If-None-Match` with the stored `ETag` (a 304 costs 1 token instead of 2), never add cache-busting parameters. Circumventing ESI caching can get the application banned. Prefer `Cache-Control` over `Expires` on routes with event-based invalidation. POST routes send no cache headers.
- Paginate as the route declares: `page` with the `X-Pages` header, `before`/`after`/`limit` cursors on newer routes, `from_id` on wallet transactions. Do not invent page counts or parallelize past the budget.
- SSO: authorization code flow only, through the `/v2/oauth/*` endpoints from `https://login.eveonline.com/.well-known/oauth-authorization-server`. Web servers keep the client secret server-side; desktop, mobile and browser apps use PKCE (`S256`) and ship no secret. Always send and check `state`. Use one of CCP's "Log in with EVE Online" button images for the login button. Validate every access token as a JWT: signature against the SSO JWKS (key chosen by the token's `kid` and `alg`), `iss` one of the SSO issuers, `aud` containing both the client ID and `"EVE Online"`, `exp`, and the character from `sub` (`CHARACTER:EVE:<id>`). Store the refresh token returned by every refresh, replacing the old one. `eve-sso-auth`.
- Secrets: the client secret, access tokens and refresh tokens never appear in the repository, fixtures, logs, error messages, the tracker or a report. They live in the secret store `.claude/local/eve.toml` names; agents never read or edit it (`.env`, `.env.local` and the per-environment `.env.*` files and token caches are denied to Read, Edit and Write; a committed `.env.example` with placeholder values stays readable). Request only the scopes the feature needs; every scope must also be enabled on the application in the developer portal.
- Static data (types, groups, systems, regions, stations and similar) comes from the SDE: `https://sde.evetech.net/tranquility/latest/` or the zip downloads. The static `/universe/*` routes are removed at compatibility date 2026-11-19. Do not crawl ESI for data the SDE has. Images come from the image server (`https://images.evetech.net/{category}/{id}/{variation}`), which applications may use directly as a CDN. `eve-static-data`.
- Market and bulk data: fetch only the regions, structures and pages the feature uses, at most once per cache period. `eve-market-and-bulk`.
- Licensing, IP and policy: under the EVE Developer License Agreement (https://developers.eveonline.com/license-agreement), applications must be non-commercial and non-profit. The only permitted monetization exceptions (§4.4) are in-game currency (ISK) payments, unobtrusive general advertisements, and voluntary cash donations solely to offset hosting/maintenance costs — cash donations must never unlock features or gate access (only ISK may gate access; §4.2, §4.4(b)). Gambling, tracking players without express consent, scamming and denial of service are forbidden (§1.13, §2.3). Client automation, botting, macros, input broadcasting and real-money trading (buying or selling ISK, items or accounts for real money) are also forbidden under the EVE Online EULA (https://support.eveonline.com/hc/en-us/articles/8413329735580-EVE-Online-End-User-License-Agreement), Botting policy (https://support.eveonline.com/hc/en-us/articles/7370802950172-Botting) and RMT policy (https://support.eveonline.com/hc/en-us/articles/7370633552284-Real-Money-Trading-RMT). Any feature that conflicts with these rules is a refusal hard stop.
- CCP proprietary notices and developer obligations (https://developers.eveonline.com/license-agreement): retain the required CCP notice substantially as `© 2014 CCP hf. All rights reserved. "EVE", "EVE Online", "CCP", and all related logos and images are trademarks or registered trademarks of CCP hf.` (§7.1); never combine the EVE logo or other CCP marks with other marks, names or symbols without CCP's prior written consent (§7.3); never represent the developer or application as CCP or an agent of CCP (§2.7). Comply with applicable privacy and data-protection laws when storing player data (§9.5), and keep a valid, monitored developer contact email with CCP (failing to respond within 24 hours of the last of three consecutive CCP emails over ten days allows suspension/termination; Preamble, §6.3).
- An ESI defect (a route that disagrees with its spec, a missing feature) goes to the user as a proposed issue for https://github.com/esi/esi-issues, not into a workaround that spends more requests.
- An unverifiable route or scope is a hard stop, never a `TODO(verify)` left in code.

## Skills by work type

Load before touching the file or deciding the topic:

| Work | Skill |
|---|---|
| Route, parameter, field or header research, the spec and changelog, the `eve.toml` pin | `eve-api-lookups` |
| SSO flows, PKCE, client secret, JWT validation, token refresh, storage and revocation | `eve-sso-auth` |
| Choosing, adding or removing scopes; corporation roles | `eve-scopes` |
| Rate limits, error limit, caching headers, conditional requests, pagination, retries | `eve-rate-limits-caching` |
| Compatibility dates, raising the pin, migrating from versioned routes or removed endpoints | `eve-compatibility-versioning` |
| Types, systems, regions, dogma and other static data; the SDE; images | `eve-static-data` |
| Market orders, prices, history, structure markets, any crawler or scheduled bulk fetch | `eve-market-and-bulk` |

## Verification

Verify each route, parameter, response field, scope, corporation role and rate-limit group you introduce against the ESI OpenAPI spec at the pinned compatibility date (`eve-api-lookups`), and each protocol fact (headers, budgets, SSO behavior) against a developers.eveonline.com docs page or CCP developer blog post. Record the route with the date, or the URL. Routes already used in the project at the same compatibility date count as verified, as do the entries under `Verified routes so far`.

## Dev loop

1. Read the relevant code, the client layer and the spec entry for each route at the pinned date.
2. Edit files with Edit/Write. Add or update recorded ESI responses (fixtures) for the routes touched, with headers that matter (`ETag`, `Expires`, `X-Pages`, `X-Ratelimit-*`, `X-ESI-Error-Limit-*`), recorded at the pinned compatibility date. Scrub character names, IDs and tokens the user did not approve; a fixture never contains an `Authorization` header or a refresh token.
3. Run the `verify_command` from `.claude/local/eve.toml` (lint and the test suite against fixtures or mocks) after the final change. Tests cover the error paths that matter: 304, 420, 429 with `Retry-After`, 5XX, expired tokens and a rotated refresh token.
4. Live calls only when `Live access authorized` allows them, only read-only public routes (or a test character the user named), with the pinned date and User-Agent, at most once per cache period, and never in a loop. Quote the status, `X-Ratelimit-*` and `X-ESI-Error-Limit-*` values in the report.
5. SSO logins with a real account and checks in the EVE client (UI routes, mail, fittings) need the user: list them unless the user reports results.
6. Fix failures within scope and loop until clean or blocked.

Fixtures and mocks do not prove ESI behavior at a newer date. `verify-gate.sh` has no ESI rule: the verification command stays your responsibility, and a shell call that is not that command never counts as verification.

`/eve-dev` runs `senior-engineer` in direct mode. A request that hits a `Tier trigger` stops before editing and points to the core tier workflow.

## Design checklist

1. Read the affected code, the client layer and prior ADRs.
2. Load the skill for the decision (`eve-sso-auth`, `eve-scopes`, `eve-rate-limits-caching`, `eve-compatibility-versioning`, `eve-market-and-bulk`, `eve-static-data`).
3. Verify every route, field, scope and role the design names in the spec at the pinned date (see `Verification`), and the changelog between the pin and the newest date.
4. Check: token lifecycle (issue, validate, refresh with rotation, revoke, re-consent when scopes change), secret placement per client type, the request budget per rate-limit group and bucket key at peak load, error-limit behavior when ESI degrades (`/meta/status`), cache reuse and conditional requests, pagination consistency (pages from one cache generation), downtime handling, data retention and privacy/data-deletion compliance for other players' data, and compliance with the developer license.
5. The ADR names the routes, scopes, compatibility date, budgets and storage the implementer will touch. Record decisions in `docs/adr/`, not progress files.

## Review checklist

- Requests without the pinned `X-Compatibility-Date` or without a descriptive User-Agent; versioned or removed paths (`/v1/`, `/latest/`, `/status.json`, `/verify`, Swagger 2 specs, static `/universe/*` routes past 2026-11-19).
- Routes, fields or scopes absent from the spec at the pinned date; a scope requested that the feature does not use.
- Secrets or tokens in code, fixtures, logs, exceptions or test output; a client secret shipped in a desktop, mobile or browser client.
- JWT accepted without signature, `iss`, `aud` (client ID and `"EVE Online"`) or `exp` checks; `state` not checked; refresh token not replaced after a refresh.
- Rate-limit and error-limit headers ignored; retries without backoff; 429 without honoring `Retry-After`; requests made before `Expires`; cache-busting; no `If-None-Match`.
- `X-Pages` or cursor pagination handled wrongly (page counts assumed, pages mixed across cache generations, cursor duplicates not deduplicated).
- Crawlers that fetch more regions, structures or characters than the feature needs.
- A source diff without verification evidence from the final source state is `conditional`; fixture tests are distinct from live behavior.

## Lookups

Load `eve-api-lookups`. Prefer the spec at the pinned date (`https://esi.evetech.net/meta/openapi.json?compatibility_date=<date>`, or the repository's cached copy named in `.claude/local/eve.toml`) and `jq`, then the changelog (`/meta/changelog`), then the developer docs (https://developers.eveonline.com/docs/) and the developer blog (https://developers.eveonline.com/blog). The API Explorer is https://developers.eveonline.com/api-explorer. Docs source: https://github.com/esi/esi-docs.

## Acceptance evidence

- Successful verification (lint, tests against fixtures) after the final relevant change, quoted.
- Each new route listed with its compatibility date, scope, corporation roles, rate-limit group and cache TTL from the spec.
- New scopes, a raised compatibility date or a changed token flow listed, with the user's authorization.
- No secret or token in the diff, fixtures or logs (a read-only scan of the diff, quoted).
- Live and in-client checks still outstanding (SSO login, write routes, UI routes) go to the user as pass, fail, or not run with the reason.

## Domain report fields

| Agent | Fields |
|---|---|
| `senior-engineer` | `Verification: <quoted lint and test result>`; `Compatibility date:`; `Routes and scopes added:`; `Live calls made: <route, status, rate-limit and error-limit headers, or none>`; `Secrets exposure check:`; `Published: no` |
| `staff-engineer` | `Scope, token and request-budget impact:` |
| `team-lead` | `Verification reached (lint / tests / live / by user):`; `Scopes or compatibility date changed:`; `Published: yes \| no`; `Checks for you:` |
| `sdet`, `distinguished-engineer` | as `senior-engineer` for the code they change |
| `security-engineer` | `SSO flow, token storage, JWT validation and scope minimality reviewed:` |
| `project-manager`, `scout`, `ux-designer` | none |

## Workflows

`/eve-dev` (senior-engineer, direct mode), `/eve-review` (staff-engineer), `/eve-release-check`, `/eve-handoff` (team-lead).
