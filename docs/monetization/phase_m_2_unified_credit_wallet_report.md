# Phase M.2 — Unified AI Credit Wallet & Source-Aware Refund Report

## 1. Confirmed Original Refund Bug
`refund_ai_credits()` (`app/modules/ai/service.py`) and `_refund_credits()` (`app/modules/daily_vibe/service.py`) unconditionally refunded failed/rejected AI requests into `paid_credits`, even when `reserve_ai_credits()` originally deducted from `free_daily_remaining`.

## 2. Root Cause
No reservation record persisted which credit source(s) were deducted for a request, so refunds blindly credited `paid_credits`.

## 3. Files Modified / Created
- **Created:**
  - `backend/alembic/versions/0010_unified_credit_wallet.py`
  - `backend/tests/test_unified_credit_wallet.py`
  - `docs/monetization/credit_wallet_architecture.md`
  - `docs/monetization/phase_m_2_unified_credit_wallet_report.md`
- **Modified:**
  - `backend/app/modules/ai/models.py` — added source columns + `AICreditReservation` + `AICreditLedgerEntry`
  - `backend/app/modules/ai/schemas.py` — backward-compatible optional defaults on `AICreditBalanceOut`
  - `backend/app/modules/ai/service.py` — centralized priority, atomic conditional UPDATE + `FOR UPDATE`, source-aware reserve/settle/refund/grant
  - `backend/app/modules/daily_vibe/service.py` — switched to shared `reserve_ai_credits_detailed()`, `settle_credit_reservation()`, `refund_ai_credits()`, removed dead `_refund_credits()`
  - `backend/app/modules/entitlements/service.py` — monthly tester grants now deposit into `tester_credits` with idempotency key + ledger entry
  - `backend/app/shared/model_registry.py` — registered new models

## 4. Verification Summary
- **`compileall`:** exit `0`
- **Targeted `pytest` (`test_unified_credit_wallet.py`, `test_entitlements.py`, `test_ai.py`, `test_admin.py`):** **`10/10 passed`** (exit `0`), including:
  - Free credit refunds back to `free_daily_remaining`, not `paid_credits`
  - Multi-source mixed reservation & exact per-source refund across all priority buckets
  - Duplicate refund & duplicate settlement idempotency
  - Concurrent overspend test (`test_ai_utilities_and_credit_quota`) — passed after adding atomic conditional `UPDATE`
  - `grant_credits_to_source()` idempotency & ledger entry verification
  - Alembic migration upgrade/downgrade test (`0010_unified_credit_wallet`)
- **Flutter compatibility:** Zero breaking changes to `AICreditBalanceOut` (existing fields preserved; new fields default to `0`). No Flutter source edits required.

## 5. Known Limitations & Remaining Risks
- Existing callers in `ai_document_lab`, `ai_writing_lab`, `ai_vision_studio`, and `ai_productivity_lab` still call the backward-compatible `reserve_ai_credits()` / `refund_ai_credits()` wrapper (which tracks reservations automatically by user + cost). Passing explicit `reservation` objects in a follow-up cleanup will make concurrent multi-request refunds within the same user even tighter.
- Google Play Billing, subscriptions, credit packs, and AdMob remain intentionally unimplemented (Phase M.3+).

## 6. Final Verdict
**READY FOR PREMIUM SUBSCRIPTION INTEGRATION**
