# Phase M.9 — Monetization Sandbox Preparation and Validation

**Date:** 2026-12-31
**Scope:** Google Play Billing (subscriptions + consumable credits), RTDN Pub/Sub, AdMob (banner + native + rewarded SSV), local PostgreSQL `0012`–`0016` validation, and physical-device QA preparation.
**Safety:** No production purchases, no production AdMob traffic, no production Neon migrations, no client-side credit grants, no secrets stored in repository.

---

## 1. Status Separation Matrix

| Area | Implemented in Code | Configured in External Console | Tested with Live Sandbox Tx |
| --- | --- | --- | --- |
| `techhub_premium` (`monthly` / `yearly`) | Yes (`app/modules/subscriptions`, `flutter_app/lib/features/subscriptions`) | Pending Google Play Console | Pending |
| `techhub_credits_100` / `250` / `600` | Yes (`app/modules/credit_recharge`, `flutter_app/lib/features/credit_recharge`) | Pending Google Play Console | Pending |
| Purchase token verification & acknowledgement | Yes (SHA-256 unique hash, optional Fernet encryption, v2 API + ack) | Pending Play service account | Pending |
| Consumable consume & retry state | Yes (`not_consumed` / `consumed` / `consume_pending_retry`) | Pending Play service account | Pending |
| Restore purchases | Yes (`/api/v1/subscriptions/google-play/restore`) | Pending Play Console | Pending |
| RTDN Pub/Sub webhook | Yes (`app/modules/rtdn`, `google_play_rtdn_events` unique `pubsub_message_id`) | Pending Cloud Pub/Sub & Play RTDN | Pending |
| AdMob Banner (Home, Category Details) | Yes (`TechHubBannerAd`, gated by `adEligibilityProvider`) | Pending AdMob Console | Pending device QA |
| AdMob Native (DailyVibe feed) | Yes (`TechHubNativeAd` + `TechHubNativeAdFactory.kt`) | Pending AdMob Console | Pending device QA |
| AdMob Rewarded SSV | Yes (`RewardedAdRepository` + `RewardedAdNotifier` + ECDSA-SHA256 `/api/v1/ads/ssv/callback`) | Pending AdMob SSV callback URL | Pending device QA |
| Interstitial Ads | Intentionally disabled (`interstitialAdsEnabled = false`) | Not enabled | N/A |
| UMP Consent | Fail-closed (`FailClosedConsentService` default; `UmpConsentService` implemented) | Pending AdMob UMP form | Pending |
| Internal Tester suppression | Yes (unlocks Premium, tester credits, suppresses all ads) | Server flag controlled | Pending device QA |

---

## 2. Backend Environment Variables (Names Only — No Secrets)

### Google Play Billing & RTDN
- `GOOGLE_PLAY_SUBSCRIPTION_PROVIDER` (`disabled` | `google_play` | `mock`; `mock` forbidden in production)
- `GOOGLE_PLAY_PACKAGE_NAME` (default: `com.techhub.techhub_app`)
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` (required in production when provider is `google_play`)
- `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY` (required in production when provider is `google_play`)
- `SUBSCRIPTION_TOKEN_KEY_ID` (default: `v1`)
- `GOOGLE_PLAY_RTDN_ENABLED` (default: `false`)
- `GOOGLE_PLAY_RTDN_PACKAGE_NAME` (default: `com.techhub.techhub_app`)
- `GOOGLE_PLAY_PUBSUB_AUDIENCE` (required in production when RTDN enabled)
- `GOOGLE_PLAY_PUBSUB_SERVICE_ACCOUNT_EMAIL` (required in production when RTDN enabled)
- `GOOGLE_PLAY_RTDN_TIMEOUT_SECONDS` (default: `15`)

### Subscription Product IDs & Credits
- `TECHHUB_PREMIUM_PRODUCT_ID` (`techhub_premium`)
- `TECHHUB_PREMIUM_MONTHLY_BASE_PLAN_ID` (`monthly`)
- `TECHHUB_PREMIUM_YEARLY_BASE_PLAN_ID` (`yearly`)
- `PREMIUM_MONTHLY_AI_CREDITS` (default: `100`)
- `PREMIUM_YEARLY_MONTHLY_AI_CREDITS` (default: `100`)

### Rewarded AdMob SSV
- `AD_REWARDED_ENABLED` (default: `false`)
- `AD_REWARDED_CREDIT_AMOUNT` (default: `2`)
- `AD_REWARDED_DAILY_LIMIT` (default: `3`)
- `AD_REWARDED_DAILY_CREDIT_CAP` (default: `6`)
- `AD_REWARDED_ATTEMPT_TTL_SECONDS` (default: `600`)

### Android Build-Time (Production Only)
- `ADMOB_APP_ID` (must match `^ca-app-pub-\d{16}~\d{10}$` and must NOT be Google's sample ID; enforced by `flutter_app/android/app/build.gradle.kts` with a fail-closed `GradleException`)

---

## 3. Google Play Console Setup Checklist

1. **App & Package:** Confirm `com.techhub.techhub_app` exists in Google Play Console (internal testing build `com.techhub.techhub_app.internal` is separate).
2. **Subscription Product:**
   - Create subscription `techhub_premium`.
   - Add base plan `monthly` (auto-renewing, 1 month).
   - Add base plan `yearly` (auto-renewing, 1 year).
   - Configure regional pricing in Play Console (prices are never hardcoded in app).
3. **Consumable Products:**
   - Create one-time in-app product `techhub_credits_100` (100 credits).
   - Create one-time in-app product `techhub_credits_250` (250 credits).
   - Create one-time in-app product `techhub_credits_600` (600 credits).
4. **Service Account:**
   - Grant the Google Cloud service account Play Developer API permissions for subscriptions and one-time purchases.
   - Store JSON exclusively in backend secret manager (`GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`).
5. **License Testing & Internal Track:**
   - Upload signed bundle to **Internal testing** track.
   - Add QA tester Google accounts under **Settings → License testing**.
6. **RTDN Pub/Sub:**
   - Create a Cloud Pub/Sub topic and push subscription pointing to `POST https://<api-host>/api/v1/rtdn/google-play` (with OIDC authentication matching `GOOGLE_PLAY_PUBSUB_AUDIENCE` and `GOOGLE_PLAY_PUBSUB_SERVICE_ACCOUNT_EMAIL`).
   - Connect the topic under **Monetization setup → Real-time developer notifications** and send a test notification.

---

## 4. AdMob Console Setup Checklist

1. **Development / Internal Testing:**
   - Internal flavor uses Google's official sample Android App ID (`ca-app-pub-3940256099942544~3347511713`) and sample test ad units only (`testBannerAndroid`, `testNativeAndroid`, `testRewardedAndroid`).
   - Do **not** test ads with an Internal Tester account because Internal Tester entitlements intentionally suppress ads. Use a normal **Free** test account.
2. **Production Setup (Before Launch):**
   - Create TechHub+ app in AdMob Console and record real `ADMOB_APP_ID`.
   - Create Banner, Native (`techhub_daily_vibe_native`), and Rewarded ad units.
   - Configure **UMP Consent Form** under Privacy & Messaging and wire `UmpConsentService` in production configuration.
   - On the Rewarded ad unit, enable **Server-Side Verification (SSV)** pointing to:
     `GET https://<api-host>/api/v1/ads/ssv/callback`
   - Verify the backend can reach `https://www.gstatic.com/admob/reward/verifier-keys.json` for ECDSA-SHA256 signature verification.

---

## 5. Local PostgreSQL Validation (Migrations `0012`–`0016`)

Production Neon (`neondb`) must **never** be used for test migrations or concurrency checks. The repository script `backend/scripts/verify_local_pg_m34.ps1` enforces strict isolation (`127.0.0.1:5432`, database `techhub_m34_test`, role `techhub_test_role`, refuses `*neon.tech*`), runs `alembic upgrade head` (covering `0012`–`0016`), downgrades to `0010_unified_credit_wallet`, re-upgrades to `head`, runs all 5 PostgreSQL concurrency tests, and runs the full `pytest` suite.

Run interactively in Windows PowerShell:

```powershell
Set-Location "D:\TechHub\backend"
.\scripts\setup_and_verify_postgres.ps1
```

### Schema & Uniqueness Constraints Verified in Source
- `subscription_plans`: `code` UNIQUE, `google_play_product_id` UNIQUE (`0011`–`0012`).
- `user_subscriptions`: `purchase_token_hash` UNIQUE, `provider_subscription_reference` UNIQUE, `purchase_token_encrypted`, `purchase_token_key_id`, `last_grant_period_key` (`0011`–`0013`).
- `credit_packs`: `code` UNIQUE, `google_play_product_id` UNIQUE (`0014`).
- `credit_purchases`: `purchase_token_hash` UNIQUE, `purchase_state`, `acknowledgement_state`, `consumption_state` (`0014`).
- `google_play_rtdn_events`: `pubsub_message_id` UNIQUE, `purchase_token_hash` indexed, `processing_status`, `attempt_count` (`0015`).
- `ad_reward_attempts`: `user_id`, `reward_type=ai_bonus_credits`, `expected_credit_amount`, `status`, `expires_at`, `verified_at` (`0016`).
- `ad_reward_events`: `verified_transaction_id` UNIQUE, `reward_attempt_id` FK, `user_id` FK (`0016`).

---

## 6. Physical Device Manual QA Checklist

### Free Account (AdMob Test Mode)
- [ ] Home screen displays `TechHubBannerAd` cleanly with no layout overflow.
- [ ] Category Details displays `TechHubBannerAd` cleanly.
- [ ] DailyVibe feed renders `TechHubNativeAd` every 5th item using `TechHubNativeAdFactory`.
- [ ] `CreditStoreScreen` shows the optional "Watch Ad" card when `rewardedAdsEnabled` and consent are active.
- [ ] Playing a rewarded test ad transitions UI strictly to `verificationPending` (no local credit grant).
- [ ] After server SSV verification succeeds, wallet refreshes and `bonus_credits` increases by `ad_rewarded_credit_amount`.
- [ ] Reaching `ad_rewarded_daily_limit` disables further rewarded attempts and shows daily limit message.

### Premium Account (License Tester Sandbox)
- [ ] Purchase `techhub_premium` (`monthly` or `yearly`) via Play sandbox test card.
- [ ] Backend verifies purchase token, acknowledges subscription, and activates Premium entitlement.
- [ ] Monthly AI credits granted exactly once per `last_grant_period_key`.
- [ ] Home banner, Category banner, DailyVibe native ad, and Credit Store Watch Ad card are all suppressed.
- [ ] Extra credit recharge (`techhub_credits_100` / `250` / `600`) works and appears in purchase history.
- [ ] Restore purchases restores active subscription on reinstall or secondary device.

### Internal Tester Account (`INTERNAL_TESTING=true` / Tester Entitlement)
- [ ] All Premium features unlocked without purchasing a subscription.
- [ ] Internal tester credits appear in isolated tester bucket.
- [ ] Zero ads rendered anywhere; Watch Ad card hidden; server rejects `/ads/reward-attempts` with `403`.

### Security & Resilience Checks
- [ ] **Duplicate purchase token:** Rejected/idempotent; never double-grants credits.
- [ ] **Duplicate SSV callback:** `verified_transaction_id` uniqueness prevents duplicate bonus credits.
- [ ] **Reward cancellation:** Closing rewarded ad before completion does not enter `credited`.
- [ ] **Failed purchase:** No credits granted; user can retry cleanly.
- [ ] **Network interruption:** Pending verification does not grant credits locally; wallet reflects server truth after reconnect.
- [ ] **App restart during pending verification:** Reopening app shows server-authoritative wallet balance.
- [ ] **Cross-user purchase replay:** Submitting another user's `purchase_token` does not grant credits.
- [ ] **Logout & account switching:** Entitlements, wallet balance, and ad eligibility reset cleanly between accounts.

---

## 7. Production Activation Blockers
1. Interactive local PostgreSQL verification of migrations `0012`–`0016` and 5 PG concurrency tests (`.\scripts\setup_and_verify_postgres.ps1`).
2. Google Play Console setup (`techhub_premium` base plans, `techhub_credits_*`, service account, license testers, RTDN Pub/Sub push).
3. AdMob Console setup (real `ADMOB_APP_ID`, ad units, UMP consent form, SSV callback URL).
4. Physical Android device sandbox QA across Free, Premium, and Internal Tester accounts.
5. `google-auth` installed in production backend image (if using OIDC RTDN verification in production) and `ADMOB_APP_ID` set during production AAB build.
