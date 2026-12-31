# Phase M.8.2 — AdMob Security Completion & Full Regression Report

## 1. Completed Hardening
- **Real ECDSA-SHA256 DER verification tested** with freshly generated P-256 key pairs (`cryptography 45.0.7` installed in `backend/.venv`):
  - Valid signature accepted
  - Tampered `reward_amount` / `custom_data` rejected
  - Wrong signing key rejected
  - Unknown `key_id` rejected
  - Key caching (1 HTTP fetch for repeated verifies) and rotation refresh verified
  - Server ignores client/callback `reward_amount=999` and grants exact server-configured `2` `bonus_credits` once
  - Duplicate replay returns `duplicate` with `0` extra credits
- **Fail-closed production AdMob App ID guard** in `flutter_app/android/app/build.gradle.kts`:
  - `production` release tasks (`bundleRelease`, `assembleRelease`, `*ProductionRelease*`) throw `GradleException` if `ADMOB_APP_ID` is missing, malformed, or equals Google's sample test App ID.
  - `internal` beta flavor strictly uses Google's sample test App ID.

## 2. Feature Matrix (Honest Status)
| Feature | Status | Notes |
| --- | --- | --- |
| Production/internal App ID guard | Implemented & fail-closed | Needs real `ADMOB_APP_ID` for prod release build |
| Real ECDSA-SHA256 SSV verifier | Implemented & crypto-tested | Needs live AdMob Console callback URL |
| Reward attempt & bonus credit grant | Implemented & tested | `bonus_credits` only; disabled by default |
| UMP Consent (`UmpConsentService`) | Implemented | Needs AdMob Console GDPR form + device test |
| `TechHubBannerAd` widget | Implemented & tested | Ready to mount conservatively on Home/Category |
| `InterstitialFrequencyController` | Implemented & tested | Cooldown + session cap + active-workflow guard |
| Native ad Android factory | Deferred | Requires physical device verification |

## 3. Remaining Blockers Before Live Production Ads
1. Provide real `ADMOB_APP_ID` & production ad unit IDs via deployment config.
2. Verify test ads + UMP consent on a physical Android device.
3. Run `.\scripts\setup_and_verify_postgres.ps1` locally to verify migrations `0012`–`0016` on `techhub_m34_test`.
4. Production Neon DB confirmed **untouched**.
