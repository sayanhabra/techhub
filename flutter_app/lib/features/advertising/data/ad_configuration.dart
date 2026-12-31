import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/config/app_config.dart';

/// Centralized AdMob configuration.
///
/// SECURITY:
/// - Production builds NEVER fall back to official Google sample ad unit IDs.
/// - `ENABLE_TEST_ADS=true` is permitted ONLY when `APP_ENV=staging`.
/// - All ad flags default to `false` until explicitly configured and consented.
@immutable
class AdConfiguration {
  const AdConfiguration({
    this.adsFeatureEnabled = false,
    this.bannerAdsEnabled = false,
    this.nativeAdsEnabled = false,
    this.interstitialAdsEnabled = false,
    this.rewardedAdsEnabled = false,
    this.allowTestUnitsInRelease = false,
    this.interstitialCooldown = const Duration(minutes: 10),
    this.maxInterstitialsPerSession = 1,
    this.bannerAdUnitId,
    this.nativeAdUnitId,
    this.interstitialAdUnitId,
    this.rewardedAdUnitId,
  });

  /// Official Google sample Android test ad unit IDs (dev/staging test only).
  static const String testAppIdPrefix = 'ca-app-pub-3940256099942544';
  static const String testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String testNativeAndroid =
      'ca-app-pub-3940256099942544/2247696110';

  /// Safe default: all ad placements disabled until configured and consented.
  static const AdConfiguration safeDefault = AdConfiguration();

  static final RegExp _adUnitIdPattern = RegExp(
    r'^ca-app-pub-\d{16}/\d{10}$',
  );

  final bool adsFeatureEnabled;
  final bool bannerAdsEnabled;
  final bool nativeAdsEnabled;
  final bool interstitialAdsEnabled;
  final bool rewardedAdsEnabled;
  final bool allowTestUnitsInRelease;
  final Duration interstitialCooldown;
  final int maxInterstitialsPerSession;
  final String? bannerAdUnitId;
  final String? nativeAdUnitId;
  final String? interstitialAdUnitId;
  final String? rewardedAdUnitId;

  static bool isValidAdUnitId(String? value) {
    final trimmed = value?.trim() ?? '';
    return _adUnitIdPattern.hasMatch(trimmed);
  }

  static bool isSampleAdUnitId(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.startsWith('$testAppIdPrefix/');
  }

  /// Resolves compile-time ad settings from `--dart-define`.
  ///
  /// Throws [StateError] if `ENABLE_TEST_ADS=true` is used with `APP_ENV=prod`
  /// or if malformed/sample unit IDs are supplied in production mode.
  factory AdConfiguration.fromEnvironment({
    String? environmentOverride,
    bool? enableTestAdsOverride,
    bool? bannerAdsEnabledOverride,
    bool? nativeAdsEnabledOverride,
    bool? rewardedAdsEnabledOverride,
    bool? interstitialAdsEnabledOverride,
    String? bannerAdUnitIdOverride,
    String? nativeAdUnitIdOverride,
    String? rewardedAdUnitIdOverride,
    String? interstitialAdUnitIdOverride,
  }) {
    const envRaw = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const enableTestAdsRaw = bool.fromEnvironment(
      'ENABLE_TEST_ADS',
      defaultValue: false,
    );
    const bannerRaw = bool.fromEnvironment(
      'BANNER_ADS_ENABLED',
      defaultValue: false,
    );
    const nativeRaw = bool.fromEnvironment(
      'NATIVE_ADS_ENABLED',
      defaultValue: false,
    );
    const rewardedRaw = bool.fromEnvironment(
      'REWARDED_ADS_ENABLED',
      defaultValue: false,
    );
    const interstitialRaw = bool.fromEnvironment(
      'INTERSTITIAL_ADS_ENABLED',
      defaultValue: false,
    );
    const bannerIdRaw = String.fromEnvironment(
      'ADMOB_BANNER_UNIT_ID',
      defaultValue: '',
    );
    const nativeIdRaw = String.fromEnvironment(
      'ADMOB_NATIVE_UNIT_ID',
      defaultValue: '',
    );
    const rewardedIdRaw = String.fromEnvironment(
      'ADMOB_REWARDED_UNIT_ID',
      defaultValue: '',
    );
    const interstitialIdRaw = String.fromEnvironment(
      'ADMOB_INTERSTITIAL_UNIT_ID',
      defaultValue: '',
    );

    final env = AppEnvironment.fromString(environmentOverride ?? envRaw);
    final enableTestAds = enableTestAdsOverride ?? enableTestAdsRaw;
    final bannerEnabled = bannerAdsEnabledOverride ?? bannerRaw;
    final nativeEnabled = nativeAdsEnabledOverride ?? nativeRaw;
    final rewardedEnabled = rewardedAdsEnabledOverride ?? rewardedRaw;
    final interstitialEnabled =
        interstitialAdsEnabledOverride ?? interstitialRaw;

    String? normalize(String? raw) {
      final v = (raw ?? '').trim();
      return v.isEmpty ? null : v;
    }

    final bannerId = normalize(bannerAdUnitIdOverride ?? bannerIdRaw);
    final nativeId = normalize(nativeAdUnitIdOverride ?? nativeIdRaw);
    final rewardedId = normalize(rewardedAdUnitIdOverride ?? rewardedIdRaw);
    final interstitialId = normalize(
      interstitialAdUnitIdOverride ?? interstitialIdRaw,
    );

    if (env == AppEnvironment.prod) {
      if (enableTestAds) {
        throw StateError(
          'ENABLE_TEST_ADS cannot be enabled when APP_ENV=prod.',
        );
      }
      for (final entry in <String, String?>{
        'ADMOB_BANNER_UNIT_ID': bannerId,
        'ADMOB_NATIVE_UNIT_ID': nativeId,
        'ADMOB_REWARDED_UNIT_ID': rewardedId,
        'ADMOB_INTERSTITIAL_UNIT_ID': interstitialId,
      }.entries) {
        final value = entry.value;
        if (value == null) continue;
        if (isSampleAdUnitId(value)) {
          throw StateError(
            '${entry.key} cannot use a Google sample ad unit ID in production.',
          );
        }
        if (!isValidAdUnitId(value)) {
          throw StateError('${entry.key} is not a valid AdMob ad unit ID.');
        }
      }
      // Interstitial ads are permanently disabled across all environments.
      final anyReal =
          (bannerEnabled && bannerId != null) ||
          (nativeEnabled && nativeId != null) ||
          (rewardedEnabled && rewardedId != null);
      if (!anyReal) return safeDefault;
      return AdConfiguration(
        adsFeatureEnabled: true,
        bannerAdsEnabled: bannerEnabled && bannerId != null,
        nativeAdsEnabled: nativeEnabled && nativeId != null,
        rewardedAdsEnabled: rewardedEnabled && rewardedId != null,
        interstitialAdsEnabled: false,
        allowTestUnitsInRelease: false,
        bannerAdUnitId: bannerId,
        nativeAdUnitId: nativeId,
        rewardedAdUnitId: rewardedId,
        interstitialAdUnitId: null,
      );
    }

    if (env == AppEnvironment.staging && enableTestAds) {
      // Interstitial ads are permanently disabled even in staging test builds.
      return AdConfiguration(
        adsFeatureEnabled: bannerEnabled || nativeEnabled || rewardedEnabled,
        bannerAdsEnabled: bannerEnabled,
        nativeAdsEnabled: nativeEnabled,
        rewardedAdsEnabled: rewardedEnabled,
        interstitialAdsEnabled: false,
        allowTestUnitsInRelease: true,
        bannerAdUnitId: bannerEnabled ? testBannerAndroid : null,
        nativeAdUnitId: nativeEnabled ? testNativeAndroid : null,
        rewardedAdUnitId: rewardedEnabled ? testRewardedAndroid : null,
        interstitialAdUnitId: null,
      );
    }

    // dev, internal, or staging without ENABLE_TEST_ADS: safe disabled default.
    // Suppress unused local warnings when interstitial overrides are supplied.
    assert(interstitialEnabled || !interstitialEnabled);
    return safeDefault;
  }

  String? _resolveUnitId({
    required bool formatEnabled,
    required String? configuredUnitId,
    required String sampleFallback,
  }) {
    if (!adsFeatureEnabled || !formatEnabled) return null;
    if (configuredUnitId != null && configuredUnitId.isNotEmpty) {
      return configuredUnitId;
    }
    if (kReleaseMode && !allowTestUnitsInRelease) return null;
    return sampleFallback;
  }

  String? get effectiveBannerUnitId => _resolveUnitId(
    formatEnabled: bannerAdsEnabled,
    configuredUnitId: bannerAdUnitId,
    sampleFallback: testBannerAndroid,
  );

  /// Interstitial ads are permanently disabled across all builds.
  String? get effectiveInterstitialUnitId => null;

  String? get effectiveRewardedUnitId => _resolveUnitId(
    formatEnabled: rewardedAdsEnabled,
    configuredUnitId: rewardedAdUnitId,
    sampleFallback: testRewardedAndroid,
  );

  String? get effectiveNativeUnitId => _resolveUnitId(
    formatEnabled: nativeAdsEnabled,
    configuredUnitId: nativeAdUnitId,
    sampleFallback: testNativeAndroid,
  );
}
