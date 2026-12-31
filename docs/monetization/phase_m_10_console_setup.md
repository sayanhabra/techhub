# Phase M.10 — Google Play & AdMob Sandbox Setup Guide

**Date:** 2026-12-31
**Scope:** Exact Google Play Console configuration, backend staging configuration, AdMob test setup, physical-device QA, transaction security tests, and production activation checklist.
**Safety Rules:** No real production purchases, no production AdMob traffic, no production Neon migrations, no secret disclosure, no fabricated Console configuration.

---

## 1. Exact Identifiers Verified from Source Code

| Item | Exact Value | Source |
| --- | --- | --- |
| Production Android `applicationId` | `com.techhub.techhub_app` | `flutter_app/android/app/build.gradle.kts` |
| Internal Flavor Android `applicationId` | `com.techhub.techhub_app.internal` | `flutter_app/android/app/build.gradle.kts` |
| Backend `GOOGLE_PLAY_PACKAGE_NAME` | `com.techhub.techhub_app` | `backend/app/core/config.py` |
| Subscription Product ID | `techhub_premium` | `backend/app/core/config.py` |
| Monthly Base Plan ID | `monthly` (`premium_monthly`) | `backend/app/modules/subscriptions/service.py` |
| Yearly Base Plan ID | `yearly` (`premium_yearly`) | `backend/app/modules/subscriptions/service.py` |
| Consumable Pack 1 | `techhub_credits_100` (100 credits) | `backend/app/modules/credit_recharge/service.py` |
| Consumable Pack 2 | `techhub_credits_250` (250 credits) | `backend/app/modules/credit_recharge/service.py` |
| Consumable Pack 3 | `techhub_credits_600` (600 credits) | `backend/app/modules/credit_recharge/service.py` |
| Android Publisher API Base | `https://androidpublisher.googleapis.com/androidpublisher/v3` | `backend/app/modules/subscriptions/providers.py` |
| OAuth Scope | `https://www.googleapis.com/auth/androidpublisher` | `backend/app/modules/subscriptions/providers.py` |
| RTDN Push Webhook | `POST /api/v1/monetization/google-play/rtdn` | `backend/app/modules/rtdn/router.py` |
| AdMob SSV Callback | `GET /api/v1/ads/ssv/callback` | `backend/app/modules/ads_rewards/router.py` |
| Native Ad Factory ID | `techhub_daily_vibe_native` | `MainActivity.kt` & `techhub_native_ad.dart` |

> **Status:** None of these products are assumed to already exist in Google Play Console or AdMob Console.

---

## 2. Google Play Console Configuration Steps

1. **Create / Verify App Entry**
   - Package name: `com.techhub.techhub_app`.
   - Note: Google Play Billing sandbox requires uploading the signed release/internal AAB matching the Console package name (`com.techhub.techhub_app`). Do **not** test Play Billing against `.internal` suffix unless a separate Console app exists for it.
2. **Create Premium Subscription (`techhub_premium`)**
   - Go to **Monetize → Products → Subscriptions → Create subscription**.
   - Product ID: `techhub_premium`.
   - Add Base Plan `monthly`: Auto-renewing, 1 month billing period, regional prices set in Play Console (prices are never hardcoded in Flutter/backend).
   - Add Base Plan `yearly`: Auto-renewing, 1 year billing period, regional prices set in Play Console.
   - Activate both base plans.
3. **Create Consumable AI Credit Packs**
   - Go to **Monetize → Products → In-app products → Create product**.
   - Create one-time products:
     - `techhub_credits_100` (100 AI credits)
     - `techhub_credits_250` (250 AI credits)
     - `techhub_credits_600` (600 AI credits)
   - Set regional prices and activate each product.
4. **Configure License Testers & Internal Track**
   - Go to **Setup → License testing**: add QA Google accounts and select license response `RESPOND_NORMALLY`.
   - Go to **Testing → Internal testing**: upload signed AAB, add tester email list, and share opt-in link.
5. **Configure Google Cloud Service Account**
   - In Google Cloud Console, enable **Google Play Android Developer API**.
   - Create a service account and generate a JSON key (store exclusively in secret manager — never in git).
   - In Play Console (**Users and permissions**), invite the service account email with permissions to view financial data / manage orders and subscriptions.
6. **Configure Real-Time Developer Notifications (RTDN)**
   - In Google Cloud Pub/Sub, create topic (e.g., `techhub-play-rtdn`).
   - Grant `google-play-developer-notifications@system.gserviceaccount.com` the **Pub/Sub Publisher** role on the topic.
   - Create a **Push** subscription targeting:
     `https://<staging-or-prod-api-host>/api/v1/monetization/google-play/rtdn`
   - Enable **Authentication** (OIDC token) using a dedicated push service account and exact audience matching `GOOGLE_PLAY_PUBSUB_AUDIENCE`.
   - In Play Console (**Monetization setup → Real-time developer notifications**), enter the topic name and send a test notification.

---

## 3. Backend Staging Configuration Guide (No Secrets)

Configure these environment variables in your **staging** environment only (never modify production Neon `neondb` during sandbox testing):

```dotenv
# Google Play Subscriptions & Credit Recharge
GOOGLE_PLAY_SUBSCRIPTION_PROVIDER=google_play
GOOGLE_PLAY_PACKAGE_NAME=com.techhub.techhub_app
GOOGLE_PLAY_SERVICE_ACCOUNT_JSON=<secret-manager-json>
SUBSCRIPTION_TOKEN_ENCRYPTION_KEY=<fernet-32byte-urlsafe-base64-key>
SUBSCRIPTION_TOKEN_KEY_ID=v1

# Subscription Product Mapping
TECHHUB_PREMIUM_PRODUCT_ID=techhub_premium
TECHHUB_PREMIUM_MONTHLY_BASE_PLAN_ID=monthly
TECHHUB_PREMIUM_YEARLY_BASE_PLAN_ID=yearly
PREMIUM_MONTHLY_AI_CREDITS=100
PREMIUM_YEARLY_MONTHLY_AI_CREDITS=100

# RTDN Pub/Sub Push Auth (OIDC)
GOOGLE_PLAY_RTDN_ENABLED=true
GOOGLE_PLAY_RTDN_PACKAGE_NAME=com.techhub.techhub_app
GOOGLE_PLAY_PUBSUB_AUDIENCE=https://<staging-api-host>/api/v1/monetization/google-play/rtdn
GOOGLE_PLAY_PUBSUB_SERVICE_ACCOUNT_EMAIL=<pubsub-push-sa@project.iam.gserviceaccount.com>
GOOGLE_PLAY_RTDN_TIMEOUT_SECONDS=15

# Rewarded AdMob SSV (test mode on staging)
AD_REWARDED_ENABLED=true
AD_REWARDED_CREDIT_AMOUNT=2
AD_REWARDED_DAILY_LIMIT=3
AD_REWARDED_DAILY_CREDIT_CAP=6
AD_REWARDED_ATTEMPT_TTL_SECONDS=600
```

- Generate `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY` once using `cryptography.fernet.Fernet.generate_key()`.
- Production config validation in `backend/app/core/config.py` forbids `GOOGLE_PLAY_SUBSCRIPTION_PROVIDER=mock` and requires both `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` and `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY` when `google_play` is enabled.
- Ensure `google-auth` is installed in the staging/production backend container for OIDC token verification and Android Publisher auth.

---

## 4. AdMob Test Configuration (No Production Traffic)

Internal test builds use **official Google sample IDs only**:

| Format | Official Test ID (Android) |
| --- | --- |
| App ID (`internal` flavor) | `ca-app-pub-3940256099942544~3347511713` |
| Banner | `ca-app-pub-3940256099942544/6300978111` |
| Native (`techhub_daily_vibe_native`) | `ca-app-pub-3940256099942544/2247696110` |
| Rewarded | `ca-app-pub-3940256099942544/5224354917` |
| Interstitial (currently disabled) | `ca-app-pub-3940256099942544/1033173712` |

- **UMP Consent:** App defaults to `FailClosedConsentService` until AdMob Console consent messages are configured and `UmpConsentService` is wired in release config.
- **SSV Callback:** Configure rewarded ad unit SSV URL to `GET https://<staging-api-host>/api/v1/ads/ssv/callback`.
- **Suppression Rules:** Ads are automatically suppressed for **Premium** and **Internal Tester** accounts; rewarded attempts from those accounts return `403`. Use a normal **Free** account for ad testing.
- **Production Guard:** `flutter_app/android/app/build.gradle.kts` throws a `GradleException` on production release builds if `ADMOB_APP_ID` is missing, malformed, or equals the sample App ID.

---

## 5. Physical Device Testing Checklist

### Normal Free Account
- [ ] Free daily AI credits visible and usable.
- [ ] Home banner renders cleanly without overflow.
- [ ] Category Details banner renders cleanly.
- [ ] DailyVibe native ad renders every 5th feed item (`TechHubNativeAdFactory`).
- [ ] Watch Ad button in `CreditStoreScreen` plays rewarded test ad.
- [ ] Reward callback transitions strictly to `verificationPending` (no local credit grant).
- [ ] Server-verified SSV callback increments `bonus_credits` and refreshes wallet.
- [ ] Daily limit (`ad_rewarded_daily_limit`) blocks extra attempts cleanly.

### Premium Account (Play License Tester Sandbox)
- [ ] `techhub_premium` (`monthly` and `yearly`) sandbox checkout succeeds.
- [ ] Monthly AI credit grant applied exactly once per billing period (`last_grant_period_key`).
- [ ] All banners, native ads, and Watch Ad card are suppressed.
- [ ] Extra credit recharge (`techhub_credits_100` / `250` / `600`) succeeds and logs in purchase history.
- [ ] Restore purchase restores active subscription on fresh install / second device.

### Internal Tester Account
- [ ] Premium features unlocked without subscription purchase.
- [ ] Tester credits isolated from purchased credits.
- [ ] Zero ads rendered anywhere; Watch Ad hidden.

---

## 6. Transaction Security Tests (Sandbox)

- [ ] **Duplicate purchase token:** Replay returns idempotent result; zero double-crediting.
- [ ] **Cross-user token replay:** Submitting User A's token under User B fails safely without granting credits.
- [ ] **Duplicate SSV callback:** Replaying same `transaction_id` blocked by `ad_reward_events.verified_transaction_id` UNIQUE constraint.
- [ ] **Duplicate RTDN event:** Replaying same `pubsub_message_id` blocked by `google_play_rtdn_events.pubsub_message_id` UNIQUE constraint.
- [ ] **Subscription cancellation:** RTDN updates status; credits remain valid until period end; no extra renewal grant.
- [ ] **Subscription renewal:** RTDN advances period key and grants monthly allowance once.
- [ ] **Consumable purchase replay:** Already-consumed token never grants credits again.
- [ ] **Failed purchase:** No credits granted; UI returns cleanly to retry state.
- [ ] **Interrupted purchase:** Reopening app reconciles server state safely.
- [ ] **App restart during verification:** Reopening app reads server-authoritative wallet balance.

---

## 7. Production Activation Checklist & Known Blockers

### Blockers Before Physical Sandbox Transactions
1. Google Play Console products (`techhub_premium`, `monthly`, `yearly`, `techhub_credits_100`/`250`/`600`) not yet created/activated.
2. Google Cloud service account JSON + Play Developer API link not yet provisioned in staging secret manager.
3. Cloud Pub/Sub RTDN topic + OIDC push subscription not yet pointed to staging `/api/v1/monetization/google-play/rtdn`.
4. AdMob Console test/production setup (UMP form, SSV callback URL) not yet configured.
5. Staging deployment needs `google-auth` installed and staging database migrations applied (do **not** touch production Neon).

### Remaining Steps Before Production Launch
1. Complete all physical-device QA and security checks on staging.
2. Replace test AdMob IDs with real `ADMOB_APP_ID` (via build env/property) and real ad unit IDs.
3. Enable `UmpConsentService` with live Privacy & Messaging consent form.
4. Run Alembic `upgrade head` on production Neon only after formal release sign-off.
5. Keep `INTERNAL_TESTING=false` and `google_play_subscription_provider=google_play` on production.
