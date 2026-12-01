---
name: eve-release-check
description: Assess an EVE Online ESI application release — compatibility date, scopes against the registration, secrets, request budgets, fixtures and tests, license compliance — before an authorized deploy or publish, without releasing anything.
argument-hint: "[version or tag]"
disable-model-invocation: true
---

Assess release readiness as team-lead for:

$ARGUMENTS

Load `eve-api-lookups`, `eve-scopes` and `eve-compatibility-versioning`. Read `.claude/local/eve.toml` and the changes since the last release tag, then run the read-only checks yourself and quote their results:

- Every ESI request path sends the pinned `X-Compatibility-Date` and the descriptive User-Agent; no versioned or removed paths remain (`rg -n '/(v[0-9]+|latest|dev|legacy)/|status\.json|/verify\b|swagger\.json'`). The changelog since the pin has no breaking change for a route the application calls, or the release raises the pin with re-recorded fixtures.
- Requested scopes equal the pin's `requested_scopes`, each exists in the spec at the pin and is enabled on the registration (the user confirms the registration); new scopes since the last release are listed with their authorization.
- No secret or token in the repository: scan the repository read-only (`rg -nIi 'client_secret|refresh_token|Bearer [A-Za-z0-9._-]{20,}'`) and check `.env*` files are ignored. A PKCE client ships no secret.
- Request budget: scheduled jobs and crawlers sized against each rate-limit group at the pin, with cache reuse; error-limit and 429 handling present.
- Verification after the final source change. If it is missing or predates the last source change, delegate a `/eve-dev`-style run to `senior-engineer`.
- The developer license: no fees or monetization beyond its exceptions, no gambling features, no player tracking without consent.
- Checks only the user can run: an SSO login per client type, write and UI routes with a test character.

Do not tag, push, deploy, publish, rotate secrets or change the application registration. Prepare the version, the changelog entry and the release steps, and release only within explicit user authorization (authorization already given stays valid). Return pass, fail, or unknown for compatibility date, scopes, secrets, budgets, verification, license and user checks, and state whether anything was published. List the manual steps still required.
