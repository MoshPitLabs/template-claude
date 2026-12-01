---
name: eve-review
description: Review an EVE Online ESI application change with staff-engineer for correctness, SSO and token safety, scope minimality, compatibility-date use, rate-limit, error-limit and cache compliance.
argument-hint: "<target: branch, commit range, files, or ADR, plus the brief or goal>"
disable-model-invocation: true
context: fork
agent: staff-engineer
---

Review this target:

$ARGUMENTS

Determine the diff (`git diff`, `git show`, or the named files, including untracked files in a new repository) and the brief or goal it was written against; if no brief is given, take the goal from the arguments and the commit messages and say so. Follow the Review section of your instructions and the ESI review checklist in `.claude/rules/eve-esi.md`. Check routes, fields and scopes against the spec at the pinned compatibility date only where the change relies on newly introduced ones.

Focus on consequential defects: secrets or tokens in code, fixtures or logs; JWTs accepted without signature, issuer, audience or expiry checks; refresh tokens not replaced after rotation; scopes beyond what the feature uses; requests without the pinned compatibility date or a descriptive User-Agent; removed or versioned paths; ignored `X-Ratelimit-*`, `Retry-After` or `X-ESI-Error-Limit-*`; requests before `Expires` or cache-busting; pagination across cache generations; crawls larger than the feature needs. Inspect the verification evidence against the final source state; fixture tests are distinct from live behavior. Do not broaden a focused review into unrelated refactoring.

Return `approve`, `conditional` (with exact corrections, path and line, and the observable consequence), or `reject`, plus residual risks, in your deliverable format. Do not edit anything outside your ADR paths.
