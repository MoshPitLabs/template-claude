# Validating an EVE SSO access token

Sources: https://developers.eveonline.com/docs/services/sso/ (section on validating JWT tokens), https://login.eveonline.com/.well-known/oauth-authorization-server, https://login.eveonline.com/oauth/jwks (all checked 2026-12-01).

1. Fetch the metadata, then the JWKS from its `jwks_uri` (the docs say the JWKS URL is not guaranteed to be static), and cache both briefly; refetch when a token names a `kid` not in the cache (keys rotate). On 2026-12-01 the JWKS held an `RS256` key with `kid` `JWT-Signature-Key` and an `ES256` (P-256) key. Select the key by the token header's `kid` and allow only the algorithms the JWKS lists for it; never accept `none` or an HMAC algorithm.
2. Verify the signature with a maintained JWT library, not hand-written crypto.
3. `iss`: accept `https://login.eveonline.com` and `login.eveonline.com`. The docs prose writes the URL with a trailing slash, while the metadata issuer has none; normalize a trailing slash rather than reject it. (The docs' example code lists `logineveonline.com`, a typo; do not copy it.)
4. `aud`: an array that must contain both your application's client ID and `"EVE Online"`. Check both.
5. `exp`: Unix seconds; reject expired tokens (allow only a small grace period, as `jose` libraries offer) and refresh them.
6. `sub`: `CHARACTER:EVE:<character_id>`. Parse the ID from it and compare it with the character the request acts for. `name` is the character name.
7. `scp`: the granted scopes (documented as an array; accept a single string too). Check that every scope the route needs (spec `security`) is present before calling ESI.

A token that fails any step is rejected without calling ESI (an invalid token costs 5 rate-limit tokens and an error-limit error). Log the failure reason, never the token.
