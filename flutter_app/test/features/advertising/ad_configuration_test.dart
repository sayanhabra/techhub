import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/advertising/data/ad_configuration.dart';
import 'package:techhub_app/features/advertising/data/consent_service.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';

void main() {
  test('production with test ads disabled returns safe default', () {
    final cfg = AdConfiguration.fromEnvironment(
      environmentOverride: 'prod',
      enableTestAdsOverride: false,
    );
    expect(cfg.adsFeatureEnabled, isFalse);
    expect(cfg.effectiveBannerUnitId, isNull);
    expect(cfg.effectiveNativeUnitId, isNull);
    expect(cfg.effectiveRewardedUnitId, isNull);
    expect(cfg.effectiveInterstitialUnitId, isNull);
  });

  test('production with ENABLE_TEST_ADS=true throws StateError', () {
    expect(
      () => AdConfiguration.fromEnvironment(
        environmentOverride: 'prod',
        enableTestAdsOverride: true,
        bannerAdsEnabledOverride: true,
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('production rejects sample and malformed AdMob unit IDs', () {
    expect(
      () => AdConfiguration.fromEnvironment(
        environmentOverride: 'prod',
        bannerAdsEnabledOverride: true,
        bannerAdUnitIdOverride: AdConfiguration.testBannerAndroid,
      ),
      throwsA(isA<StateError>()),
    );
    expect(
      () => AdConfiguration.fromEnvironment(
        environmentOverride: 'prod',
        bannerAdsEnabledOverride: true,
        bannerAdUnitIdOverride: 'ca-app-pub-invalid',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('production accepts valid non-sample unit IDs and never falls back', () {
    const realBanner = 'ca-app-pub-1234567890123456/1111111111';
    final cfg = AdConfiguration.fromEnvironment(
      environmentOverride: 'prod',
      enableTestAdsOverride: false,
      bannerAdsEnabledOverride: true,
      nativeAdsEnabledOverride: true,
      bannerAdUnitIdOverride: realBanner,
    );
    expect(cfg.adsFeatureEnabled, isTrue);
    expect(cfg.bannerAdsEnabled, isTrue);
    expect(cfg.effectiveBannerUnitId, realBanner);
    expect(cfg.nativeAdsEnabled, isFalse);
    expect(cfg.effectiveNativeUnitId, isNull);
  });

  test('staging with ENABLE_TEST_ADS=true enables only requested sample units', () {
    final cfg = AdConfiguration.fromEnvironment(
      environmentOverride: 'staging',
      enableTestAdsOverride: true,
      bannerAdsEnabledOverride: true,
      nativeAdsEnabledOverride: true,
      rewardedAdsEnabledOverride: true,
      interstitialAdsEnabledOverride: false,
    );
    expect(cfg.adsFeatureEnabled, isTrue);
    expect(cfg.allowTestUnitsInRelease, isTrue);
    expect(cfg.effectiveBannerUnitId, AdConfiguration.testBannerAndroid);
    expect(cfg.effectiveNativeUnitId, AdConfiguration.testNativeAndroid);
    expect(cfg.effectiveRewardedUnitId, AdConfiguration.testRewardedAndroid);
    expect(cfg.interstitialAdsEnabled, isFalse);
    expect(cfg.effectiveInterstitialUnitId, isNull);
  });

  test('staging with ENABLE_TEST_ADS=false stays disabled', () {
    final cfg = AdConfiguration.fromEnvironment(
      environmentOverride: 'staging',
      enableTestAdsOverride: false,
      bannerAdsEnabledOverride: true,
      nativeAdsEnabledOverride: true,
      rewardedAdsEnabledOverride: true,
    );
    expect(cfg.adsFeatureEnabled, isFalse);
    expect(cfg.effectiveBannerUnitId, isNull);
    expect(cfg.effectiveNativeUnitId, isNull);
    expect(cfg.effectiveRewardedUnitId, isNull);
  });

  test('staging test ads still respect entitlement suppression for Premium/Tester', () {
    final stagingCfg = AdConfiguration.fromEnvironment(
      environmentOverride: 'staging',
      enableTestAdsOverride: true,
      bannerAdsEnabledOverride: true,
      nativeAdsEnabledOverride: true,
      rewardedAdsEnabledOverride: true,
    );

    final freeContainer = ProviderContainer(
      overrides: [
        adConfigurationProvider.overrideWithValue(stagingCfg),
        adsEnabledProvider.overrideWithValue(true),
        canRequestAdsProvider.overrideWithValue(true),
      ],
    );
    addTearDown(freeContainer.dispose);
    expect(freeContainer.read(adEligibilityProvider), isTrue);

    final suppressedContainer = ProviderContainer(
      overrides: [
        adConfigurationProvider.overrideWithValue(stagingCfg),
        adsEnabledProvider.overrideWithValue(false),
        canRequestAdsProvider.overrideWithValue(true),
      ],
    );
    addTearDown(suppressedContainer.dispose);
    expect(suppressedContainer.read(adEligibilityProvider), isFalse);
  });

  test('AdMob unit ID validator checks exact format', () {
    expect(
      AdConfiguration.isValidAdUnitId('ca-app-pub-1234567890123456/1234567890'),
      isTrue,
    );
    expect(AdConfiguration.isValidAdUnitId('ca-app-pub-123/456'), isFalse);
    expect(AdConfiguration.isSampleAdUnitId(AdConfiguration.testBannerAndroid), isTrue);
    expect(
      AdConfiguration.isSampleAdUnitId('ca-app-pub-1234567890123456/1234567890'),
      isFalse,
    );
  });

  test('interstitial ads stay permanently disabled in prod, staging, and internal', () {
    const realInterstitial = 'ca-app-pub-1234567890123456/9999999999';

    final prod = AdConfiguration.fromEnvironment(
      environmentOverride: 'prod',
      interstitialAdsEnabledOverride: true,
      interstitialAdUnitIdOverride: realInterstitial,
    );
    expect(prod.adsFeatureEnabled, isFalse);
    expect(prod.interstitialAdsEnabled, isFalse);
    expect(prod.interstitialAdUnitId, isNull);
    expect(prod.effectiveInterstitialUnitId, isNull);

    final staging = AdConfiguration.fromEnvironment(
      environmentOverride: 'staging',
      enableTestAdsOverride: true,
      interstitialAdsEnabledOverride: true,
      bannerAdsEnabledOverride: true,
    );
    expect(staging.bannerAdsEnabled, isTrue);
    expect(staging.interstitialAdsEnabled, isFalse);
    expect(staging.interstitialAdUnitId, isNull);
    expect(staging.effectiveInterstitialUnitId, isNull);

    final internal = AdConfiguration.fromEnvironment(
      environmentOverride: 'internal',
      enableTestAdsOverride: true,
      interstitialAdsEnabledOverride: true,
    );
    expect(internal.adsFeatureEnabled, isFalse);
    expect(internal.interstitialAdsEnabled, isFalse);
    expect(internal.interstitialAdUnitId, isNull);
    expect(internal.effectiveInterstitialUnitId, isNull);
  });
}
