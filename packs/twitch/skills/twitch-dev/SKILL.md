---
name: twitch-dev
description: Make a small Twitch Extension change (front end or EBS) directly in senior-engineer and run the repository verification loop until clean.
argument-hint: "<change to make>"
disable-model-invocation: true
context: fork
agent: senior-engineer
---

Direct mode (see "Direct mode" in your instructions). Make this change:

$ARGUMENTS

Read `.claude/local/twitch.toml` and the Twitch knowledge skill for the topic (`Skills by work type` in `.claude/rules/twitch-extensions.md`). Make the smallest coherent change, then run the `verify_command` after the final change and the read-only build output check from the `Dev loop`, and fix failures in scope. Write meaningful tests for pure logic and EBS request handling (JWT verification with a throwaway test secret), not tests that mirror the implementation. If the change is design-gated (JWT verification or signing, secrets, Bits, a configuration segment or required-configuration change, identity-linked or stored user data, a PubSub or chat message format, a new view or anchor, a new allowlisted domain), stop before editing and say it needs the design-gated workflow.

Never read or print `.env` files or the extension secret. Report the changed paths, the dev.twitch.tv source for every new platform fact, the quoted verification result, the console settings the user must change, and the checks for the user in Local Test or Hosted Test. Do not upload, submit, release or call Helix write endpoints against a real channel.
