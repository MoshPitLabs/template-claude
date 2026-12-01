# JWTs and secrets

Checked against dev.twitch.tv on 2026-12-01.

## Helper token claims (https://dev.twitch.tv/docs/extensions/reference/#jwt-schema)

| Claim | Meaning |
|---|---|
| `exp` | expiry, seconds since the epoch; verification fails after it |
| `opaque_user_id` | `U<…>` stable per account, safe for persistent data; `A<…>` transient anonymous session, never stored; blank in EBS-signed tokens; broadcasters get `U` + their user ID |
| `user_id` | real Twitch user ID, present only if the viewer shared identity |
| `channel_id` | numeric ID of the channel the front end is served on |
| `role` | `broadcaster`, `moderator`, `viewer`, or `external` (EBS-signed tokens) |
| `is_unlinked` | true if the user had shared identity and revoked it (a new opaque ID is issued; stop associating their `user_id` and delete stored Twitch Data per https://legal.twitch.com/legal/developer-agreement/ §VI.E–F) |
| `pubsub_perms` | `{listen: [...], send: [...]}`; `*` means all topics, an absent list means none |

## Signing and verifying (https://dev.twitch.tv/docs/extensions/building/)

- "The secret is base64 encoded"; decode it to bytes before signing or verifying (#signing-the-jwt; the API reference for Get Extension Secrets says the same).
- EBS tokens: `role: "external"`, `user_id` = the Twitch user ID that owns the extension, `exp` with a buffer for clock drift (#signing-the-jwt, #jwt-roles). The docs' Node example: `jwt.sign(payload, Buffer.from(secret, 'base64'), { expiresIn: '1d' })` — prefer a much shorter `exp`.
- Verification: `verify(<jwt>, <secret>)`; expired tokens fail (#verifying-the-jwt). The docs name no algorithm and give no role or channel checks; those are this pack's rules.
- Front end to EBS: the token goes in a header; the reference's `onAuthorized` example sends `x-extension-jwt` (reference/#onauthorized).

## Endpoint auth (https://dev.twitch.tv/docs/api/reference/extensions)

- JWT with role `external`: Get/Set Extension Configuration Segment, Set Extension Required Configuration, Get Extensions, Get/Create Extension Secret.
- JWT with `role`, `exp`, `channel_id`, `pubsub_perms`: Send Extension PubSub Message (global: `channel_id: "all"`, `pubsub_perms.send: ["global"]`).
- JWT with role `external` or `broadcaster`: Send Extension Chat Message.
- App access token of the extension's client ID: Get/Update Extension Bits Products, Get Extension Transactions, EventSub `extension.bits_transaction.create`.

## Secrets (building/#managing-extension-secrets; api/reference/extensions#create-extension-secret)

- A secret lives 100 years. Creating one removes the current secrets from service: the old one expires after one hour, the new one activates after `delay` seconds (minimum and default 300).
- Several secrets can be active during rotation; verify against each active one.
- Get Extension Secrets returns `content` base64-encoded (change log 2026-11-10).
