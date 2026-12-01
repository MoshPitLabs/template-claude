---
name: twitch-release-check
description: Assess a Twitch Extension version before the user uploads it for Hosted Test, submits it for review or releases it — build and zip contents, CSP and allowlists, review guidelines, EBS compatibility, test evidence — without performing any console action.
argument-hint: "[console version]"
disable-model-invocation: true
---

Assess release readiness as team-lead for:

$ARGUMENTS

Load `twitch-review-and-release` and `twitch-api-lookups`. Read `.claude/local/twitch.toml`, the view HTML files, the build and zip setup and the changes since the last released version, then run the read-only checks yourself and quote their results (list the zip with `unzip -l` if one exists):

- Every view the console names exists in the build output, loads the Helper first, loads no script, style or font from another origin, and fetches only allowlisted domains; the full fetched-URL list for the submission (guideline 2.12).
- The zip holds only runtime assets (no executables, `.env`, source maps or tests unless intended) and readable JavaScript with libraries kept separate; the mobile view's first load is under 1 MB.
- Lint, tests and build after the final source change. If they are missing or older than the last change, delegate a `/twitch-dev`-style run to `senior-engineer`.
- EBS compatibility with the released version: configuration segment versions, PubSub and chat formats, Bits SKUs, routes and accepted JWT roles.
- Guidelines: audio muted by default, off-site links marked, no ads or Twitch branding, chat use described, user content behind identity share.
- Evidence from the user in Local Test or Hosted Test for each view, mobile, config and live config, Bits and identity share where they apply.

Do not upload, submit, release, rotate secrets, change console settings or call Helix write endpoints. Prepare the version number, the changelog, the reviewer testing instructions and the console steps, and act only within explicit user authorization (authorization already given stays valid). Return pass, fail, or unknown per item, state that no console action was taken, and list the manual steps still required.
