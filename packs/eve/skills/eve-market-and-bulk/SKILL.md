---
name: eve-market-and-bulk
description: Load before fetching EVE market data (regional orders, prices, history, structure markets, public contracts) or writing any crawler, scheduler or job that requests many pages, regions, structures or characters from ESI.
---

# EVE market and bulk

Routes at 2026-11-19 (check the spec at the pin for TTLs and groups):

| Route | Notes |
|---|---|
| `GET /markets/{region_id}/orders` | `X-Pages`; cache 300 s; rate-limit group `market-order` (12000 tokens per 15 min) since 2026-02-24 |
| `GET /markets/prices` | cache 3600 s; error limit only |
| `GET /markets/{region_id}/history` | no `x-rate-limit` and no TTL in the spec; observed `Expires` at the next daily refresh; error limit only |
| `GET /markets/structures/{structure_id}` | `X-Pages`; cache 300 s; scope `esi-markets.structure_markets.v1` and in-game access to the structure's market |
| `GET /markets/{region_id}/types`, `/markets/groups` | error limit only |
| `GET /contracts/public/{region_id}` and its bids and items | `X-Pages`; error limit only |

CCP's guidance on the market-order limit (https://developers.eveonline.com/blog/market-orders-rate-limit-rolls-out-on-february-24-2026): 12000 tokens is enough to refresh every region at every cache expiry, "This is not an invitation to do that; please only fetch the data you're actually using", and "Respect the 5-minute cache — there's no benefit to polling faster". Apps it saw exceeding the limit used non-descriptive User-Agents.

Rules for bulk work:

- Size the job before writing it: regions, structures or characters × pages × refreshes per 15 minutes × 2 tokens, per group and bucket key, against `max-tokens`. Put the arithmetic in the ADR; keep a margin, do not plan to run at the limit.
- Fetch only the regions, structures and types the feature uses. Filter with the route's parameters (`order_type`, `type_id`) where the spec offers them.
- Refresh at most once per cache period, starting after the previous run finished; fetch all pages of one generation (`Last-Modified` equal on every page) or discard the run.
- Use bounded concurrency through the shared client that tracks budgets (`eve-rate-limits-caching`); never spread requests over extra IPs, applications or characters to multiply budgets.
- History changes daily: fetch it once per day per region and type needed, not per request.
- Static item data (names, groups, volumes) comes from the SDE (`eve-static-data`), never from per-type ESI calls inside a market crawl.

ESI is "a shared resource, do not abuse it" (https://developers.eveonline.com/docs/services/esi/best-practices/); abusive crawling can get the application banned. Commercial resale of the data conflicts with the developer license.
