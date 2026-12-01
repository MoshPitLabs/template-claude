---
name: twitch-compatibility
description: Load before adding or changing a Twitch Extension type or view — panel, video overlay, video component, mobile, config and live config, popout — or when behavior depends on the platform, the player context or the version state.
---

# Twitch compatibility

Sources: https://dev.twitch.tv/docs/extensions/#extension-types, https://dev.twitch.tv/docs/extensions/life-cycle/#asset-hosting, https://dev.twitch.tv/docs/extensions/building/#mobile-support, https://dev.twitch.tv/docs/extensions/guidelines-and-policies/, https://dev.twitch.tv/docs/extensions/required-technical-background/#pop-out-extensions, https://dev.twitch.tv/docs/extensions/reference/#client-query-parameters, #oncontext (checked 2026-12-01).

| View | Query parameters | Notes |
|---|---|---|
| Panel | `anchor=panel`, `platform=web` | below the player; height 100–500 px fixed in the console; can pop out (`popout=true`) |
| Video overlay | `anchor=video_overlay` | over the full player; react to `onContext` (`arePlayerControlsVisible`, `isFullScreen`, `isTheatreMode`), `onHighlightChanged`, `actions.minimize()` |
| Video component | `anchor=component` | a slot on the player with a taskbar icon; same player callbacks as the overlay; do not duplicate component frame UI (minimize/close, title bar; guideline 2.10) and fill the entire iframe (2.11) |
| Mobile | `platform=mobile` (no `anchor`) | separate or shared front end; several context fields absent; `showBitsBalance` ignored; first CDN load ≤ 1 MB (3.2), load < 3 s at ~500 Kb/s (3.3), fit all elements inside stream chat viewport in portrait and landscape (3.4), comply with Apple Review Guidelines §4.7 (3.5); no Apple Developer account needed since 2024-07-09 |
| Config | `mode=config` | broadcaster, on install; up to 1100 px wide |
| Live config | `mode=dashboard` (`reference/#oncontext` defines `dashboard` as the broadcaster live control context) | broadcaster, dashboard Live module; can pop out |

- Pick the layout from the query parameters and `onContext`, never from user-agent sniffing. Default every context field mobile may omit.
- `state` tells the view which version state it runs in (`testing`, `hosted_test`, `released`, …); use it for test-only diagnostics, never to unlock features.
- The released version and the version in test share the EBS, configuration segments, PubSub topics and Bits SKUs: keep them compatible in both directions until the new version is released.
- Overlay and component sizes are not documented on the pages above; test them on a channel. Adding a type or the mobile view is `design-gated` and a console change for the user.
