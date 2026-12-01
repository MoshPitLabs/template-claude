---
name: twitch-config-service
description: Load before designing or changing Twitch Extension configuration — Configuration Service segments (broadcaster, developer, global), config and live config views, required configuration, and EBS-side configuration calls.
---

# Twitch configuration service

Sources: https://dev.twitch.tv/docs/extensions/building/#using-the-configuration-service, https://dev.twitch.tv/docs/extensions/reference/#helper-configuration, https://dev.twitch.tv/docs/extensions/life-cycle/#capabilities, https://dev.twitch.tv/docs/api/reference/extensions (checked 2026-12-01).

The console's Capabilities tab picks "No configuration", "Custom/My Own Service" or "Extensions Configuration Service"; `.claude/local/twitch.toml` records which.

| Segment | Delivered to | Set by |
|---|---|---|
| `broadcaster` | views on that channel | the broadcaster (front end `Twitch.ext.configuration.set('broadcaster', version, content)`) or the EBS |
| `developer` | views on that channel | the EBS only |
| `global` | every view of the extension | the EBS only |

- Each segment is at most 5 KB. `content` is a string: serialize JSON, keep it small, and never put secrets or personal data in it (every viewer on the channel receives it).
- Version every segment. On read, after `configuration.onChanged` fires, accept the versions the code knows, migrate older ones, and fall back to defaults when a segment is undefined.
- EBS: `GET` / `PUT /helix/extensions/configurations` with an `external` JWT, at most 20 requests per minute per client ID and broadcaster. Cache instead of reading per request. Active views on a channel do not receive `PUT` updates live (https://dev.twitch.tv/docs/api/reference/extensions#set-extension-configuration-segment); broadcast via Extension PubSub when open views must update immediately.
- Required configuration: the console's required-configuration string and the one set per channel (`PUT /helix/extensions/required_configuration`) must match or the extension does not load. Changing it hides the extension on every channel until each is reconfigured; it is a `design-gated` decision.
- The config view (`mode=config`) is shown on install; the live config view appears in the dashboard's Live module and can pop out. Only the broadcaster sees them, but still verify the role on the EBS.
- A custom configuration backend instead of the service is `design-gated` and engages `security-engineer`.
