# CCP sources for ESI and SSO facts

Checked 2026-12-01. Prefer the spec for anything route-shaped; these pages cover protocol behavior.

| Topic | Source |
|---|---|
| Spec (OpenAPI 3.1; 3.0 variant at `/meta/openapi-3.0.json`) | https://esi.evetech.net/meta/openapi.json?compatibility_date=YYYY-MM-DD |
| Compatibility dates, changelog, route health | https://esi.evetech.net/meta/compatibility-dates, https://esi.evetech.net/meta/changelog, https://esi.evetech.net/meta/status |
| ESI overview (authentication, compatibility date, what gets a new date, support, bans) | https://developers.eveonline.com/docs/services/esi/overview/ |
| Best practices (User-Agent, error limit, caching, ETag) | https://developers.eveonline.com/docs/services/esi/best-practices/ |
| Rate limiting (groups, buckets, token costs, headers) | https://developers.eveonline.com/docs/services/esi/rate-limiting/ |
| Pagination | https://developers.eveonline.com/docs/services/esi/pagination/x-pages/, https://developers.eveonline.com/docs/services/esi/pagination/cursor-based/, https://developers.eveonline.com/docs/services/esi/pagination/from-id/ |
| SSO | https://developers.eveonline.com/docs/services/sso/, https://login.eveonline.com/.well-known/oauth-authorization-server |
| Static data (SDE API, zips) | https://developers.eveonline.com/docs/services/static-data/, https://sde.evetech.net/ |
| Image server | https://developers.eveonline.com/docs/services/image-server/ |
| Guides (static data names, ID ranges, routes, fittings, formulae) | https://developers.eveonline.com/docs/guides/staticdata/, https://developers.eveonline.com/docs/guides/id-ranges/ (index: https://developers.eveonline.com/docs/) |
| Third-party developer support (Discord `#3rd-party-dev-and-esi`, esi-issues, bans) | https://developers.eveonline.com/docs/support/ |
| Developer license agreement (must be signed before creating applications) | https://developers.eveonline.com/license-agreement |
| EVE Online EULA and Terms of Service | https://support.eveonline.com/hc/en-us/articles/8413329735580-EVE-Online-End-User-License-Agreement, https://support.eveonline.com/hc/en-us/articles/8414770561948-EVE-Online-Terms-of-Service |
| Botting and Real Money Trading (RMT) policies | https://support.eveonline.com/hc/en-us/articles/7370802950172-Botting, https://support.eveonline.com/hc/en-us/articles/7370633552284-Real-Money-Trading-RMT |
| Application registration | https://developers.eveonline.com/applications |
| API Explorer | https://developers.eveonline.com/api-explorer |
| Docs source | https://github.com/esi/esi-docs |
| ESI issues and feature requests | https://github.com/esi/esi-issues |
| Blog: versioned routes → compatibility dates (2025-07-10) | https://developers.eveonline.com/blog/changing-versions-v42-was-getting-out-of-hand |
| Blog: Swagger 2 → OpenAPI | https://developers.eveonline.com/blog/changing-specs-from-swagger-to-openapi |
| Blog: cursor pagination (2025-07-25) | https://developers.eveonline.com/blog/changing-pagination-turning-a-new-page |
| Blog: rate limiting introduced (2025-10-07) | https://developers.eveonline.com/blog/hold-your-horses-introducing-rate-limiting-to-esi |
| Blog: `/meta/status` replaces `/status.json` (2025-11-06) | https://developers.eveonline.com/blog/a-better-view-on-status-improving-esi-health-monitoring |
| Blog: event-based cache invalidation (2026-01-27) | https://developers.eveonline.com/blog/smarter-caching-when-events-drive-invalidation |
| Blog: market-order rate limit (2026-02-19) | https://developers.eveonline.com/blog/market-orders-rate-limit-rolls-out-on-february-24-2026 |
| Blog: legacy routes removed 2026-03-24 | https://developers.eveonline.com/blog/spring-cleaning-legacy-routes-removed-24-march-2026 |
| Blog: Swagger 2 specs removed 2026-08-11 | https://developers.eveonline.com/blog/goodbye-swagger-removing-the-last-remnants |
| Blog: SDE API, static `/universe` routes removed (2026-11-19) | https://developers.eveonline.com/blog/the-sde-over-http-static-data-dynamically |
| Blog: SDE rework (2025-09-22) | https://developers.eveonline.com/blog/reworking-the-sde-a-fresh-start-for-static-data |
| Blog: v1 SSO tokens removed (2025) | https://developers.eveonline.com/blog/removal-of-v1-authentication-tokens |
| Blog: SSO token endpoint rules (form body only, refresh may rotate) | https://developers.eveonline.com/blog/sso-endpoint-deprecations-2 |
