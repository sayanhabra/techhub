# Phase M.4.2 — Google Play Subscription Sandbox Readiness Report

## 1. Implementation & Verification Matrix
| Feature | Implemented | Verified | Missing / Next Step |
| --- | --- | --- | --- |
| Google Play v2 verify (`purchases.subscriptionsv2.get`) | Yes (`providers.py`) | Mocked HTTP (`httpx.MockTransport`) | Live sandbox token |
| Google Play acknowledge (`:acknowledge`) | Yes (`providers.py`, `service.py`) | Mocked HTTP + retry test | Live sandbox ack |
| Token SHA-256 uniqueness + cross-user/linked replay | Yes (`models.py`, `service.py`) | Unit + API tests | Live PG 0013 run |
| Optional Fernet at-rest encryption (`0013`) | Yes (`token_crypto.py`) | Migration roundtrip (SQLite) | Install `cryptography` in prod |
| Fail-closed prod config (`GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` + `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY`) | Yes (`config.py`) | Unit test | Set prod secrets on Render |
| Yearly monthly credit grants (100/mo, never 1,200 upfront) | Yes (`grant_due_monthly_subscription_credits`) | Month/year/leap-year test | Production cron/scheduler (optional; lazy grant active on `/subscriptions/current`) |
| Flutter `in_app_purchase` adapter (`GooglePlayBillingStoreClient`) | Yes (`3.3.2` + `android 0.5.5`) | `flutter analyze` + 5 tests | Physical Android sandbox test |
| Retry failed verification in Flutter controller | Yes (`retryPendingVerification()`) | Code added | Expand UI button if desired |
| Dependencies declared (`google-auth`, `cryptography`, `httpx`) | Yes (`pyproject.toml`, `requirements.txt`) | Declared | Install in deploy image |

## 2. Google Play State Mapping
| Google Play `subscriptionState` | Internal State | Premium Access | Monthly Credit Grant |
| --- | --- | --- | --- |
| `SUBSCRIPTION_STATE_PENDING` | `pending` | No | No |
| `SUBSCRIPTION_STATE_ACTIVE` | `active` | Yes | Yes (1/month) |
| `SUBSCRIPTION_STATE_IN_GRACE_PERIOD` | `grace_period` | Yes | Yes (1/month) |
| `SUBSCRIPTION_STATE_CANCELED` | `cancelled` | Yes until `current_period_end` | No new grants |
| `SUBSCRIPTION_STATE_ON_HOLD` | `account_hold` | No | No |
| `SUBSCRIPTION_STATE_PAUSED` | `paused` | No | No |
| `SUBSCRIPTION_STATE_EXPIRED` | `expired` | No | No |
| `SUBSCRIPTION_STATE_REVOKED` | `revoked` | No | No |

## 3. Sandbox Configuration Checklist
### Google Play Console
1. Verify production package ID: `com.techhub.techhub_app`.
2. Create subscription product: `techhub_premium`.
3. Create and activate base plans: `monthly` and `yearly` (set localized prices in Play Console).
4. Add license testers and upload an Internal Testing release signed with the upload key.

### Google Cloud / Render Environment Variables (Never Commit)
- `GOOGLE_PLAY_SUBSCRIPTION_PROVIDER=google_play`
- `GOOGLE_PLAY_PACKAGE_NAME=com.techhub.techhub_app`
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` (service account with Android Publisher access)
- `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY` (Fernet key, e.g. generated via `Fernet.generate_key()`)
- `SUBSCRIPTION_TOKEN_KEY_ID=v1`

### Local PostgreSQL 17 Migration 0013 Check
Run locally in PowerShell (reusing existing `techhub_m34_test`):
```powershell
Set-Location "D:\TechHub\backend"
.\scripts\setup_and_verify_postgres.ps1
```

## 4. Production Safety
- Production Neon (`neondb`) confirmed **untouched**.
- No real payments, no RTDN webhook, no AI credit recharge UI, no Gemini calls.

## 5. Final Verdict
**B. READY FOR AI CREDIT RECHARGE DEVELOPMENT, SANDBOX SETUP PENDING**
*(All offline backend/Flutter tests and mocked Google Play v2 HTTP paths pass cleanly; live Google Play sandbox testing awaits Play Console product creation, service-account provisioning, and local PG migration `0013` check.)*
