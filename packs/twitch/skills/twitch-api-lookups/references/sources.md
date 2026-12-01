# Twitch Extension sources

Facts this pack relies on, each with its page, checked against dev.twitch.tv on 2026-12-01. The docs show no last-updated dates; read the change log for anything newer before relying on a fact.

## Extensions guide and reference

| Fact | Source |
|---|---|
| Types: panel, video overlay ("Video - Fullscreen"), video component, mobile | https://dev.twitch.tv/docs/extensions/#extension-types, https://dev.twitch.tv/docs/extensions/life-cycle/#asset-hosting |
| Panel height 100–500 px (default 300); config view up to 1100 px wide | life-cycle/#asset-hosting |
| Console images: logo 100x100 PNG, taskbar icon 24x24 PNG (component), discovery 300x200 PNG, screenshots 1024x768 4:3 under 10 MB | life-cycle/#asset-hosting, life-cycle/#version-details |
| Helper script `https://extension-files.twitch.tv/helper/v1/twitch-ext.min.js`, included in all HTML files | https://dev.twitch.tv/docs/extensions/building/#extension-helper-library |
| Query parameters `anchor`, `language`, `locale`, `mode`, `platform`, `popout`, `state` and their values | https://dev.twitch.tv/docs/extensions/reference/#client-query-parameters |
| `Twitch.ext` members (onAuthorized, onContext, onError, onHighlightChanged, onVisibilityChanged, send, listen, unlisten, actions, configuration, features, bits, viewer) | https://dev.twitch.tv/docs/extensions/reference/ |
| JWT claims `exp`, `opaque_user_id`, `user_id`, `channel_id`, `role` (broadcaster, moderator, viewer, external), `is_unlinked`, `pubsub_perms`; `U`/`A` opaque IDs | reference/#jwt-schema |
| Secret is base64; decode to bytes to sign and verify | building/#signing-the-jwt; https://dev.twitch.tv/docs/api/reference/extensions#get-extension-secrets |
| EBS-signed JWT: `role: "external"`, owner's `user_id`, `exp` with a drift buffer | building/#signing-the-jwt, building/#jwt-roles |
| Secret life 100 years; a new secret makes the old one expire after one hour; activation delay min 300 s | building/#managing-extension-secrets; api/reference/extensions#create-extension-secret |
| Front end sends `auth.token` to the EBS as a header (reference example: `x-extension-jwt`) | building/#verifying-the-jwt, reference/#onauthorized |
| Configuration segments broadcaster / developer / global, 5 KB, helper `set` accepts only `broadcaster`, required configuration | building/#using-the-configuration-service, reference/#helper-configuration, life-cycle/#capabilities |
| Life cycle: Local Test, Hosted Test, review (one version at a time, 8–14 days), Pending Action, Rejected (terminal, client ID revoked), Approved, Released (cannot be updated; previous release becomes Deprecated) | https://dev.twitch.tv/docs/extensions/life-cycle/ |
| Local Test base URI must end with `/`, HTTPS, default `https://localhost:8080/`; zip holds assets only, no executables | life-cycle/#asset-hosting, life-cycle/#files, https://dev.twitch.tv/docs/extensions/#develop-your-extension |
| CSP set in the console only (no `<meta>`); allowlists for Image, Media and URL Fetching domains; no inline script without nonce or hash; no iframes; HTTPS or WSS to the EBS; fonts and scripts bundled except Google Fonts and Google Analytics | https://dev.twitch.tv/docs/extensions/#restrictions-on-content, life-cycle/#asset-hosting |
| CSP update (Google Analytics URLs, `blob:` in `connect-src`, Twitch image CDN in `img-src`) | change log, 2026-07-31 |
| Review guidelines 1.1 (review channels live), 2.2 (no iframes), 2.4 (audio muted by default, with controls), 2.5 (human-readable JS), 2.6 (libraries not merged into minified files), 2.8 (all front-end files in the zip), 2.9 (Helper first script), 2.12 (list every fetched URL), 3.2 (mobile first load ≤ 1 MB), 4.2 (describe chat use), 4.3 (no Twitch branding), 4.4 (no ads), 4.6 (mark off-site links), 7.1 (user content needs Twitch ID access) | https://dev.twitch.tv/docs/extensions/guidelines-and-policies/ |
| Bits: `isBitsEnabled` check mandatory; SKU unique, no whitespace, ≤ 255 chars, immutable; amount 1–10000; ≤ 250 products; no deletion (deprecate); "In Development" default yes; test-state redemptions on your own channel use no Bits | https://dev.twitch.tv/docs/extensions/monetization/#bits-catalog-fields, #managing-the-bits-product-catalog |
| Receipt JWT `transactionReceipt`, topic `bits_transaction_receipt`, verified with the secret; `setUseLoopback` | reference/#ontransactioncomplete, reference/#setuseloopback |
| Subscription status `viewer.subscriptionStatus` tier `1000`/`2000`/`3000`; flag `isSubscriptionStatusAvailable` | reference/#subscriptionstatus, reference/#helper-feature-flags |
| Mobile: `platform=mobile`; no Apple Developer account required since 2024-07-09; `showBitsBalance` ignored on mobile; `getProducts` may fail on mobile apps before 6.4 | building/#mobile-support, reference/#showbitsbalance, reference/#getproducts |
| Pop-out for panels and live configuration views | https://dev.twitch.tv/docs/extensions/required-technical-background/#pop-out-extensions |

## Twitch API (Helix) — https://dev.twitch.tv/docs/api/reference/extensions and /bits

| Endpoint | Method and path | Auth | Limits |
|---|---|---|---|
| Get Extension Configuration Segment | GET `/helix/extensions/configurations` | JWT, role `external` | 20/min per client ID and broadcaster |
| Set Extension Configuration Segment | PUT `/helix/extensions/configurations` | JWT, role `external` | 5 KB; 20/min |
| Set Extension Required Configuration | PUT `/helix/extensions/required_configuration` | JWT, role `external` | — |
| Send Extension PubSub Message | POST `/helix/extensions/pubsub` | JWT with `role`, `exp`, `channel_id`, `pubsub_perms` | 5 KB; 100/min per client ID and broadcaster (the building page says 1 per second per channel) |
| Get Extension Live Channels | GET `/helix/extensions/live` | app or user token | `first` 1–100 |
| Get Extension Secrets / Create Extension Secret | GET / POST `/helix/extensions/jwt/secrets` | JWT, role `external` | delay ≥ 300 s |
| Send Extension Chat Message | POST `/helix/extensions/chat` | JWT, role `external` or `broadcaster` | 280 chars; 12/min per broadcaster, extension and version |
| Get Extensions / Get Released Extensions | GET `/helix/extensions` / `/helix/extensions/released` | JWT role `external` / app or user token | — |
| Get Extension Bits Products / Update Extension Bits Product | GET / PUT `/helix/bits/extensions` | app access token of the extension's client ID | `cost.amount` 1–10000 |
| Get Extension Transactions | GET `/helix/extensions/transactions` | app access token | ≤ 100 IDs |

Send Extension PubSub Message body: `target` (`broadcast`, `global`, `whisper-<user-id>`), `broadcaster_id` (required unless `is_global_broadcast` is true; change log 2026-11-10), `is_global_broadcast`, `message` (string). Global sends use `channel_id: "all"` and `pubsub_perms.send: ["global"]`.

EventSub `extension.bits_transaction.create` v1: app access token of the extension's client ID, condition `extension_client_id`, not available over WebSocket; event carries `broadcaster_user_id`, `user_id`, `product` (`name`, `bits`, `sku`, `in_development`). https://dev.twitch.tv/docs/eventsub/reference/extension#extension-bits-transaction-create

Also listed, not read in detail: Get Extension Analytics, Get User Active Extensions, Update User Extensions, Get User Extensions.

## Status changes

- Developer Rig: end of support; references removed from the docs (change log, 2023-03-15; https://discuss.dev.twitch.tv/t/end-of-support-for-the-twitch-developer-rig/42995). The reference still mentions "the legacy developer rig".
- Legacy PubSub: deprecated; its guide replaced by an EventSub migration guide (change log, 2025-04-15), itself removed (2026-06-12); `/docs/pubsub/` now serves the EventSub overview. Extension PubSub is unaffected and was updated on 2026-11-10.
- Twitch CLI (https://dev.twitch.tv/docs/cli/): `api`, `configure`, `event`, `mock-api`, `token`; no extension-specific command is documented.

## Not found in the docs

- Size limits for overlay and component views; a zip size limit.
- The JWT signing algorithm by name (the docs' Node example uses `jsonwebtoken` defaults); read the `alg` of a real Helper token and pin it.
- CORS requirements for the EBS (the front end calls it cross-origin, so the EBS must answer CORS for the extension's origin; confirm the origin in Local Test).
