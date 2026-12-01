# Twitch Extension rules

Synced from `template-claude` (`packs/twitch/`). Fills the extension points of `.claude/rules/team.md` for Twitch Extension repositories: the front end (panel, video overlay, video component and mobile views built on the Extension Helper) and the Extension Backend Service (EBS). Project specifics belong in this repository's `CLAUDE.md` or `.claude/local/`.

## Intake

- Read `.claude/local/twitch.toml` (extension client ID, the console version being worked on and its state, extension types and view paths, capabilities in use, allowlists, the testing base URI, the EBS location, and the build, lint, test and verify commands). If it is missing, create it from `.claude/skills/twitch-api-lookups/references/local-twitch-template.toml` and replace the sample values after asking the user for what the developer console shows. It holds no secret: never the extension secret, a client secret, an access token or a Bits receipt.
- Locate the view HTML files for each anchor in scope (panel, video overlay, video component, mobile, config, live config), the EBS entry point and its JWT verification code. A view or capability the console has not enabled is unverified.
- Read the relevant architecture records (`docs/adr/`) when auth, configuration, messaging or Bits are in scope.
- For lookups that read a lot (several dev.twitch.tv pages, the change log), delegate to `scout` and carry its citations into `Verified platform facts so far`.

## Tier triggers

`design-gated` when the work touches JWT verification or signing in the EBS, secret handling or rotation, Bits products, `useBits` flows or transaction receipts, the shape or version of a Configuration Service segment or the required-configuration string, identity-link handling or storage of viewer or broadcaster data, an Extension PubSub or extension chat message format, a new extension type, anchor or mobile view, or a new allowlisted domain. Any of those also rules out `minor`. Viewer-facing copy that mentions Bits is never `minor` (it needs a review against guidelines 6.4–6.5). Other copy, styling and layout changes inside an existing view stay `minor` when they add no network call, script or domain.

`security-engineer` joins (see `Specialists`) for EBS authentication and authorization, the extension secret, Bits receipts, identity-linked or stored user data, content one viewer submits that others see, and every new allowlisted domain.

## Hard-stop triggers

A Helper member, Helix endpoint, JWT claim, query parameter or console setting that cannot be confirmed on dev.twitch.tv (return it with the pages checked and continue independent work); reading, printing, logging or committing the extension secret, a client secret, an access token or a Bits receipt; developer-console actions (uploading the version zip, moving between Local Test and Hosted Test, submitting for review, releasing, creating or rotating secrets, changing capabilities, allowlists, Bits products or monetization) and Helix writes against a real channel (Send Extension PubSub Message, Send Extension Chat Message, Set Extension Configuration Segment, Set Extension Required Configuration, Update Extension Bits Product, Create Extension Secret) without explicit scope authorization; a change that would violate the review guidelines or Developer Services Agreement — ads or sponsorship (4.4), Twitch branding (4.3), iframes (2.2), remotely loaded scripts (2.8), keyboard shortcuts (2.3), NFTs (4.11), non-Bits commerce or charity donations (5.2, 5.4), viewer third-party downloads (4.8), prohibited Bits mechanics (6.2) or banned Bits wording such as "cheering", "donation", "purchase", "buy" or "spend" (6.4–6.5), or selling, sharing, de-anonymizing or caching Twitch Data beyond 24 hours without Twitch's prior written permission (DSA §VI.C, §XIII.B, Schedule 1.C) — which is a refusal, not a design question; storing an `A`-prefixed opaque ID or a viewer's real user ID without a design decision. Authorization already given stays valid.

## Brief domain fields

```text
  Extension: <name, client ID and console version from .claude/local/twitch.toml>
  Views: <anchors and view paths in scope: panel | video_overlay | component | mobile | config | live_config>
  Capabilities: <configuration service, identity link, Bits, subscription status, chat, or "none" touched>
  EBS endpoints: <routes added or changed, with the JWT roles each accepts, or "none">
  Allowlists: <domains added to Image, Media or URL Fetching allowlists, or "none">
  Message formats: <PubSub, chat or configuration segment formats and versions touched, or "none">
  Verification: <command, normally the verify_command in .claude/local/twitch.toml>
  Console and channel access authorized: <what the user allowed, or "none">
  Verified platform facts so far: <fact — dev.twitch.tv URL#anchor>
```

`Constraints` always names the client ID, the configuration segment versions, the PubSub topics and message formats, the Bits SKUs and the EBS routes the released version depends on, which must not change. `Acceptance` names the checks that apply from `Acceptance evidence`.

## Domain rules

- dev.twitch.tv is the only authority for platform facts: the Extensions guide, the Extensions reference (Helper and JWT schema), the Twitch API reference and the change log. Old blog posts, forum answers, the end-of-support Developer Rig and legacy PubSub material are hypotheses until the current docs confirm them. `twitch-api-lookups` lists the pages.
- Every front-end HTML file loads the Extension Helper from `https://extension-files.twitch.tv/helper/v1/twitch-ext.min.js` as its first script. Everything else the front end runs (HTML, CSS, JavaScript, fonts other than Google Fonts) ships in the version zip; nothing is loaded from another origin, no iframes, no inline script without a nonce or hash. Submitted JavaScript must be human-readable, and libraries must not be merged into minified or obfuscated bundles.
- The Content Security Policy is set only in the developer console (Image, Media and URL Fetching domain allowlists), never with `<meta>` tags. Every URL the front end fetches must be in the allowlist and listed in the review submission. Connections to the EBS use HTTPS or WSS.
- Trust nothing from the front end. The EBS verifies the JWT from `Twitch.ext.onAuthorized` (`auth.token`) on every request with the base64-decoded extension secret, rejects expired tokens, pins the accepted algorithm, and authorizes on the verified `role`, `channel_id` and `opaque_user_id` / `user_id` claims, never on values the request body repeats. Only a `broadcaster` token (or the EBS itself) may change a channel's settings.
- The extension secret lives only in the EBS's secret store or environment (`.env`, `.env.local` and the per-environment `.env.*` files, `*.key` and `*.pem` are git-ignored and never read by agents; a committed `.env.example` with placeholder values stays readable). The front end never holds it. Tokens the EBS signs use `role: "external"`, the owner's `user_id`, a short `exp` with a buffer for clock drift, and only the `pubsub_perms` the call needs.
- Opaque IDs and Twitch Data (Developer Services Agreement, https://legal.twitch.tv/legal/developer-agreement/): `U`-prefixed IDs are stable per account and may key persistent data; `A`-prefixed IDs are transient and are never stored. Never de-anonymize anonymous data (DSA §XIII.B). A real `user_id` exists only after the viewer shares identity (`Twitch.ext.actions.requestIdShare()`); treat it as personal data, stop associating it when `is_unlinked` is true or authorization is revoked, delete stored Twitch Data on revocation, user/Twitch request or termination (DSA §VI.E–F, Schedule 1.C), and stop collecting broadcaster data on uninstall (DSA Schedule 2). Do not sell, share or re-syndicate Twitch Data without Twitch's prior written permission (DSA §VI.C), and cache Twitch API/Content copies for at most 24 hours unless authorized (DSA Schedule 1.C). Cookies may store only user preferences (SameSite, HttpOnly, Secure, ≤ 13 months), never analytics or profiling (DSA Schedule 1.A, Schedule 2).
- User-submitted content (guidelines 7.1–7.4): allow viewers to submit or publish content only after identity share (7.1), let broadcasters review and approve/reject image or audio-visual submissions (7.2), clearly display the submitter's Twitch username (7.3), and let broadcasters remove published user content (7.4).
- Configuration Service segments are at most 5 KB and versioned. The front end can set only the `broadcaster` segment; `developer` and `global` are set from the EBS. Read configuration after `Twitch.ext.configuration.onChanged` fires, and handle a missing or older-version segment. A required-configuration string mismatch stops the extension loading.
- Messaging limits (5 KB per Extension PubSub message, rate limits per channel, 280 characters and 12 messages per minute for extension chat) are design inputs; batch and debounce instead of sending per event. Data received through `Twitch.ext.listen` is a string: parse it defensively.
- Bits: check `Twitch.ext.features.isBitsEnabled` before showing any Bits UI, read products with `Twitch.ext.bits.getProducts()`, and fulfil a Bits transaction only after the EBS has verified the transaction receipt JWT (or the `extension.bits_transaction.create` event) and checked `in_development`. SKUs are permanent and products cannot be deleted. Respect prohibited Bits uses (guideline 6.2) and never describe Bits in Extensions as "cheering", "donation", "support", "purchase", "buy", "spend" or "insert" (guidelines 6.4–6.5).
- Feature flags change at runtime (`Twitch.ext.features.onChanged`); never cache `isChatEnabled`, `isBitsEnabled` or `isSubscriptionStatusAvailable` past a change.
- Respect the view: panel height 100–500 px as configured, audio muted by default with a volume control, off-site links marked as such, the mobile view's first load from the CDN under 1 MB, and the `platform`, `anchor`, `mode` and `popout` query parameters honored.
- Released versions cannot be updated; every fix ships as a new console version through review. Keep the EBS backward compatible with the released version while a new one is in test or review.
- An unverifiable platform fact is a hard stop, never a `TODO(verify)` left in code. Never invent a Helper member, Helix endpoint, JWT claim, query parameter or console setting.

## Skills by work type

Load before touching the file or deciding the topic:

| Work | Skill |
|---|---|
| Platform research, the console pin, which docs page answers what | `twitch-api-lookups` |
| Front-end views, `Twitch.ext` callbacks, context, feature flags, query parameters | `twitch-extension-helper` |
| EBS routes, JWT verification and signing, secrets, Helix calls from the EBS | `twitch-auth-jwt-ebs` |
| Configuration Service segments, config and live config views, required configuration | `twitch-config-service` |
| Extension PubSub, `send` / `listen`, extension chat messages | `twitch-pubsub-chat` |
| Bits products, `useBits`, receipts, transactions, subscription status | `twitch-bits-monetization` |
| Content Security Policy, allowlists, review guidelines, version zip, life cycle and release | `twitch-review-and-release` |
| Extension types and anchors, mobile, popout, video player context | `twitch-compatibility` |

## Verification

Verify each Helper member, JWT claim, Helix endpoint (method, path, auth and limits), query parameter, EventSub type and console setting you introduce against its dev.twitch.tv page, cited by URL and anchor (`twitch-api-lookups`). Check the change log for changes after the page you rely on. A search hit, forum post or third-party library alone is not a source. Platform facts already used in the project count as verified, as do the entries under `Verified platform facts so far`.

## Dev loop

1. Read the relevant code, the view's HTML and the EBS route, and the docs page for each platform call involved.
2. Edit files with Edit/Write. A new view needs its HTML file (Helper first), its entry in the build, and a note for the user to set its path in the console's Asset Hosting tab.
3. Run the `verify_command` from `.claude/local/twitch.toml` (lint, type check, unit tests and production build of the front end and the EBS) after the final change. Test EBS JWT handling with tokens signed by a test secret in the tests themselves: valid, expired, wrong signature, wrong role, wrong channel. Never use the real secret.
4. Check the build output read-only: every HTML file loads the Helper first, no script or style from another origin, no `eval` or inline script, every fetched domain in the pinned allowlist, the mobile view's first load under 1 MB.
5. Console and channel checks need the user: Local Test serves the views from the testing base URI (HTTPS, default `https://localhost:8080/`) on a test channel; Hosted Test needs the zip uploaded to the Twitch CDN. List what to check there (each view and anchor, config and live config, mobile, Bits in loopback or test state, identity share) unless the user reports results.
6. Fix failures within scope and loop until clean or blocked.

Lint, tests and builds do not prove behavior inside Twitch. `verify-gate.sh` has no Twitch rule: the verification command stays your responsibility, and a shell call that is not that command never counts as verification.

`/twitch-dev` runs `senior-engineer` in direct mode. A request that hits a `Tier trigger` stops before editing and points to the core tier workflow.

## Design checklist

1. Read the affected code, views, EBS routes and prior ADRs.
2. Load the skill for the decision (`twitch-auth-jwt-ebs`, `twitch-config-service`, `twitch-pubsub-chat`, `twitch-bits-monetization`, `twitch-review-and-release`, `twitch-compatibility`).
3. Verify every platform fact the design names (see `Verification`).
4. Check the trust boundary (what the EBS accepts from whom, which JWT roles, replay and expiry), secret handling and rotation, data stored per opaque or real user ID, its retention/≤ 24 h cache cap and deletion on unlink/revocation/uninstall/request (DSA §VI, Schedule 1.C, Schedule 2), configuration and message versioning between the released and the new version, rate and size limits under a busy channel, Bits fulfilment idempotency, `in_development` handling and guidelines 6.2/6.4–6.5, each view and platform in scope, and what the review guidelines require of the submission.
5. The ADR names the views, EBS routes, segments, message formats, SKUs and allowlisted domains the implementer will touch. Record decisions in `docs/adr/`, not progress files.

## Review checklist

- EBS routes that skip JWT verification, accept any algorithm, ignore `exp`, or trust a channel or user ID from the request body; broadcaster-only actions open to viewers.
- The secret, tokens or receipts in front-end code, logs, error messages, fixtures or commits.
- Remote scripts, iframes, inline scripts, `eval`, unbundled third-party origins, a fetched domain missing from the allowlist, a `<meta>` CSP, the Helper not first in an HTML file.
- Configuration segments over 5 KB, unversioned, or read before `onChanged`; the front end setting a segment other than `broadcaster`.
- PubSub or chat sent per event without batching; messages over 5 KB; `listen` payloads parsed without validation.
- Bits UI shown without `isBitsEnabled`, fulfilment without a verified receipt or `in_development` check, non-idempotent fulfilment, prohibited Bits mechanics (6.2), or banned Bits wording such as "cheering", "donation", "purchase", "buy" or "spend" (6.4–6.5).
- `A`-prefixed opaque IDs stored, real user IDs stored without identity share, missing deletion/disassociation on `is_unlinked`/revocation/uninstall or > 24 h Twitch API caching (DSA §VI, Schedule 1.C, Schedule 2), or user content missing identity share, broadcaster approve/reject (image/AV), submitter username display or broadcaster removal (7.1–7.4).
- Views that ignore `platform`, `anchor`, `mode` or `popout`, audio not muted by default, unmarked or prohibited off-site links (4.6), keyboard shortcuts (2.3), unvalidated AJAX DOM injection (2.7), component UI duplicating frame controls (2.10), mobile first load over 1 MB or Apple §4.7 / viewport issues (3.2–3.5).
- A diff without verification evidence from the final source state is `conditional`; lint, tests and builds are distinct from checks inside Twitch.

## Lookups

Load `twitch-api-lookups`. Sources in order: the Extensions reference (https://dev.twitch.tv/docs/extensions/reference/), the Extensions guide (https://dev.twitch.tv/docs/extensions/, `building/`, `frontend-api-usage/`, `life-cycle/`, `monetization/`, `guidelines-and-policies/`), the Twitch API reference (https://dev.twitch.tv/docs/api/reference/), the EventSub reference, the Twitch Developer Services Agreement (https://legal.twitch.com/legal/developer-agreement/), and the change log (https://dev.twitch.tv/docs/change-log/) for anything newer.

## Acceptance evidence

- Successful verification (lint, tests, build) of the front end and the EBS after the final relevant change, quoted.
- The build output check from `Dev loop` step 4, quoted.
- Changed EBS routes with their accepted roles, configuration segment and message formats with versions, SKUs, and allowlist additions listed.
- Console settings the user must change (view paths, allowlists, capabilities, required configuration) listed.
- Checks inside Twitch still outstanding (Local Test or Hosted Test per view, mobile, Bits, identity share) go to the user as pass, fail, or not run with the reason. Do not claim a test on Twitch from reading code.

## Domain report fields

| Agent | Fields |
|---|---|
| `senior-engineer` | `Verification: <quoted lint, test and build result>`; `Views and anchors changed:`; `EBS routes and roles:`; `Console settings for the user:`; `Checks on Twitch: pass \| fail \| not run: <reason>`; `Secret exposure: none \| <where>`; `Released to Twitch: no` |
| `staff-engineer` | `Trust boundary, configuration and message-format impact:` |
| `team-lead` | `Verification reached (lint / tests / build / Local Test / Hosted Test by user):`; `Console actions taken: none \| <list>`; `Checks for you:` |
| `sdet`, `distinguished-engineer` | as `senior-engineer` for the code they change |
| `security-engineer` | `JWT verification, secret handling, receipts and stored user data reviewed:` |
| `project-manager`, `scout`, `ux-designer` | none |

## Workflows

`/twitch-dev` (senior-engineer, direct mode), `/twitch-review` (staff-engineer), `/twitch-release-check`, `/twitch-handoff` (team-lead).
