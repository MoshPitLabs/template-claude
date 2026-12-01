# ESI pagination

Sources: https://developers.eveonline.com/docs/services/esi/pagination/x-pages/, https://developers.eveonline.com/docs/services/esi/pagination/cursor-based/, https://developers.eveonline.com/docs/services/esi/pagination/from-id/, https://developers.eveonline.com/blog/changing-pagination-turning-a-new-page (checked 2026-12-01). The operation's parameters in the spec show which scheme applies.

## X-Pages (offset)

- `page` query parameter, starting at 1; the `X-Pages` response header gives the total.
- Fetch page 1, read `X-Pages`, then the rest. All pages of one resource share `Last-Modified`; if they differ, the cache refreshed mid-fetch: refetch so the result comes from one generation. When page 1 is a few seconds from expiry, wait for the refresh first.
- Each page is a separate request against the budget. Market order pages per region add up (see `eve-market-and-bulk`).

## Cursor (before / after / limit)

- Used by routes released since mid-2025 (at 2026-11-19: corporation projects and contributors, freelance jobs and participants, military campaign objectives, Paragon Hub SKINR listings). Existing X-Pages routes stay offset-based for now.
- `limit` 10–100 (default 10). `after=0` starts from the beginning, `before=0` from the end; the two are mutually exclusive. The response body carries `cursor.before` and `cursor.after`.
- Treat cursor tokens as opaque. They stay valid a long time, so store `cursor.after` to poll for new records later.
- Duplicates are normal: when paging with `after`, replace a stored record with the new copy; with `before`, keep the stored one.

## from_id

- Wallet transactions (`/characters/{character_id}/wallet/transactions`, the corporation division route): pass `from_id` to get records older than that ID; repeat with the smallest ID received.
