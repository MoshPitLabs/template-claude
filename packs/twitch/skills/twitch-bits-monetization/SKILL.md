---
name: twitch-bits-monetization
description: Load before designing, changing or reviewing Bits in Twitch Extensions or subscription-status features — product catalog and SKUs, useBits flow, transaction receipts and fulfilment, loopback testing.
---

# Twitch bits and monetization

Monetization is `design-gated` and engages `security-engineer`. Rules, fields and endpoints with sources: `references/bits.md`.

Flow:

1. Show Bits UI only while `Twitch.ext.features.isBitsEnabled` is true (mandatory for monetized extensions) and update on `features.onChanged`.
2. `Twitch.ext.bits.getProducts()` for the catalog (it can fail on old mobile apps); never hard-code costs.
3. `Twitch.ext.bits.useBits(sku)` starts the Twitch-controlled Bits transaction; `onTransactionCancelled` for the cancel path.
4. `onTransactionComplete(tx)` fires for the initiating viewer (`initiator: "current_user"`) and, when the product has `Broadcast` enabled, other viewers (`"other"`). Only the initiating viewer (`initiator === "current_user"`) should send `tx.transactionReceipt` to the EBS; the EBS verifies it with the extension secret, checks `topic` is `bits_transaction_receipt`, the product and `in_development`, and fulfils idempotently keyed on the transaction ID. Alternatively fulfil from the `extension.bits_transaction.create` EventSub event (webhook or conduit; not WebSocket; check `product.in_development`, which is `true` with `bits: 0` for test transactions) and reconcile with Get Extension Transactions.
5. Never fulfil from a front-end call alone, and never grant production fulfilment for an `in_development` transaction.

Policy (guidelines 6.2, 6.4–6.5; details in `references/bits.md`): never use Bits for pay-to-play access, music/AV jukeboxes, gambling with monetary rewards, random loot boxes, sweepstakes/contests, wagering/betting, VOIP or free-form user-/broadcaster-specified items. Never describe Bits in Extensions as "cheering", "donation", "support", "money transmission", "purchase", "spend", "buy" or "insert" in UI or marketing copy.

Catalog: SKUs are permanent, products cannot be deleted (deprecate them), amounts are 1–10000 Bits, at most 250 products, "In Development" products are hidden from released versions. Catalog changes are console or Helix writes the user authorizes.

Testing: `Twitch.ext.bits.setUseLoopback(true)` simulates Bits transactions locally; on your own channel in Local or Hosted Test, redemptions succeed without using Bits.

Subscription status: `Twitch.ext.viewer.subscriptionStatus` (`tier` `1000` / `2000` / `3000`, or null) only while `features.isSubscriptionStatusAvailable`; the broadcaster can withhold it.
