# TechHub+ — Global Internal Tester Mode & Premium Entitlement Guide

## 1. Architecture Overview
TechHub+ separates **build presentation** from **server-authoritative authorization**:

- **Production Mode (default):** `INTERNAL_TESTING=false`, Android flavor `production` (`com.techhub.techhub_app`, label `TechHub+`).
- **Internal Tester Mode:** `INTERNAL_TESTING=true`, Android flavor `internal` (`com.techhub.techhub_app.internal`, label `TechHub+ Beta`).
- **Security rule:** `--dart-define=INTERNAL_TESTING=true` **never** unlocks premium features or backend privileges by itself. A modified APK or flipped flag cannot bypass backend authorization.

## 2. Backend Authorization & Database Schema
- Migration: `backend/alembic/versions/0008_internal_testers.py` (reversible `upgrade()` / `downgrade()`).
- Table: `internal_testers` (`user_id` unique FK to `users.id`, `enabled`, `expires_at`, `ai_credit_allowance`, `last_grant_month`, `revoked_at`, `created_by`).
- Existing users, subscriptions, and credit balances are **completely untouched**.

### Environment Variables (`backend/.env.example`)
```env
INTERNAL_TESTER_ENTITLEMENTS_ENABLED=false
INTERNAL_TESTER_AI_MONTHLY_CREDITS=100
INTERNAL_TESTER_DAILY_AI_REQUEST_LIMIT=15
INTERNAL_TESTER_DEFAULT_EXPIRY_DAYS=30
```

## 3. Entitlement Resolution Order
`GET /api/v1/account/entitlements` (authenticated, owner-only):
1. Active internal tester (`INTERNAL_TESTER_ENTITLEMENTS_ENABLED=true`, `enabled=true`, `revoked_at IS NULL`, unexpired) → `access_level: "internal_tester"`, `premium_enabled: true`, `ads_enabled: false`, `subscription_required: false`, bounded `ai_credit_limit` & `daily_ai_request_limit`.
2. Existing subscription (`user.is_premium`) → `access_level: "premium"`.
3. Default → `access_level: "free"`, `ads_enabled: true`, `subscription_required: true`.

## 4. Admin Management Endpoints (RBAC: `require_admin`)
- `GET    /api/v1/admin/internal-testers`
- `POST   /api/v1/admin/internal-testers`
- `PATCH  /api/v1/admin/internal-testers/{id}` (enable/disable/extend expiry/adjust allowance)
- `DELETE /api/v1/admin/internal-testers/{id}` (revoke access immediately)
- `POST   /api/v1/admin/internal-testers/{id}/grant-credits` (idempotent per `YYYY-MM`, preserves purchased credits, rejects inactive/expired/revoked testers)

## 5. Flutter Integration Pattern (Including Future Modules)
All modules consume the single centralized Riverpod provider in `lib/core/entitlements/`:
```dart
final entitlement = ref.watch(entitlementProvider);
final showAds = ref.watch(adsEnabledProvider);

if (entitlement.canAccessPremiumTools) {
  // Show eligible premium feature.
}
```
- Fails closed to `EntitlementModel.freeFallback` while loading, offline, signed out, or on error.
- Keyed by authenticated `userId` (`remoteEntitlementProvider(userId)`) — zero cross-account cache leakage.
- `documentLabPremiumInfoProvider` now reads directly from `entitlementProvider`, unifying Document Lab, Writing Lab, Vision Studio, and Productivity Lab.

## 6. Windows Build Scripts
- `scripts/build_production_apk.bat`
- `scripts/build_production_aab.bat`
- `scripts/build_internal_apk.bat`
- `scripts/run_internal.bat`

Each script preserves nonzero exit codes and redirects Gradle/Java temp files to `.gradle_tmp` on the repo drive when `JAVA_TOOL_OPTIONS` is unset.

## 7. Firebase & AdMob Notes
- No `google-services.json` currently exists in `android/app/`. To enable Firebase on both flavors later, register **two** Android apps in Firebase: `com.techhub.techhub_app` (production) and `com.techhub.techhub_app.internal` (internal beta) and place their respective configs in `android/app/src/production/` and `android/app/src/internal/`.
- No AdMob/billing SDK is installed in `pubspec.yaml` yet; `adsEnabledProvider` is ready to gate ad initialization when added.

## 8. Offline Security Limitation & Deployment Safety
- Client-side UI gates can be modified on rooted devices or patched APKs. **Server-side authorization is the real security boundary** for all cloud endpoints and AI credits.
- Never deploy internal builds with embedded secrets or admin privileges.
- Always apply Alembic migration `0008_internal_testers` **before** enabling `INTERNAL_TESTER_ENTITLEMENTS_ENABLED=true`.
- **Rollback:** Set `INTERNAL_TESTER_ENTITLEMENTS_ENABLED=false` to immediately disable all tester privileges without touching the database.
