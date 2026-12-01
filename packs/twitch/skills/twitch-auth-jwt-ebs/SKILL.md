---
name: twitch-auth-jwt-ebs
description: Load before writing or reviewing the Twitch Extension Backend Service (EBS) — verifying Helper JWTs, signing external JWTs, handling and rotating the extension secret, and calling the Twitch API from the EBS.
---

# Twitch auth, JWT and EBS

The EBS is the trust boundary; the front end is code every viewer controls. Details, claims and endpoint auth with sources: `references/jwt-and-secrets.md`.

Incoming requests:

- The front end sends `auth.token` from `onAuthorized` in a header (the reference example uses `x-extension-jwt`; an `Authorization: Bearer` header is equally common, pick one and document it).
- Verify the signature with the base64-decoded secret, pin the algorithm (read `alg` from a real Helper token; never accept `none` or a list from the token), reject expired tokens, and read `role`, `channel_id`, `opaque_user_id` and `user_id` only from the verified payload.
- Authorize per route: settings changes need `role === "broadcaster"` for that `channel_id`; viewer actions key on `U`-prefixed opaque IDs or, after identity share, `user_id`. `A`-prefixed IDs are transient and never stored. When `is_unlinked` is true or a user revokes identity share, stop associating their `user_id` and delete stored Twitch Data on revocation, user/Twitch request or termination (DSA §VI.E–F, Schedule 1.C, https://legal.twitch.com/legal/developer-agreement/).
- Answer CORS for the extension's origin only: `https://<extension_id>.ext-twitch.tv` in Hosted Test and Released (https://dev.twitch.tv/docs/extensions/#ext-twitchtv) and the Testing Base URI origin in Local Test. HTTPS or WSS only.

Outgoing calls:

- Sign a short-lived JWT per call with `role: "external"`, the owner's `user_id`, `exp` with a small buffer, and `channel_id` and `pubsub_perms` when the endpoint needs them. Send it as `Authorization: Bearer <jwt>` with the headers the endpoint page lists.
- Bits product and transaction endpoints and `extension.bits_transaction.create` use an app access token of the extension's client ID instead.

Secrets: the secret comes from the environment or a secret store named in `.claude/local/twitch.toml` (`secret_env`), never from the repository or the front end. Rotation (Create Extension Secret, activation delay ≥ 300 s, the previous secret expires about an hour later) is a console or Helix action the user authorizes; during rotation verify against every active secret. Tests sign tokens with a throwaway test secret.
