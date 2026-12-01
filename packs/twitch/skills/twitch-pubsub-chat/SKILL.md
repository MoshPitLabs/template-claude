---
name: twitch-pubsub-chat
description: Load before designing or reviewing Twitch Extension messaging — Extension PubSub (Twitch.ext.send / listen, Send Extension PubSub Message from the EBS) and extension chat messages.
---

# Twitch extension PubSub and chat

Sources: https://dev.twitch.tv/docs/extensions/reference/#send, #listen; https://dev.twitch.tv/docs/extensions/building/#broadcasting-via-pubsub; https://dev.twitch.tv/docs/api/reference/extensions#send-extension-pubsub-message, #send-extension-chat-message (checked 2026-12-01).

Extension PubSub is not legacy Twitch PubSub. Legacy PubSub is deprecated (change log 2025-04-15) and its material does not apply; Extension PubSub is still documented and was changed on 2026-11-10.

Extension PubSub:

- Topics: `broadcast` (one channel), `global` (every channel, EBS only), `whisper-<opaqueUserId>` (uses `auth.userId` / `opaque_user_id` from `onAuthorized`, not the real numeric Twitch `user_id`; https://dev.twitch.tv/docs/extensions/reference/#listen). The front end listens with `Twitch.ext.listen(target, cb)` and `cb` gets `message` as a string; validate and bound it before use.
- The EBS sends with `POST /helix/extensions/pubsub`: body `target`, `broadcaster_id` (omit only when `is_global_broadcast` is true), `is_global_broadcast`, `message`; JWT with `role`, `exp`, `channel_id` and `pubsub_perms.send` covering the target.
- Limits: 5 KB per message. The building page says 1 message per second per channel, the API reference 100 per minute per client ID and broadcaster; design for 1 per second. Batch state, send diffs or a version number, and let clients fetch the full state from the EBS (stagger requests to avoid every viewer calling at once).
- Version the message format; the released and the in-test version may read the same topic.

Extension chat:

- `POST /helix/extensions/chat` sends as the extension, JWT role `external` or `broadcaster`, at most 280 characters, 12 messages per minute per broadcaster, extension and version. Check `Twitch.ext.features.isChatEnabled` first, and describe the chat behavior in the console description (guideline 4.2).
- Text a viewer typed reaches chat only after identity share (guideline 7.1) and a moderation decision in the design.

Both are `design-gated` when the format or the sending pattern changes; sending to a real channel needs the user's authorization.
