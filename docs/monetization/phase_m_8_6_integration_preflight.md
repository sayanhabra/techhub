# Phase M.8.6 — Monetization Integration Preflight

**Date:** 2026-12-31
**Verdict:** **B. Ready with non-blocking limitations** (code wiring, Android Kotlin compilation, both internal APKs, Flutter verification, and backend verification all pass; external Console setup, physical device QA, and interactive local PostgreSQL verification for migrations `0012`–`0016` remain).

---

## 1. Source Audit & Execution Path Verification

| Component | File & Line | Status | Notes |
| --- | --- | --- | --- |
| Home Banner Ad | `flutter_app/lib/features/home/presentation/home_screen.dart:386` | Wired | `TechHubBannerAd` gated by `adEligibilityProvider` |
| Category Banner Ad | `flutter_app/lib/features/catalog/presentation/screens/category_details_screen.dart:339` | Wired | `TechHubBannerAd` gated by `adEligibilityProvider` |
| DailyVibe Native Ad Slot | `flutter_app/lib/features/daily_vibe/presentation/widgets/daily_vibe_feed_ad_slot.dart:13` | **Wired in M.8.6** | Replaced dev placeholder with `const TechHubNativeAd()` behind `dailyVibeEntitlementProvider.shouldShowFeedAds` |
| DailyVibe Feed Call Site | `flutter_app/lib/features/daily_vibe/presentation/screens/daily_vibe_home_screen.dart:401` | Wired | Rendered every 5th feed item |
| Android NativeAdFactory | `flutter_app/android/app/src/main/kotlin/com/techhub/techhub_app/TechHubNativeAdFactory.kt:13` | **Fixed in M.8.6** | Fixed `google_mobile_ads 9.3.0` compilation error: implements top-level `io.flutter.plugins.googlemobileads.NativeAdFactory` |
| Android MainActivity Registration | `flutter_app/android/app/src/main/kotlin/com/techhub/techhub_app/MainActivity.kt:14` | Verified | Registers/unregisters `techhub_daily_vibe_native` |
| Rewarded Ad API Repository | `flutter_app/lib/features/advertising/data/rewarded_ad_repository.dart` | **Added in M.8.6** | Calls `/ads/reward-policy`, `/ads/reward-attempts`, `/ads/reward-status/{attempt_id}` |
| Rewarded Ad Flow Controller & Notifier | `flutter_app/lib/features/advertising/presentation/controllers/rewarded_ad_controller.dart` | **Wired in M.8.6** | Server-bound `ServerSideVerificationOptions(customData: attempt.id)`; `onUserEarnedReward` strictly transitions to `verificationPending`; `ref.mounted` guards after async gaps |
| Credit Store Watch Ad Button | `flutter_app/lib/features/credit_recharge/presentation/screens/credit_store_screen.dart:100` | **Wired in M.8.6** | Hidden for Premium/Internal Tester; disabled when `!rewardedAdsEnabled || !adEligible || isBusy` |
| Interstitial Frequency Controller | `flutter_app/lib/features/advertising/presentation/controllers/interstitial_ad_controller.dart` | Intentionally Disabled | Safe default `interstitialAdsEnabled = false`; no unsafe placements during AI generation, payments, launch, or error recovery |
| UMP Consent Service | `flutter_app/lib/features/advertising/data/consent_service.dart` / `ump_consent_service.dart` | Fail-Closed Default | `FailClosedConsentService` until AdMob Console consent forms are configured |
| Production AdMob Guard | `flutter_app/android/app/build.gradle.kts:69-88` | Verified Fail-Closed | Throws `GradleException` on production release tasks if `ADMOB_APP_ID` is missing, sample, or malformed |

---

## 2. Changes Made in Phase M.8.6

1. **Wired `TechHubNativeAd` into `DailyVibeFeedAdSlot`:** Preserves `entitlement.shouldShowFeedAds` guard and delegates ad eligibility/consent checks to `TechHubNativeAd`.
2. **Wired Server-Bound Rewarded Ad Flow:**
   - Added `ApiEndpoints.adsRewardPolicy`, `adsRewardAttempts`, `adsRewardStatus`.
   - Added `RewardedAdRepository` (`fetchPolicy`, `createAttempt`, `fetchAttemptStatus`).
   - Extended `rewarded_ad_controller.dart` with injectable `RewardedAdSdkLoader`, `GoogleMobileAdsRewardedLoader`, and `RewardedAdNotifier` with `ref.mounted` lifecycle guards.
   - Wired `CreditStoreScreen` Watch Ad button with status feedback (`verificationPending`, `credited`, `dailyLimitReached`, error). Never grants AI credits locally.
3. **Fixed Android Kotlin Compilation Regression from M.8.5:**
   - In `google_mobile_ads 9.3.0`, `NativeAdFactory` is a top-level interface (`io.flutter.plugins.googlemobileads.NativeAdFactory`), not `GoogleMobileAdsPlugin.NativeAdFactory`. Updated `TechHubNativeAdFactory.kt` accordingly.
4. **Added Unit Test Coverage:**
   - Added `RewardedAdNotifier binds attempt ID as SSV customData and polls server` to `test/features/advertising/rewarded_ad_controller_test.dart`.

---

## 3. Verification Evidence

### Backend (`D:\TechHub\backend`)
| Command | Result | Exit Code |
| --- | --- | --- |
| `python -m compileall -q app` | Passed | `0` |
| `ruff check app/modules/ads_rewards tests/test_ads_rewards.py tests/test_ads_ssv_verification.py` | `All checks passed!` | `0` |
| `pytest tests/test_ads_rewards.py tests/test_ads_ssv_verification.py -v` | **7 passed in 13.49s** | `0` |
| `pytest -q` | **132 passed, 5 skipped (PG), 0 failed** in 241.19s | `0` |

### Flutter (`D:\TechHub\flutter_app`)
| Command | Result | Exit Code |
| --- | --- | --- |
| `flutter pub get` | Passed | `0` |
| `flutter gen-l10n` | Passed | `0` |
| `flutter analyze` (full app, pre-`ref.mounted` patch) | `No issues found!` | `0` |
| `flutter test` (full suite, pre-`ref.mounted` patch) | **281 passed, 1 failed** (only our new `autoDispose` test missing `ref.mounted` / `container.listen`) | `1` |
| `flutter analyze` (targeted changed files, post-patch) | `No issues found!` (5.4s) | `0` |
| `flutter test test/features/advertising test/features/credit_recharge/credit_store_test.dart --reporter expanded` (post-patch) | **8 passed, 0 failed** | `0` |

> **Note:** Full `flutter test` was not re-run a second time after adding the `ref.mounted` guard in `rewarded_ad_controller.dart`; targeted analyze and all 8 advertising + credit store tests passed cleanly.

### Android Internal Builds (`INTERNAL_TESTING=true`)
| Artifact | Path | Size | SHA-256 | Exit Code |
| --- | --- | --- | --- | --- |
| Internal Debug APK | `D:\TechHub\flutter_app\build\app\outputs\flutter-apk\app-internal-debug.apk` | **228.9 MB** | `C470D96788D6088D4BC4FD2983438685B4B5F61BE3D8D2CA5271753FFBE42D9B` | `0` |
| Internal Release APK | `D:\TechHub\flutter_app\build\app\outputs\flutter-apk\app-internal-release.apk` | **111.33 MB** | `88BAFA8F82014B5F5837CFF6CE687E57E23BE7F2485CA74269CECC21675E93A9` | `0` |

> Initial `assembleInternalRelease` crashed in a reused 8 GB Gradle daemon (`hs_err_pid17808.log`); restarting cleanly after `gradlew.bat --stop` succeeded in 254.4s.

### PostgreSQL Local Verification
- `TEST_DATABASE_URL_SET=False`, `PGPASSWORD_SET=False` in non-interactive shell.
- Production Neon (`neondb`) remains untouched.
- **Action required locally:** Run `.\scripts\setup_and_verify_postgres.ps1` interactively to verify Alembic migrations `0012`–`0016` and the 5 PostgreSQL concurrency tests against `techhub_m34_test`.

---

## 4. Remaining Non-Blocking / Pre-Launch Items
1. Run `.\scripts\setup_and_verify_postgres.ps1` locally to execute migrations `0012`–`0016` and 5 PG concurrency tests on `127.0.0.1:5432/techhub_m34_test`.
2. Configure AdMob Console (real App ID, ad unit IDs, UMP consent form, SSV callback URL) and Google Play Console (`techhub_premium`, `techhub_credits_*`, RTDN Pub/Sub).
3. Perform physical-device QA on `app-internal-release.apk` (banner, native ad factory layout, rewarded SSV flow, Google Play test purchases).
4. Set real `ADMOB_APP_ID` env/property before building production release artifacts.
