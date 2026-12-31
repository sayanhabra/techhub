# Phase M.5 — AI Credit Recharge & Google Play Consumable Purchase System

## 1. Architecture Summary
Extends the existing TechHub+ unified AI credit wallet (`0010_unified_credit_wallet`) and Google Play provider architecture (`0011`–`0013`) with consumable one-time AI credit packs usable by **both Free and Premium users**.

## 2. Provisional Credit Pack Catalog
| Code | Google Play Product ID | Credits (Provisional) |
| --- | --- | ---: |
| `credits_100` | `techhub_credits_100` | `100` |
| `credits_250` | `techhub_credits_250` | `250` |
| `credits_600` | `techhub_credits_600` | `600` |

- No hardcoded prices in backend or Flutter — Google Play supplies localized pricing.
- Client never supplies credit quantity; server always derives it from `credit_packs`.

## 3. Database Migration (`0014_ai_credit_recharge`)
- **`credit_packs`**: `code`, `google_play_product_id` (unique), `display_name`, `description`, `credits`, `active`, `sort_order`.
- **`credit_purchases`**: `user_id`, `pack_id`, `google_play_product_id`, `provider`, `purchase_token_hash` (unique SHA-256), `purchase_token_encrypted`, `purchase_token_key_id`, `external_order_id`, `purchase_state`, `acknowledgement_state`, `consumption_state`, `granted_credits`, `purchased_at`, `verified_at`, `consumed_at`, `revoked_at`, `last_error`.

## 4. API Routes (`/api/v1/credits`)
- `GET /api/v1/credits/packs` — active credit pack catalog metadata
- `POST /api/v1/credits/google-play/verify` — server-side verify, grant to `purchased_credits` (`idempotency_key="credit_purchase:<token_hash>"`), and consume
- `POST /api/v1/credits/purchases/{purchase_id}/retry-consume` — safe consumption retry without double-granting
- `GET /api/v1/credits/purchases` — paginated owner-scoped purchase history
- `GET /api/v1/credits/history` — paginated owner-scoped unified wallet ledger history

## 5. Idempotency, Consumption & Expiry Guarantees
- External Google Play HTTP verify/consume calls run **outside** database row locks.
- Duplicate verify or cross-user token replay cannot grant duplicate credits (`409 Conflict` for cross-user).
- Consumption failure sets `consumption_state="consume_pending_retry"` (`needs_consume_retry=true`) while preserving the single granted credit allocation.
- `purchased_credits` survive daily UTC resets, subscription cancellations/expiries, and tester revocations.
- Failed AI requests refund back into `purchased_credits` without double-refunding.

## 6. Refund / Revocation Preparation (Phase M.6 RTDN)
- `mark_credit_purchase_revoked()` marks the purchase revoked and reports affected ledger entries.
- **Policy:** Never creates negative balances or silently deducts free/subscription credits; automated refund clawback is deferred to Phase M.6 RTDN policy review.

## 7. Google Play Console Setup Required
1. Create one-time consumable products `techhub_credits_100`, `techhub_credits_250`, and `techhub_credits_600` in Play Console under `com.techhub.techhub_app`.
2. Configure localized prices in Play Console.
3. Run `.\scripts\setup_and_verify_postgres.ps1` locally to verify migration `0014` on `techhub_m34_test`.
