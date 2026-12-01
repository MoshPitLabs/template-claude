---
name: twitch-extension-helper
description: Load before writing or reviewing Twitch Extension front-end views — loading the Extension Helper, Twitch.ext callbacks (onAuthorized, onContext, onVisibilityChanged), viewer and feature-flag state, actions, and the query parameters a view receives.
---

# Twitch extension helper

Every HTML view loads `https://extension-files.twitch.tv/helper/v1/twitch-ext.min.js` as its first script (guidelines 2.9), then the view's bundled scripts. The full member list with signatures and sources is in `references/helper-api.md`; confirm any member not listed there on https://dev.twitch.tv/docs/extensions/reference/ before using it.

Start-up order in a view:

1. Read the query parameters (`anchor`, `mode`, `platform`, `popout`, `language`, `locale`, `state`) to pick the layout. `anchor` is set only when `platform` is `web`.
2. `Twitch.ext.onAuthorized(auth => …)` fires on load and on every token refresh: keep the latest `auth.token` for EBS calls and `auth.helixToken` for front-end Twitch API calls (`Authorization: Extension <helixToken>` + `Client-Id`, unscoped user-token endpoints only, 30 req/min per viewer; see https://dev.twitch.tv/docs/extensions/frontend-api-usage/); never persist either. Make no EBS call before the first callback.
3. `Twitch.ext.configuration.onChanged(() => …)` before reading `configuration.broadcaster` / `developer` / `global` (`twitch-config-service`).
4. `Twitch.ext.onContext((context, changed) => …)` for theme, language, player state and mode; mobile omits several fields, so default each one.
5. `Twitch.ext.features.onChanged(changed => …)` keeps `isChatEnabled`, `isBitsEnabled`, `isSubscriptionStatusAvailable` current.

Viewer state: `Twitch.ext.viewer.opaqueId`, `.role`, `.isLinked`, `.id` (null until identity is shared), `.subscriptionStatus`, `.onChanged`. `Twitch.ext.actions.requestIdShare()` asks for identity and does nothing on the broadcaster's own channel or when identity linking is off. Render for the logged-out (`A`-prefixed) case too.

Overlay and component views also get `onHighlightChanged` and `onVisibilityChanged`; pause work and timers while hidden. Respect `theme` from the context, and the panel height configured in the console.
