# Phase M.8.4 — Remaining AdMob Placement Integration Report

## 1. Completed Placements & Matrix
| Feature | File | Status |
| --- | --- | --- |
| Home banner placement | `lib/features/home/presentation/home_screen.dart` | **Mounted** (`TechHubBannerAd`, collapses when disabled/ineligible/offline) |
| Category Details banner placement | `lib/features/catalog/presentation/screens/category_details_screen.dart` | **Mounted** (`TechHubBannerAd`, collapses when disabled/ineligible/offline) |
| Credit Store Watch Ad card | `lib/features/credit_recharge/presentation/screens/credit_store_screen.dart` | **Mounted** (Free users only; disabled while `rewardedAdsEnabled == false`; server-verified bonus credits) |
| DailyVibe ad slot | `lib/features/daily_vibe/presentation/widgets/daily_vibe_feed_ad_slot.dart` | Existing entitlement-gated dev placeholder preserved; real Android `NativeAdFactory` remains deferred until physical-device render |
| UMP Consent (`UmpConsentService`) | `lib/features/advertising/data/ump_consent_service.dart` | Implemented (fail-closed) |
| Interstitial policy (`InterstitialFrequencyController`) | `lib/features/advertising/presentation/controllers/interstitial_ad_controller.dart` | Implemented & unit tested |
| Rewarded ad SSV verifier + `bonus_credits` grant | `backend/app/modules/ads_rewards/` | Implemented, ECDSA-tested, Premium/Tester rejected (`403`) |

## 2. Production Safety
- Production Neon DB (`neondb`) confirmed **untouched**.
- All ad flags remain `false` by default (`AdConfiguration.safeDefault`); zero production ad traffic requested.
- Zero client-side credit grants.

## 3. Remaining Before Live Production Ads
1. Provide real `ADMOB_APP_ID` and production ad unit IDs via deployment config.
2. Wire live `NativeAdFactory` in `MainActivity.kt` and verify on a physical Android device alongside UMP GDPR consent forms.
3. Localize the new Watch Ad card strings into EN/BN/HI ARB files in the next polish pass.
4. Run `.\scripts\setup_and_verify_postgres.ps1` locally to verify migrations `0012`–`0016` on `techhub_m34_test`.
