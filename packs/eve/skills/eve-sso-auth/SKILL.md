---
name: eve-sso-auth
description: Load before writing or reviewing EVE SSO code — the OAuth 2.0 authorization code flow with a client secret or PKCE, state handling, the code exchange, JWT access-token validation against the SSO JWKS, token refresh and rotation, revocation and token storage.
---

# EVE sso auth

Endpoints come from the metadata document https://login.eveonline.com/.well-known/oauth-authorization-server: the URLs may change, so fetch them from it and cache them for a reasonable time (CCP's example caches the metadata and JWKS for 5 minutes). Checked 2026-12-01: issuer `https://login.eveonline.com`, authorize `/v2/oauth/authorize`, token `/v2/oauth/token`, revoke `/v2/oauth/revoke`, JWKS `https://login.eveonline.com/oauth/jwks`, `code_challenge_methods_supported: ["S256"]`. The v1 endpoints are removed.

Pick the flow by where the secret can live (https://developers.eveonline.com/docs/services/sso/):

- **Web server**: the backend holds the client secret and authenticates the token request with HTTP Basic (client ID and secret).
- **PKCE** (desktop, mobile, browser-only): no secret ships. Verifier: 32 random bytes, base64url; challenge: base64url SHA-256 of it without padding, `code_challenge_method=S256`; the token request sends `client_id` and `code_verifier`.

Authorization request: `response_type=code`, `client_id`, `redirect_uri` (must match a callback URL registered on the application), `scope` (space-separated, each enabled on the application), `state` (random, bound to the user's session, checked on return). The code is single-use and short-lived. Token requests are `application/x-www-form-urlencoded` bodies; JSON bodies and query strings are rejected. Repeated failed token requests get 429: honor `Retry-After`.

The login button uses one of CCP's "Log in with EVE Online" images (white or black, large or small, linked from the SSO docs page). The user picks the character and must consent to all requested scopes or cancel.

Validate every access token before trusting it (`references/jwt-validation.md`): signature against the JWKS key matching the token's `kid` and `alg`, issuer, audience (client ID and `"EVE Online"`), expiry, then read the character ID from `sub` and the scopes from `scp`. An expired token is refreshed, not reused.

Refresh: `grant_type=refresh_token` (`application/x-www-form-urlencoded`) with the stored refresh token, authenticated with HTTP Basic (client ID and secret) for web servers or `client_id` in the body (no secret) for PKCE clients (https://developers.eveonline.com/docs/services/sso/, `token_endpoint_auth_methods_supported` in the metadata document). The response may carry a new refresh token; store it, replacing the old one, atomically with the access token. Refresh tokens are long-lived until the user revokes the application. A scope the SSO no longer offers fails the refresh: re-run the authorization flow with the current scope list.

Storage: refresh tokens are credentials to a player's account data. Encrypt them at rest, key them by character ID and client ID, never log them, never put them in fixtures, the tracker or `.claude/local/`. Access tokens stay in memory. Revoke the refresh token at `/v2/oauth/revoke` (`application/x-www-form-urlencoded` with `token=<refresh_token>` and `token_type_hint=refresh_token`, using the same client authentication as the token endpoint per `revocation_endpoint_auth_methods_supported` in the metadata document) when the user unlinks a character.

Not stated in current CCP docs (treat as unverified, design defensively): the exact access-token lifetime (read `exp`), whether `scp` can be a string instead of an array (accept both), the `owner` claim and other claims, and what besides user revocation invalidates a refresh token.
