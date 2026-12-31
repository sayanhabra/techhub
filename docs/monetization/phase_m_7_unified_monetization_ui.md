# Phase M.7 — Unified Premium Subscription & AI Credit Store

## 1. Architecture Reused (Zero Duplicates)
- Single source of truth for entitlements: `entitlementProvider` (`lib/core/entitlements/entitlement_service.dart`).
- Single subscription controller & Play Billing listener: `subscriptionControllerProvider` (`lib/features/subscriptions/`).
- Single AI credit recharge controller: `creditRechargeControllerProvider` (`lib/features/credit_recharge/`).
- **Backend changes required:** **None** (all required APIs `/subscriptions/*`, `/credits/packs`, `/credits/purchases`, `/credits/history` were already implemented in Phases M.4–M.6).

## 2. New Screens (`lib/features/monetization/presentation/screens/`)
- **`MonetizationHubScreen`** — unified hub displaying truthful membership status (Free / Premium / Internal Tester), available AI credit balance, and entry points to:
  - `PremiumSubscriptionScreen` (reused from M.4)
  - `CreditStoreScreen` (reused from M.5 — explicitly usable by Free users)
  - `CreditHistoryScreen` (new, backed by `GET /api/v1/credits/history`)
  - `PurchaseHistoryScreen` (new, backed by `GET /api/v1/credits/purchases`)
  - **Manage Subscription** (opens official Google Play subscription management URL externally; never performs fake local cancellation)
- **`CreditHistoryScreen`** — user-friendly labels (`Daily Free Credits`, `Credit Grant`, `AI Credit Used`, `Credit Refund`, `Credits Expired`); never exposes raw tokens, idempotency keys, or internal bucket names.
- **`PurchaseHistoryScreen`** — safe purchase statuses (`Completed`, `Pending Verification`, `Processing`, `Canceled`, `Refunded / Revoked`); never exposes raw tokens or internal errors.

## 3. Production Safety & Next Steps
- Zero hardcoded prices or currency values.
- Zero backend changes; Neon production DB untouched.
- Full English/Bengali/Hindi ARB localization expansion and Google Play Console sandbox setup remain tracked for pre-release polish.
