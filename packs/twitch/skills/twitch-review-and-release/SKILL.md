---
name: twitch-review-and-release
description: Load before changing what a Twitch Extension loads or fetches, or before preparing a version for Hosted Test, review or release — Content Security Policy and allowlists, review guidelines, the version zip, and the version life cycle.
---

# Twitch review and release

Detail with sources: `references/csp-and-lifecycle.md`. Guidelines change; re-read https://dev.twitch.tv/docs/extensions/guidelines-and-policies/ and the change log before a submission.

What the code must satisfy:

- Content Security Policy comes only from the console; the code cannot widen it. Scripts, styles and fonts ship in the zip (Google Fonts and Google Analytics excepted); images, media and fetches reach only the allowlisted domains; no inline script without a nonce or hash, no iframes, no `<meta>` CSP. A new domain is a console change and a security review.
- The Helper is the first script in every HTML file; submitted JavaScript is human-readable and libraries are not merged into minified or obfuscated bundles (keep vendor code as separate, recognizable files or unminified output, whatever the review accepts for the repository's bundler).
- The zip contains only the runtime assets placed directly at the archive root (not wrapped in a parent folder; no executables, source maps or unused files), with view paths matching the console.
- Product rules: no ads or sponsorship (4.4), no Twitch branding (4.3), no keyboard shortcuts (2.3), no unvalidated AJAX DOM injection (2.7), no NFTs (4.11), no non-Bits commerce or charity donations (5.2, 5.4), no viewer downloads (4.8), audio muted by default with a control (2.4), off-site links marked and not pointing to Twitch replicas or commerce sites (4.6), chat use described (4.2), user-submitted content gated on identity share with broadcaster approve/reject (image/AV), username display and removal (7.1–7.4), mobile first load under 1 MB and Apple §4.7 compliant (3.2–3.5).
- Submission metadata: EULA/Terms of Service URL and Privacy Policy URL are required for review; a Support email or URL is required under DSA Schedule 2 (24-hour response, 5 business day resolution).

Life cycle (console actions are the user's): Local Test (served from the testing base URI) → Hosted Test (zip uploaded to the Twitch CDN) → review (one version at a time, typically 8–14 days; resubmitting loses the queue place) → Pending Action or Approved → Released. A released version cannot be updated, the previous release becomes Deprecated, and a Rejected version's client ID is revoked for good. Version details can change only in Local Test.

The team prepares: the build and zip command, the changelog, the URL list for guideline 2.12, testing instructions for reviewers, and the console settings to change. The user uploads, submits and releases.
