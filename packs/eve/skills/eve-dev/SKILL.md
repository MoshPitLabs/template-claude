---
name: eve-dev
description: Make a small EVE Online ESI application change directly in senior-engineer and run the repository verification loop, against recorded or mocked ESI responses, until clean.
argument-hint: "<change to make>"
disable-model-invocation: true
context: fork
agent: senior-engineer
---

Direct mode (see "Direct mode" in your instructions). Make this change:

$ARGUMENTS

Read `.claude/local/eve.toml` and the EVE knowledge skill for the topic (`Skills by work type` in `.claude/rules/eve-esi.md`). Verify every new route, field and scope in the ESI spec at the pinned compatibility date (`eve-api-lookups`). Make the smallest coherent change, add or update recorded ESI responses for the routes touched (with `ETag`, `Expires`, `X-Pages` and rate-limit headers, no tokens or unapproved character data), then run the `verify_command` after the final change and fix failures in scope. Make live calls only if `live_access` in the pin allows them: read-only, with the pinned date and User-Agent, at most once per cache period. If the change is design-gated (SSO flow, tokens or the client secret, JWT validation, a new scope, a raised compatibility date, the rate-limit, error-limit or caching layer, a crawler or bulk job, a new storage schema), stop before editing and say it needs the design-gated workflow.

Report the changed paths, the spec source for every new route and scope, the quoted verification result, live calls made with their status and budget headers, the secrets exposure check, and the checks for the user. Do not deploy, publish or touch the application registration.
