# Phase M.12 — Google Play Billing Sandbox Setup Guide

**Date:** 2026-12-31
**Staging Backend:** `https://techhub-api-dev.onrender.com` (`environment: staging`, Neon DB `0016_ad_reward_ssv`)
**Android Package:** `com.techhub.techhub_app`
**RTDN Status:** Intentionally disabled for this phase (`GOOGLE_PLAY_RTDN_ENABLED=false`).

---

## 1. Exact Product Identifiers (Do Not Duplicate or Rename)

| Type | Product ID | Base Plan ID | AI Credits | Pricing |
| --- | --- | --- | --- | --- |
| Subscription | `techhub_premium` | `monthly` (`premium_monthly`) | 100 / month | Pending user confirmation |
| Subscription | `techhub_premium` | `yearly` (`premium_yearly`) | 100 / month | Pending user confirmation |
| Consumable | `techhub_credits_100` | — | 100 (one-time) | Pending user confirmation |
| Consumable | `techhub_credits_250` | — | 250 (one-time) | Pending user confirmation |
| Consumable | `techhub_credits_600` | — | 600 (one-time) | Pending user confirmation |

---

## 2. Google Play Console Manual Setup Steps

1. **App Entry:** Create/open the app in Google Play Console with exact package name **`com.techhub.techhub_app`**.
2. **Subscription (`techhub_premium`):**
   - **Monetize → Products → Subscriptions → Create subscription** with Product ID `techhub_premium`.
   - Add Base Plan **`monthly`** (auto-renewing, 1 month) — set regional prices (pending confirmation) and activate.
   - Add Base Plan **`yearly`** (auto-renewing, 1 year) — set regional prices (pending confirmation) and activate.
3. **Consumable Products:**
   - **Monetize → Products → In-app products → Create product**:
     - `techhub_credits_100`
     - `techhub_credits_250`
     - `techhub_credits_600`
   - Set regional prices (pending confirmation) and activate each.
4. **License Testers:**
   - **Setup → License testing**: add QA Gmail accounts and set license response to `RESPOND_NORMALLY`.
   - Use regular **Free** TechHub+ accounts (do **not** use Internal Tester accounts, which suppress ads and bypass subscriptions).
5. **Internal Testing Track:**
   - **Testing → Internal testing**: create a release, upload the signed `com.techhub.techhub_app` sandbox AAB (Section 4), add tester email list, and publish to Internal testing.
   - Testers must opt in via the Play Store link and install **from Google Play** (sideloaded APKs cannot run Play Billing sandbox purchases reliably).
6. **Google Play Developer API & Service Account:**
   - In Google Cloud Console, enable **Google Play Android Developer API**.
   - Create a service account and download its JSON key locally (never commit or paste into chat).
   - In Play Console (**Users and permissions**), invite the service account email with permissions to view financial data and manage orders/subscriptions.

---

## 3. Staging Backend Activation (Render `techhub-api-dev`)

Generate the Fernet encryption key **locally** (never print/commit/share it):

```powershell
Set-Location "D:\TechHub\backend"
.\.venv\Scripts\python.exe -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

Add these environment variables in **Render Dashboard → `techhub-api-dev` → Environment** **only after** Play Console products and service account permissions are ready:

- `GOOGLE_PLAY_PACKAGE_NAME=com.techhub.techhub_app`
- `GOOGLE_PLAY_SUBSCRIPTION_PROVIDER=google_play` *(keep `disabled` until credentials below are set)*
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` *(paste raw JSON strictly in Render secret env)*
- `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY` *(paste locally generated Fernet key strictly in Render secret env)*
- `SUBSCRIPTION_TOKEN_KEY_ID=v1`
- `GOOGLE_PLAY_RTDN_ENABLED=false` *(keep disabled for Phase M.12)*

> **Security rule:** Never print, log, commit, or paste service account JSON, private keys, Fernet keys, purchase tokens, JWT secrets, or database URLs into chat or Git.

---

## 4. Signed Production-Package Sandbox AAB Build Command

Use the existing `production` flavor (`com.techhub.techhub_app`) with existing release signing (`android/key.properties`):

```powershell
Set-Location "D:\TechHub\flutter_app"
flutter build appbundle --release --flavor production `
  -PALLOW_TEST_ADMOB_APP_ID=true `
  --dart-define=APP_ENV=staging `
  --dart-define=API_BASE_URL=https://techhub-api-dev.onrender.com/api/v1 `
  --dart-define=INTERNAL_TESTING=false `
  --dart-define=ENABLE_TEST_ADS=true `
  --dart-define=BANNER_ADS_ENABLED=true `
  --dart-define=NATIVE_ADS_ENABLED=true `
  --dart-define=REWARDED_ADS_ENABLED=true
```

- Preserves `com.techhub.techhub_app` and release signing.
- Uses official Google sample AdMob App ID and sample Banner/Native/Rewarded test units only.
- Interstitial ads are permanently hard-disabled in code even if passed.
- Production builds remain 100% fail-closed without a real `ADMOB_APP_ID` and `APP_ENV=prod`.
- **Do not run/upload until Play Console setup is ready.**
