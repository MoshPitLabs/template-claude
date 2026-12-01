---
name: eve-api-lookups
description: Load before verifying an EVE Online ESI route, parameter, response field, header, scope, corporation role, rate-limit group or cache TTL, or before reading or creating the .claude/local/eve.toml pin — checks the ESI OpenAPI spec at the pinned compatibility date, the changelog and the CCP developer docs.
---

# EVE api lookups

Read `.claude/local/eve.toml` for the pinned compatibility date, the client ID, scopes and User-Agent (template: `references/local-eve-template.toml`). Never put the client secret or a token in it.

Order of sources:

1. The OpenAPI 3.1 spec at the pinned date: `https://esi.evetech.net/meta/openapi.json?compatibility_date=<date>` (an OpenAPI 3.0 variant is `/meta/openapi-3.0.json`). Without the parameter the spec describes the oldest date, 2020-01-01, and omits every newer route. Use the repository's cached copy when `eve.toml` names one and its `info.version` equals the pin. Read with `jq`: `paths`, the route's `parameters`, `responses`, `security` (scopes), `x-required-roles`, `x-rate-limit` (`group`, `max-tokens`, `window-size`), `x-client-cache-ttl`, `x-compatibility-date`; scopes are under `components.securitySchemes.OAuth2.flows.authorizationCode.scopes`.
2. The changelog `GET https://esi.evetech.net/meta/changelog` and the list of dates `GET /meta/compatibility-dates` (send `X-Compatibility-Date`; both are in the `meta` rate-limit group, 150 tokens per 15 minutes — fetch once and reuse).
3. Developer docs and blog for protocol behavior (headers, budgets, SSO, pagination): `references/sources.md`. The API Explorer (https://developers.eveonline.com/api-explorer) shows the same spec.

`jq` recipes, on a saved spec `spec.json`:

```bash
jq '.info.version' spec.json                                   # must equal the pin
jq '.paths["/characters/{character_id}/wallet"].get | {security, "x-rate-limit", "x-client-cache-ttl", "x-required-roles"}' spec.json
jq -r '.paths | keys[] | select(startswith("/markets"))' spec.json
jq -r '.components.securitySchemes.OAuth2.flows.authorizationCode.scopes | keys[]' spec.json
```

Downloading the spec is a live call: fetch it once per date into a scratch or cache directory with the pinned User-Agent, never in a loop. A role with a read-only shell asks `scout` (WebFetch) or uses the cached copy.

Return the exact route, method, parameters, fields and scope with the compatibility date and the JSON path in the spec (or the docs URL), and what is still unverified. Never invent a route, field, header, scope or role to fill a gap; community clients and forum posts are hypotheses until the spec confirms them.
