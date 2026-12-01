# ESI pagination

Sources: https://developers.eveonline.com/docs/services/esi/pagination/x-pages/, https://developers.eveonline.com/docs/services/esi/pagination/cursor-based/, https://developers.eveonline.com/docs/services/esi/pagination/from-id/, https://developers.eveonline.com/blog/changing-pagination-turning-a-new-page, the example code in https://github.com/esi/esi-docs/tree/main/snippets/examples (checked 2026-12-01). The operation's parameters in the spec show which scheme applies.

## X-Pages (offset)

- `page` query parameter, starting at 1; the `X-Pages` response header gives the total. Fetch page 1, read `X-Pages`, then request the remaining pages in order.
- If the cache expires between two pages, results can contain duplicates. When page 1 is within a few seconds of expiring, wait for the refresh, then fetch the whole set. All pages of one resource should share `Last-Modified`; if they differ, the data refreshed mid-fetch: refetch.
- Each page is a separate request against the budget. Market order pages per region add up (see `eve-market-and-bulk`).

## Cursor (before / after / limit)

- Used by a few routes and being added to others: routes that list information and are released since mid-2025 (at 2026-11-19: corporation projects and contributors, freelance jobs and participants, military campaign objectives, Paragon Hub SKINR listings). Existing X-Pages routes stay offset-based for now.
- Records are ordered by last-modified time, most recent last. A record cannot change without its last-modified time changing.
- `limit` is a maximum (you may receive fewer; the spec gives the range, 10–100 with default 10 at 2026-11-19). `before` returns older records, `after` newer ones. With neither, you get the most recent records. The response body carries `cursor.before` and `cursor.after`. The spec defines each route's parameters.
- Tokens are opaque position markers: never decode or build them, pass them back exactly as received. They stay valid a long time (a day or a week later is fine).
- Initial collection: request without cursor parameters, remember `cursor.after` from that first response, store the records, then follow `cursor.before` until a response is empty.
- Monitoring: request with the latest stored `after` token, store the records, follow `cursor.after` until a response is empty, and keep the newest `after` token for next time.
- Duplicates are normal: with `before` (a partly cached page) keep the stored record; with `after` (the record was updated) replace the stored record.

## from_id

- Wallet transactions (`/characters/{character_id}/wallet/transactions`, the corporation division route) go backwards in time only, most recent first.
- Request without `from_id` for the most recent records. Then pass the last record's `transaction_id` as `from_id`: the response contains that record and older ones. Stop when the response holds only the `from_id` record, or when you reach a record you already stored.
