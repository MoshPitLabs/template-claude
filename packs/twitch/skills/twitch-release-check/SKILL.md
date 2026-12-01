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
- The zip holds only runtime assets placed directly at archive root (not wrapped in a parent folder; view HTMLs match console paths, no executables, `.env`, source maps or tests unless intended) and readable JavaScript with libraries kept separate; the mobile view's first load is under 1 MB (3.2), loads in < 3 s at ~500 Kb/s (3.3), fits portrait/landscape chat viewports (3.4) and complies with Apple §4.7 (3.5).
- Lint, tests and build after the final source change. If they are missing or older than the last change, delegate a `/twitch-dev`-style run to `senior-engineer`.
- EBS compatibility with the released version: configuration segment versions, PubSub and chat formats, Bits SKUs, routes and accepted JWT roles.
- Guidelines & legal: audio muted by default (2.4), no keyboard shortcuts (2.3) or unvalidated AJAX DOM injection (2.7), off-site links marked and compliant with 4.6.1/4.6.3, no ads/Twitch branding/NFTs/non-Bits commerce/viewer downloads (4.3–4.4, 4.8, 4.11, 5.2, 5.4), Bits copy compliant with 6.2/6.4–6.5, chat use described (4.2), user content behind identity share with broadcaster approve/reject (image/AV), username display and removal (7.1–7.4), and EULA/ToS URL, Privacy Policy URL and Support email/URL ready for the submission (life-cycle, DSA Schedule 2).
- Evidence from the user in Local Test or Hosted Test for each view, mobile, config and live config, Bits and identity share where they apply.

Do not upload, submit, release, rotate secrets, change console settings or call Helix write endpoints. Prepare the version number, the changelog, the reviewer testing instructions and the console steps, and act only within explicit user authorization (authorization already given stays valid). Return pass, fail, or unknown per item, state that no console action was taken, and list the manual steps still required.
