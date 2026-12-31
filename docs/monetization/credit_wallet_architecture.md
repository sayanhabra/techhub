# TechHub+ Unified AI Credit Wallet Architecture

## 1. Credit Sources & Priority Policy
Deduction priority is centralized in `app/modules/ai/service.py` (`DEDUCTION_PRIORITY`):

1. `free` → `ai_credit_balances.free_daily_remaining` (daily UTC reset)
2. `tester` → `ai_credit_balances.tester_credits` (internal tester monthly grants)
3. `subscription` → `ai_credit_balances.subscription_credits` (period grants from active `UserSubscription`)
4. `bonus` → `ai_credit_balances.bonus_credits` (promotional/bonus credits)
5. `legacy_paid` → `ai_credit_balances.paid_credits` (pre-`0010` unattributed balance)
6. `purchased` → `ai_credit_balances.purchased_credits` (reserved for future Play Billing packs)

Expiring and free credits are always consumed before purchased credits.

## 2. Database Schema
### Migration `0010_unified_credit_wallet`
- **`ai_credit_balances`**: Extended with `subscription_credits`, `tester_credits`, `bonus_credits`, `purchased_credits` (all `server_default='0'`). Existing `free_daily_remaining` and `paid_credits` are preserved untouched.
- **`ai_credit_reservations`**: Records `id`, `user_id`, `request_id` (unique nullable), `credit_cost`, `status` (`reserved` | `settled` | `refunded` | `cancelled`), `source_allocations_json`, `reason`, `resolved_at`.
- **`ai_credit_ledger`**: Append-only audit trail recording `user_id`, `reservation_id`, `transaction_type`, `credit_source`, `amount`, `balance_before`, `balance_after`, `idempotency_key` (unique nullable), `status`, `reason`. Never stores raw prompts, images, or payment credentials.

### Migration `0011_subscription_foundation`
- **`subscription_plans`**: Catalog of plans (`code`, `display_name`, `description`, `billing_period`, `monthly_ai_credits`, `google_play_product_id`, `active`).
- **`user_subscriptions`**: User subscription state (`user_id`, `plan_id`, `status`, `provider`, `provider_subscription_reference`, `current_period_start`, `current_period_end`, `auto_renewing`, `cancelled_at`, `last_grant_period_key`).

## 3. Lifecycle & Hardening (Phase M.3)
1. **Reserve** (`reserve_ai_credits_detailed`): Atomic conditional `UPDATE ... WHERE col >= take` (plus `FOR UPDATE` on PostgreSQL) with retry loop up to 5 attempts. Creates `AICreditReservation` + `reservation` ledger entries.
2. **Settle** (`settle_credit_reservation`): Atomic `UPDATE ... WHERE status = 'reserved' SET status = 'settled'`. Idempotent. Writes `settlement` ledger entries.
3. **Refund** (`refund_ai_credits`): Atomic `UPDATE ... WHERE status = 'reserved' SET status = 'refunded'`. Restores every bucket recorded in `source_allocations_json`. Unknown or already-settled reservations return `False` without minting credits.
4. **Grant** (`grant_credits_to_source`): Idempotent by `idempotency_key`; writes `allocation` ledger entry.
5. **Daily Free Reset** (`get_or_refresh_credits`): Uses conditional `UPDATE ... WHERE last_free_reset_date < today` with `RETURNING` so only the winning updater logs a `free_credit_reset` ledger entry.
6. **Reserved Credits Exposure** (`get_reserved_credits` / `AICreditBalanceOut.reserved_credits`): Optional field defaulting to `0` on `AICreditBalanceOut`, populated accurately by `GET /api/v1/ai/credits`.
7. **Expiration** (`expire_credits_for_source`): Idempotent bucket expiration with `expiration` ledger entry; explicitly rejects `purchased` credits.
8. **Reconciliation** (`reconcile_user_wallet`): Strictly read-only diagnostic helper detecting negative balances, negative reserved totals, and mismatched reservation allocation sums.

## 4. Entitlement Resolution Order
Evaluated server-side in `app/modules/entitlements/service.py` (`resolve_entitlements`):
1. Active Internal Tester (`internal_tester`)
2. Active verified `UserSubscription` (`get_active_subscription`) **OR** legacy `User.is_premium` (`premium`)
3. Free (`free`)

Revoking an internal tester never revokes an independently active paid `UserSubscription`.

## 5. Legacy Balance, Locking Strategy & Rollback
- Existing `paid_credits` values are **never** silently reclassified as `purchased_credits` or `tester_credits`.
- No historical ledger entries are fabricated.
- **PostgreSQL locking:** `_select_wallet_stmt()` uses `SELECT ... FOR UPDATE` on PostgreSQL; `reserve_ai_credits_detailed()` additionally uses atomic conditional `UPDATE ... WHERE col >= take` with up to 5 retry attempts so overspend is impossible even on dialects without row locks (SQLite).
- **Unique idempotency constraints:** `ai_credit_reservations.request_id` and `ai_credit_ledger.idempotency_key` are database-enforced unique columns.
- Downgrading `0011` removes `user_subscriptions` and `subscription_plans` while preserving all wallet tables and balances.
- Downgrading `0010` drops `ai_credit_ledger`, `ai_credit_reservations`, and the 4 new columns cleanly while leaving `free_daily_remaining` and `paid_credits` intact.
