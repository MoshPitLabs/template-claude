---
name: twitch-api-lookups
description: Load before verifying a Twitch Extension platform fact — an Extension Helper member, JWT claim, Helix endpoint and its auth or limits, query parameter, EventSub type, console setting or review rule — or before relying on the per-repository console pin.
---

# Twitch api lookups

Read `.claude/local/twitch.toml` for the client ID, console version and state, views, capabilities, allowlists and EBS location (template: `references/local-twitch-template.toml`). The console itself is the user's: ask for a value it shows rather than guessing it, and never ask for or record a secret.

Order of sources (page map with the facts this pack relies on, checked 2026-12-01: `references/sources.md`):

1. Extensions reference, https://dev.twitch.tv/docs/extensions/reference/ — every `window.Twitch.ext` member, the client query parameters, the JWT schema.
2. Extensions guide, https://dev.twitch.tv/docs/extensions/ and its `building/`, `frontend-api-usage/`, `life-cycle/`, `monetization/`, `guidelines-and-policies/`, `required-technical-background/` pages — CSP, EBS and JWT signing, front-end Helix JWT usage, Configuration Service, life-cycle states, review rules.
3. Twitch API reference, https://dev.twitch.tv/docs/api/reference/ (the Extensions and Bits sections) — method, path, auth, body and rate limits per endpoint; EventSub reference for `extension.bits_transaction.create`.
4. Twitch Developer Services Agreement, https://legal.twitch.com/legal/developer-agreement/ — legally binding data policy, 24-hour caching cap, revocation/uninstall deletion, cookies, security incident reporting, and support SLA.
5. Change log, https://dev.twitch.tv/docs/change-log/ — read entries newer than the page you rely on; the docs carry no last-updated dates.

Where two pages disagree (for example the Extension PubSub rate limit), cite both and design for the stricter one. The Developer Rig reached end of support (change log, 2023-03-15) and legacy PubSub is deprecated (change log, 2025-04-15): material written for either is a hypothesis. Extension PubSub (`Twitch.ext.send` / `listen`, `POST /helix/extensions/pubsub`) is a separate, still documented feature.

Return the exact member, endpoint or claim, the URL with its anchor, the date checked, and what stays unverified until the user tests it on Twitch. Never invent a Helper member, endpoint, claim, query parameter or console setting to fill a gap.
