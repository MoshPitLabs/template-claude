---
name: eve-rate-limits-caching
description: Load before writing or reviewing ESI request handling — rate-limit groups and token buckets, the error limit, 420 and 429 handling, Expires, ETag and Cache-Control, conditional requests, X-Pages, cursor and from_id pagination, retries and downtime.
---

# EVE rate limits and caching

Two budgets apply at once (https://developers.eveonline.com/docs/services/esi/rate-limiting/, https://developers.eveonline.com/docs/services/esi/best-practices/):

- **Rate limit** (routes with `x-rate-limit` in the spec or `X-Ratelimit-*` in the response; "Rate limiting isn't active on all routes yet"). A floating window per rate-limit group and bucket key: `<applicationID>:<characterID>` for authenticated calls, `<sourceIP>` (or `<sourceIP>:<applicationID>` with a token) otherwise. Each request's tokens return to the bucket one window after it was made. Costs: 2XX 2 tokens, 3XX 1, 4XX 5 (not 429), 5XX 0. Headers `X-Ratelimit-Group`, `X-Ratelimit-Limit` (`<tokens>/<window>`, window in `m` minutes or `h` hours, for example `150/15m`), `X-Ratelimit-Remaining`, `X-Ratelimit-Used` (tokens this request cost); over the limit a 429 with `Retry-After` (seconds until a request fits). Some routes have a limiter in EVE server code that returns 429 without those headers.
- **Error limit** (routes without the new rate limiting): at most 100 non-2xx/3xx responses in a fixed one-minute window; after that every request is discarded with 420 on all ESI routes, rate-limited ones included, until the window ends. Headers `X-ESI-Error-Limit-Remain` (errors left), `X-ESI-Error-Limit-Reset` (seconds left in the window). A response carries either these or the `X-Ratelimit-*` headers, never both.

Group sizes are in the spec (`x-rate-limit.max-tokens`, `window-size`); on 2026-11-19 every window was `15m`, from 15 tokens (`char-notification`) to 12000 (`market-order`). Read them from the spec at the pin, do not copy numbers into code comments as facts.

Client rules:

- One shared client per process tracks each group and bucket key from the response headers and waits instead of sending when the remaining budget would not cover the request. The limits mark where the line is, not a target: most applications need far fewer requests. Do not run at the limit, slow down as `X-Ratelimit-Remaining` approaches zero, spread requests over time (a burst is fine, not every window), and schedule periodic jobs a period after the last one finished, not on a fixed `*/5` cron.
- On 429 wait `Retry-After`; on 420 stop all ESI calls until `X-ESI-Error-Limit-Reset`; on 5XX retry a bounded number of times with exponential backoff and jitter; never retry a 4XX unchanged. Ignoring these signals can get the application banned.
- Cache every response until it expires and do not request it again before then. Requesting before `Expires` at best returns the cached copy and at worst counts as circumventing the cache, which can get the application banned. Store `ETag` and send `If-None-Match` (or `If-Modified-Since` with `Last-Modified`); a 304 costs 1 token. Never add cache-busting parameters or headers. POST routes send no cache headers even where ESI caches internally. On routes with event-based invalidation (`skills`, `skillqueue` first, more over time) `Expires` is kept only for compatibility: follow `Cache-Control`.
- Pagination, as the operation declares (`references/pagination.md`): `page` plus `X-Pages`; cursors `before`/`after`/`limit` on routes released since mid-2025; `from_id` on wallet transactions.
- Downtime: CCP schedules ESI changes "during downtime (11:00 UTC)" (https://developers.eveonline.com/blog/upcoming-esi-maintenance-2025-06-03) and ESI's date changes at 11:00 UTC; expect errors around then. Check `GET /meta/status` (per-route OK, Degraded, Down, Recovering) instead of probing failing routes; `GET /status` is the cluster status.

Fixtures for tests carry these headers so the client's budget, cache and pagination logic is tested without live calls.
