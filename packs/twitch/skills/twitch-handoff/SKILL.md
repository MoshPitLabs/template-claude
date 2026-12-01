---
name: twitch-handoff
description: Record a resumable handoff for in-progress Twitch Extension work in the issue tracker, reconciled against the repository state.
argument-hint: "<work item or context>"
disable-model-invocation: true
---

Prepare a handoff as team-lead for:

$ARGUMENTS

Reconcile every claim against evidence: `git status`, `git diff --stat`, `git log`, the latest quoted verification result, and the built-in task list. Do not claim verification that has no evidence.

The handoff holds: objective, tier, paths, completed work, remaining work, decisions (with ADR links), changed views and EBS routes, the console version and its state, configuration segment and message-format changes, SKUs and allowlist changes, console settings still to change, verified platform facts (with URLs), open uncertainty, checks run and their verdicts, Local Test or Hosted Test checks not yet done, and the exact next action with the agent that should take it. Name any blocker with its supporting evidence.

Post it as the handoff step of the pack that fills `Tracking` in `.claude/rules/` (for Linear, a comment on the work item). Never write it into a repository file, and never copy the extension secret, tokens, receipts, `.env` contents or viewer data into tracker content. Without a tracker pack, return it to the user only and say it was not saved externally.

Return the same content to the user as a short resume block, with the tracker link.
