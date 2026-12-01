---
name: eve-scopes
description: Load before choosing, adding or removing EVE SSO scopes for an ESI application, or before calling corporation routes that need in-game roles — the scope list in the ESI spec, write scopes, application registration and x-required-roles.
---

# EVE scopes

The authoritative scope list is the ESI spec at the pinned date: `components.securitySchemes.OAuth2.flows.authorizationCode.scopes`; each operation names the scope it needs in `security` (`eve-api-lookups`). CCP's blog calls the OpenAPI specs and API Explorer "the source of truth for field names, scopes". On 2026-11-19 the spec listed 72 scopes, most in the form `esi-<area>.<action>.v1` and newer ones in the form `esi.<area>.<entity>:<action>` (`esi.activity.char:read`, `esi.cosmetic.char:read`). Copy names from the spec; never derive one from a pattern. `publicData` is not in the spec.

Scopes used by write operations at 2026-11-19 (each a design-gated, security-reviewed addition):

| Scope | Effect |
|---|---|
| `esi-mail.send_mail.v1`, `esi-mail.organize_mail.v1` | Send mail as the character; delete and label mail |
| `esi-fittings.write_fittings.v1` | Create and delete saved fittings |
| `esi-characters.write_contacts.v1` | Add, edit and delete contacts |
| `esi-fleets.write_fleet.v1` | Invite, kick and move fleet members, change fleet settings |
| `esi-calendar.respond_calendar_events.v1` | Respond to calendar events |
| `esi-ui.open_window.v1`, `esi-ui.write_waypoint.v1` | Open windows and set waypoints in the running client |

Read scopes with broad reach (wallets, assets, mail, location, corporation membership) need the same care: they expose other players' data the application then must protect.

Rules:

- Request the minimum set the shipped features use. A new scope makes users re-consent, so batch scope changes deliberately and record them in an ADR.
- A scope must be enabled on the application in the developer portal (https://developers.eveonline.com/applications) before it can be requested ("Applications can also only request scopes that they have assigned in the application registration", https://developers.eveonline.com/docs/services/sso/). Only the user changes the registration.
- After login, check the token's `scp` contains the scopes a route needs before calling it; degrade per feature when one is missing.
- CCP removes scopes (for example `esi-characterstats.read.v1` on 2025-06-11); the SSO then rejects authorizations and refreshes that request them. Compare `requested_scopes` with the spec when raising the compatibility date.

Corporation routes also need in-game roles, listed per operation in `x-required-roles` (for example `/corporations/{corporation_id}/wallets` needs `Accountant` or `Junior_Accountant`; corporation assets need `Director`). The character's roles come from `GET /characters/{character_id}/roles` (`esi-characters.read_corporation_roles.v1`). Check roles before calling instead of probing: every 4XX costs 5 rate-limit tokens and an error-limit error. The exact status and message ESI returns for a missing role is not in current CCP docs; handle any 4XX on those routes as "not permitted".
