import 'package:flutter/foundation.dart';

/// Centralized AdMob configuration.
///
/// SECURITY: Development builds strictly use official Google sample test ad
/// units. Production ad unit IDs must come from deployment configuration —
/// never hardcode real production ad unit IDs in Dart source.
@immutable
class AdConfiguration {
  const AdConfiguration({
    this.adsFeatureEnabled = false,
    this.bannerAdsEnabled = false,
    this.nativeAdsEnabled = false,
    this.interstitialAdsEnabled = false,
    this.rewardedAdsEnabled = false,
    this.interstitialCooldown = const Duration(minutes: 10),
    this.maxInterstitialsPerSession = 1,
    this.bannerAdUnitId,
    this.nativeAdUnitId,
    this.interstitialAdUnitId,
    this.rewardedAdUnitId,
  });

  /// Official Google sample Android test ad unit IDs (development only).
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

  final bool adsFeatureEnabled;
  final bool bannerAdsEnabled;
  final bool nativeAdsEnabled;
  final bool interstitialAdsEnabled;
  final bool rewardedAdsEnabled;
  final Duration interstitialCooldown;
  final int maxInterstitialsPerSession;
  final String? bannerAdUnitId;
  final String? nativeAdUnitId;
  final String? interstitialAdUnitId;
  final String? rewardedAdUnitId;

  String? get effectiveBannerUnitId {
    if (!adsFeatureEnabled || !bannerAdsEnabled) return null;
    if (kReleaseMode) return bannerAdUnitId;
    return bannerAdUnitId ?? testBannerAndroid;
  }

  String? get effectiveInterstitialUnitId {
    if (!adsFeatureEnabled || !interstitialAdsEnabled) return null;
    if (kReleaseMode) return interstitialAdUnitId;
    return interstitialAdUnitId ?? testInterstitialAndroid;
  }

  String? get effectiveRewardedUnitId {
    if (!adsFeatureEnabled || !rewardedAdsEnabled) return null;
    if (kReleaseMode) return rewardedAdUnitId;
    return rewardedAdUnitId ?? testRewardedAndroid;
  }

  String? get effectiveNativeUnitId {
    if (!adsFeatureEnabled || !nativeAdsEnabled) return null;
    if (kReleaseMode) return nativeAdUnitId;
    return nativeAdUnitId ?? testNativeAndroid;
  }
}
