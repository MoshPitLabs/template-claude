# Bits and monetization facts

Checked against dev.twitch.tv on 2026-12-01.

## Monetization guide (https://dev.twitch.tv/docs/extensions/monetization/)

- Two monetization types: Bits in Extensions and subscription status support (#introduction).
- Monetization onboarding is only for developers who are not Twitch partners or affiliates (#enabling-monetization). All broadcasters can install Bits-enabled extensions; checking `isBitsEnabled` is mandatory for monetized extensions (#configuring-monetization).
- Catalog fields (#bits-catalog-fields): SKU unique, no whitespace, at most 255 characters, cannot be changed after saving; amount 1–10000; "In Development" defaults to yes and controls whether `getProducts` returns the product in production.
- Catalog management (#managing-the-bits-product-catalog): at most 250 products; products cannot be deleted, only deprecated; redemptions on your own channel in a local or hosted testing state succeed without using Bits.
- Broadcast delivery (#if-the-viewer-is-logged-in): `onTransactionComplete` fires for other viewers (`initiator: "other"`) only if the product's `Broadcast` catalog toggle is enabled; otherwise it fires only for the initiating viewer (`"current_user"`).

## Policies (https://dev.twitch.tv/docs/extensions/guidelines-and-policies/#6-bits-in-extensions)

- Prohibited uses (6.2): 6.2.1 pay-to-play game access; 6.2.2 playing a specific musical track or audio-visual work (jukebox); 6.2.3 gambling with a monetary-value reward; 6.2.4 loot boxes with unknown/random items; 6.2.5 sweepstakes or contest entries; 6.2.6 wagering or betting on outcomes; 6.2.7 VOIP functionality; 6.2.8 items/experiences specified by broadcasters or end users (e.g., blank free-form text instead of pre-defined options).
- Prohibited wording (6.4–6.5): may not describe Bits in Extensions as "cheering" (6.4), or as a "donation", "support" (financial), "money transmission", "purchase", "spend", "buy", "insert" (e.g., likening Bits to quarters), or similar (6.5). Also subject to the Bits Acceptable Use Policy (https://www.twitch.tv/p/legal/bits-acceptable-use/).

## Helper (https://dev.twitch.tv/docs/extensions/reference/)

- `bits.getProducts()` → Promise of `{sku, displayName, cost: {amount, type: "bits"}, inDevelopment}`; may fail in the legacy developer rig or mobile apps before 6.4 (#getproducts).
- `bits.useBits(sku)` (#usebits), `bits.onTransactionCancelled(cb)` (#ontransactioncancelled), `bits.showBitsBalance()` (ignored on mobile, #showbitsbalance), `bits.setUseLoopback(bool)` (#setuseloopback; the heading spells it `setUseLoopBack`, the signature `setUseLoopback`).
- `bits.onTransactionComplete(cb)` (#ontransactioncomplete): `displayName`, `initiator` (`current_user` | `other`), `product`, `domainID`, `transactionID`, `transactionReceipt` (JWT verifiable with the developer secret, `topic` `bits_transaction_receipt`, `exp`, `data` with `transactionId`, `time`, `userId`, `product`). The page's table repeats some rows; decode a loopback or test receipt to confirm the exact shape before parsing it.
- `viewer.subscriptionStatus` `{tier}` with `1000`, `2000`, `3000`, or null (#subscriptionstatus); flag `features.isSubscriptionStatusAvailable` (#helper-feature-flags).

## API

- Get Extension Bits Products / Update Extension Bits Product: `GET` / `PUT /helix/bits/extensions`, app access token whose client ID is the extension's; `sku` ≤ 255 chars, `display_name` ≤ 255 bytes, `cost.amount` 1–10000; 429 when the catalog is full (https://dev.twitch.tv/docs/api/reference/extensions#get-extension-bits-products, #update-extension-bits-product).
- Get Extension Transactions: `GET /helix/extensions/transactions`, app access token, up to 100 IDs (https://dev.twitch.tv/docs/api/reference/bits#get-extension-transactions).
- EventSub `extension.bits_transaction.create` v1: app access token of the extension's client ID, condition `extension_client_id`, not WebSocket; event `id`, `broadcaster_user_id`, `user_id`, `product` (`name`, `bits`, `sku`, `in_development` — `true` with `bits: 0` for test transactions) (https://dev.twitch.tv/docs/eventsub/reference/extension#extension-bits-transaction-create).
