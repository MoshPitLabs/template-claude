---
name: twitch-review-and-release
description: Load before changing what a Twitch Extension loads or fetches, or before preparing a version for Hosted Test, review or release — Content Security Policy and allowlists, review guidelines, the version zip, and the version life cycle.
---

# Twitch review and release

Detail with sources: `references/csp-and-lifecycle.md`. Guidelines change; re-read https://dev.twitch.tv/docs/extensions/guidelines-and-policies/ and the change log before a submission.

What the code must satisfy:

- Content Security Policy comes only from the console; the code cannot widen it. Scripts, styles and fonts ship in the zip (Google Fonts and Google Analytics excepted); images, media and fetches reach only the allowlisted domains; no inline script without a nonce or hash, no iframes, no `<meta>` CSP. A new domain is a console change and a security review.
- The Helper is the first script in every HTML file; submitted JavaScript is human-readable and libraries are not merged into minified or obfuscated bundles (keep vendor code as separate, recognizable files or unminified output, whatever the review accepts for the repository's bundler).
- The zip contains only the assets the extension runs (no executables, no source maps or files the views do not load unless the repository decides otherwise), with view paths matching the console.
- Product rules: no ads or sponsorship, no Twitch branding, audio muted by default with a control, off-site links marked, chat use described, user-submitted content only after identity share, mobile first load under 1 MB.

Life cycle (console actions are the user's): Local Test (served from the testing base URI) → Hosted Test (zip uploaded to the Twitch CDN) → review (one version at a time, typically 8–14 days; resubmitting loses the queue place) → Pending Action or Approved → Released. A released version cannot be updated, the previous release becomes Deprecated, and a Rejected version's client ID is revoked for good. Version details can change only in Local Test.

The team prepares: the build and zip command, the changelog, the URL list for guideline 2.12, testing instructions for reviewers, and the console settings to change. The user uploads, submits and releases.
