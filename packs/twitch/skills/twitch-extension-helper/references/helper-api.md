# `window.Twitch.ext` members

From https://dev.twitch.tv/docs/extensions/reference/ (checked 2026-12-01). Anchors refer to that page.

| Member | Notes | Anchor |
|---|---|---|
| `version`, `environment` | Helper version; `environment` is `production` | #helper-extensions |
| `onAuthorized(cb)` | `cb({channelId, clientId, token, helixToken, userId})` on load and every refresh; `userId` is the opaque ID | #onauthorized |
| `onContext(cb)` | `cb(context, changedKeys)`; context includes `arePlayerControlsVisible`, `bitrate`, `bufferSize`, `displayResolution`, `game`, `hlsLatencyBroadcaster`, `hostingInfo`, `isFullScreen`, `isMuted`, `isPaused`, `isTheatreMode`, `language`, `mode`, `playbackMode` (`video`, `audio`, `remote`, `chat-only`), `theme` (`light`, `dark`), `videoResolution`, `volume`; some fields are absent on mobile | #oncontext |
| `onError(cb)` | error value | #onerror |
| `onHighlightChanged(cb)` | `cb(isHighlighted)`; overlay and component only | #onhighlightchanged |
| `onVisibilityChanged(cb)` | `cb(isVisible, context)` | #onvisibilitychanged |
| `send(target, contentType, message)` | Extension PubSub from the front end; target `broadcast` or `whisper-<userId>`; broadcasters cannot send `global` | #send |
| `listen(target, cb)` / `unlisten(target, cb)` | topics `broadcast`, `global`, `whisper-<userId>`; `cb(target, contentType, message)` with `message` a string; `unlisten` needs the same function object | #listen, #unlisten |
| `actions.followChannel(name)`, `actions.onFollow(cb)` | Twitch-controlled follow dialog; `cb(didFollow, channelName)` | #followchannel, #onfollow |
| `actions.minimize()` | overlay and component | #minimize |
| `actions.requestIdShare()` | identity-share prompt | #requestidshare |
| `configuration.broadcaster` / `.developer` / `.global` | `{version, content}` or undefined | #helper-configuration |
| `configuration.onChanged(cb)` | no arguments | #onchanged |
| `configuration.set(segment, version, content)` | `segment` must be `broadcaster` | #set |
| `features.isBitsEnabled`, `.isChatEnabled`, `.isSubscriptionStatusAvailable`, `.onChanged(cb)` | flags change at runtime | #helper-feature-flags |
| `bits.getProducts()`, `.useBits(sku)`, `.onTransactionComplete(cb)`, `.onTransactionCancelled(cb)`, `.setUseLoopback(bool)`, `.showBitsBalance()` | see `twitch-bits-monetization` | #helper-bits |
| `viewer.opaqueId`, `.id`, `.role`, `.isLinked`, `.sessionToken`, `.helixToken`, `.subscriptionStatus`, `.onChanged(cb)` | `.id` null without identity share; `.sessionToken` equals `auth.token` | #helper-viewer |

Not on the page as of 2026-12-01 (do not use without a new source): `onFocus`, `onPositionChanged` (removed 2026-06-08), `purchases`, `rig.log`.

Front-end Twitch API calls (https://dev.twitch.tv/docs/extensions/frontend-api-usage/): send `Authorization: Extension <auth.helixToken>` (not `Bearer`) and `Client-Id: <extension client ID>`. Only endpoints that accept user access tokens and require no scopes work (e.g., Get Streams, Get Users). Rate limit: 30 requests per minute per Extension viewer across all accessible endpoints (HTTP 429 when exceeded).

Client query parameters (#client-query-parameters): `anchor` (`component`, `panel`, `video_overlay`; web only), `language`, `locale`, `mode` (`config`, `dashboard`, `viewer`), `platform` (`mobile`, `web`), `popout` (`true`/`false`), `state` (`testing`, `hosted_test`, `approved`, `released`, `ready_for_review`, `in_review`, `pending_action`, `uploading`).
