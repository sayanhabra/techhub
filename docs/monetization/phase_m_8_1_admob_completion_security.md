# Phase M.8.1 — AdMob Completion, UMP Consent & SSV Security Report

## 1. Gaps Closed From Phase M.8
1. **AndroidManifest / Gradle separation:** Replaced hardcoded sample App ID in `AndroidManifest.xml` with `${admobAppId}` supplied via `manifestPlaceholders["admobAppId"]` in `build.gradle.kts` (`ADMOB_APP_ID` env/property for `production`; sample test ID for `internal` beta flavor).
2. **Real Backend AdMob SSV ECDSA Verification (`app/modules/ads_rewards/ssv.py`):**
   - Verifies exact raw query bytes before `&signature=` against Google's official constant endpoint `https://www.gstatic.com/admob/reward/verifier-keys.json` (SSRF-proof, 24h bounded cache, key rotation refresh on miss).
   - Mounted at `GET /api/v1/ads/ssv/callback` (public per AdMob spec, strictly protected by signature verification, disabled by default).
   - Uses `cryptography` ECDSA-SHA256 DER verification (zero custom crypto; fails closed if `cryptography` is not installed).
3. **Real Flutter UMP Consent (`ump_consent_service.dart`):**
   - Implements `ConsentInformation.instance.requestConsentInfoUpdate`, `ConsentForm.loadAndShowConsentFormIfRequired`, and one-shot `MobileAds.instance.initialize()` strictly when consent allows; fails closed on any error.
4. **Rewarded Ad State Machine (`rewarded_ad_controller.dart`):**
   - `onClientEarnedRewardCallback()` transitions strictly to `verificationPending` — credits are never granted locally.
   - Only `onServerStatusConfirmed('credited')` transitions to `credited`.

## 2. Known Remaining Items Before Live Production Ads
- Install `cryptography` in the production backend image (already declared in `pyproject.toml` and `requirements.txt`).
- Set real `ADMOB_APP_ID` and ad unit IDs via build config (do not ship sample test IDs in production).
- Configure AdMob Console UMP GDPR/privacy consent forms and verify test ads on a physical Android device.
- Native ad factory registration in Android `MainActivity.kt` remains deferred until physical-device testing.
- Production Neon DB confirmed **untouched**.

## 3. Final Verdict
**B. READY WITH NON-BLOCKING LIMITATIONS** *(ready for physical device + AdMob Console sandbox setup; real production ad traffic remains disabled by default).*
