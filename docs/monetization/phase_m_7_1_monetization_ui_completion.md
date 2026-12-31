# Phase M.7.1 — Monetization UI Completion, Localization & Regression Hardening

## 1. Summary of Completed Work
- **Full EN / BN / HI Localization (31 new ARB keys):**
  - Updated `lib/l10n/app_en.arb`, `lib/l10n/app_bn.arb`, and `lib/l10n/app_hi.arb`.
  - Localized `MonetizationHubScreen`, `CreditHistoryScreen`, and `PurchaseHistoryScreen` (including `monetizationAvailableCreditsLabel(count)` placeholder metadata).
  - Verified Bengali (`ফ্রি প্ল্যান`) and Hindi (`फ़्री प्लान`) rendering cleanly at `1.5x` text scale with zero overflow.
- **Yearly Subscription Monthly Credit Grant Carry-Forward Fix:**
  - **Audit finding:** `grant_due_monthly_subscription_credits()` was previously called only in `GET /api/v1/subscriptions/current` and RTDN webhooks — **not** on direct wallet reads or AI reservations.
  - **Minimal fix:** Wired `grant_due_monthly_subscription_credits()` into:
    - `backend/app/modules/ai/router.py` (`GET /api/v1/ai/credits`)
    - `backend/app/modules/ai/service.py` (`reserve_ai_credits_detailed()` when `not in_transaction`, zero recursion and zero unexpected commits inside outer transactions)
  - Added regression test `backend/tests/test_yearly_grant_on_ai_credits.py`.
- **Listener & Wallet Single-Source Audit:**
  - Confirmed one active `BillingStoreClient` listener per `SubscriptionController` lifecycle, zero duplicate wallet states, and `entitlementProvider` as the single source of truth.

## 2. Entitlement Display Matrix
| Feature | Free | Premium | Internal Tester |
| --- | :---: | :---: | :---: |
| View credit balance | Yes | Yes | Yes |
| Buy credit packs | Yes | Yes | Policy-permitted (verified flow) |
| View credit & purchase history | Yes | Yes | Yes |
| Purchase Premium | Yes | Active | Disabled (no prompt) |
| Manage paid subscription | No | Yes (Play URL) | No |

## 3. Remaining Non-Blocking Limitations
- `PremiumSubscriptionScreen` and `CreditStoreScreen` still contain a few clean English helper labels that can be moved to ARB in a future polish pass.
- Google Play Console products, service-account credentials, Pub/Sub RTDN endpoint, and local PG migration verification (`0012`–`0015`) remain pending sandbox setup.
- **Production Neon DB:** Confirmed **untouched**.

## 4. Final Verdict
**B. READY WITH NON-BLOCKING LIMITATIONS** *(ready to begin AdMob development in the next phase; sandbox setup pending).*
