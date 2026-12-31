# TechHub+ Wallet Expiry Policy

## 1. Per-Source Expiry Rules
| Credit Source | Column | Expiry Behavior |
| --- | --- | --- |
| `free` | `free_daily_remaining` | Resets daily at UTC midnight via `get_or_refresh_credits()`. Logs `free_credit_reset` ledger entry when updated. |
| `tester` | `tester_credits` | Granted monthly to active internal testers. Can be expired via `expire_credits_for_source(..., source="tester")`. |
| `subscription` | `subscription_credits` | Granted per active billing period. Can be expired at period end via `expire_credits_for_source(..., source="subscription")`. |
| `bonus` | `bonus_credits` | Promotional grants. May be expired via `expire_credits_for_source(..., source="bonus")` when campaign rules require it. |
| `legacy_paid` | `paid_credits` | Pre-`0010` balance preserved untouched. Never reclassified without authoritative evidence. |
| `purchased` | `purchased_credits` | **Protected from generic expiration.** `expire_credits_for_source(..., source="purchased")` explicitly raises `BadRequestError`. Remains spendable after subscription expiry. |

## 2. Idempotency & Audit Trail
- `expire_credits_for_source()` checks `ai_credit_ledger.idempotency_key` before expiring a bucket.
- Only non-empty buckets generate an `expiration` ledger entry (`amount = -before`, `balance_before = before`, `balance_after = 0`).
- Re-running with the same `idempotency_key` is a strict no-op returning `0`.

## 3. Delayed Refund & Expiry Edge Cases (Phase M.3.1)
| Scenario | Behavior | Ledger Record |
| --- | --- | --- |
| Free credit reserved before UTC reset, refunded after reset | Refund skipped so `free_daily_remaining` never exceeds daily allowance | `transaction_type="refund"`, `status="skipped_expired"`, `amount=0`, `reason="refund_skipped_after_reset:orig=<N>:<reason>"` |
| Tester / subscription credit reserved, bucket expired via `expire_credits_for_source`, then refunded | Refund skipped so expired credits are never resurrected | `transaction_type="refund"`, `status="skipped_expired"`, `amount=0`, `reason="refund_skipped_after_expiry:orig=<N>:<reason>"` |
| Purchased credit reserved, subscription expires, delayed refund arrives | Refund restores exact amount to `purchased_credits` | `transaction_type="refund"`, `status="refunded"`, `amount=+N` |
| Mixed-source reservation with partial-period expiry | Each source is evaluated independently: expired buckets skip refund, `purchased`/`bonus`/`legacy_paid` restore exact amount | One ledger row per source |
| Refund after settlement / settlement after refund / duplicate refund / duplicate settlement | Strictly no-op (`False` for refund) | None |
| Cross-user refund attempt | Atomic `WHERE user_id = :caller_id` rejects it (`False`) | None |

## 4. Reconciliation
- `reconcile_user_wallet()` provides a strictly read-only integrity check reporting:
  - Negative bucket balances
  - Negative reserved totals
  - Mismatched open reservation `source_allocations_json` sums vs `credit_cost`
- Automated jobs must never silently mutate wallet balances during reconciliation.
