# Phase M.8 — AdMob Integration, Rewarded Credits, Consent & Ad-Free Experience

## 1. Architecture Summary
- **Package added:** `google_mobile_ads: ^9.3.0` (compatible with Flutter 3.44.0).
- **Android App ID (`AndroidManifest.xml`):** Configured with official Google sample **test** App ID (`ca-app-pub-3940256099942544~3347511713`). Must be replaced via build-time manifest placeholder with the real AdMob App ID before production release.
- **Safe defaults:** All ad feature flags default to `false` (`AdConfiguration.safeDefault`); production mode never falls back to test ad units.
- **Server-authoritative eligibility (`adEligibilityProvider`):** Reuses existing `adsEnabledProvider` + `canRequestAdsProvider` (UMP consent fail-closed default). Premium and Internal Tester users never receive ad requests.

## 2. Flutter Module (`lib/features/advertising/`)
- `data/ad_configuration.dart` — test/prod ad unit resolution & feature flags.
- `data/consent_service.dart` — UMP `ConsentService` interface + `FailClosedConsentService` default.
- `domain/ad_eligibility.dart` — single server-authoritative eligibility provider.
- `presentation/controllers/interstitial_ad_controller.dart` — injectable clock, first-action skip, cooldown, session cap (`1/session`), overlap prevention.
- `presentation/widgets/techhub_banner_ad.dart` — lifecycle-safe banner widget collapsing cleanly on ineligible/error/offline.

## 3. Backend Rewarded Ad SSV Foundation (`0016_ad_reward_ssv`)
- Tables: `ad_reward_attempts` and `ad_reward_events` (unique `verified_transaction_id`).
- Routes (`/api/v1/ads`): `GET /reward-policy`, `POST /reward-attempts`, `GET /reward-status/{attempt_id}`.
- Credits are granted **exclusively** to `bonus_credits` via `process_verified_ssv_reward()` (`idempotency_key="ad_reward:<tx_id>"`) — **never** from client `onUserEarnedReward` callbacks and **never** into `purchased_credits`.
- Provisional defaults (disabled by default): `2` credits/reward, `3` rewards/day, `6` bonus credits/day.

## 4. Remaining AdMob Console Setup (Before Live Ads)
1. Create AdMob App ID & ad units (banner, native, interstitial, rewarded) and inject via build config.
2. Configure Google UMP GDPR/privacy consent forms in AdMob Console.
3. Implement live ECDSA signature verification endpoint for AdMob SSV callbacks using Google's rotating public keys (`gstatic.com/admob/reward/verifier-keys.json`).
4. Run `.\scripts\setup_and_verify_postgres.ps1` locally to verify migration `0016` on `techhub_m34_test`.
5. Test on a physical Android device using official Google test ads before enabling flags.
