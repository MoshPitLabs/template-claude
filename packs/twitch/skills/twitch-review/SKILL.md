---
name: twitch-review
description: Review a Twitch Extension change with staff-engineer for correctness, EBS authentication and JWT handling, secret exposure, CSP and review-guideline compliance, configuration and message compatibility, and view coverage.
argument-hint: "<target: branch, commit range, files, or ADR, plus the brief or goal>"
disable-model-invocation: true
context: fork
agent: staff-engineer
---

Review this target:

$ARGUMENTS

Determine the diff (`git diff`, `git show`, or the named files, including untracked files in a new repository) and the brief or goal it was written against; if no brief is given, take the goal from the arguments and the commit messages and say so. Follow the Review section of your instructions and the Twitch review checklist in `.claude/rules/twitch-extensions.md`. Check platform facts only where the change relies on newly introduced ones.

Focus on consequential defects: EBS routes that trust unverified claims or request fields, broadcaster actions open to viewers, the secret or tokens reaching the front end, logs or commits, remote scripts or unallowlisted domains, configuration segments or messages that break the released version, Bits fulfilment without a verified receipt, stored transient IDs or personal data, views that ignore `platform`, `anchor` or `mode`. Inspect the verification evidence against the final source state; lint, tests and builds are distinct from checks on Twitch. Do not broaden a focused review into unrelated refactoring.

Return `approve`, `conditional` (with exact corrections, path and line, and the observable consequence), or `reject`, plus residual risks, in your deliverable format. Do not edit anything outside your ADR paths.
