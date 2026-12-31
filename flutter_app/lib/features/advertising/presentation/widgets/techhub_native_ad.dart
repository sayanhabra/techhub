import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';

/// Server-entitlement-aware native ad widget backed by Android
/// `TechHubNativeAdFactory` (`techhub_daily_vibe_native`).
///
/// Makes ZERO ad requests when ineligible (Premium, Internal Tester, or no
/// consent) and collapses cleanly on failure or offline mode.
class TechHubNativeAd extends ConsumerStatefulWidget {
  const TechHubNativeAd({super.key});

  static const String factoryId = 'techhub_daily_vibe_native';

  @override
  ConsumerState<TechHubNativeAd> createState() => _TechHubNativeAdState();
}

class _TechHubNativeAdState extends ConsumerState<TechHubNativeAd> {
  NativeAd? _nativeAd;
  bool _loaded = false;
  String? _loadedUnitId;

  @override
  void dispose() {
    _disposeAd();
    super.dispose();
  }

  void _disposeAd() {
    _nativeAd?.dispose();
    _nativeAd = null;
    _loaded = false;
    _loadedUnitId = null;
  }

  void _ensureLoaded(String unitId) {
    if (_nativeAd != null && _loadedUnitId == unitId) return;
    _disposeAd();
    _loadedUnitId = unitId;
    final ad = NativeAd(
      adUnitId: unitId,
      factoryId: TechHubNativeAd.factoryId,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (!mounted) {
            _disposeAd();
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (failedAd, _) {
          failedAd.dispose();
          if (mounted) {
            setState(_disposeAd);
          } else {
            _disposeAd();
          }
        },
      ),
    );
    _nativeAd = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    final eligible = ref.watch(adEligibilityProvider);
    final unitId = ref.watch(adConfigurationProvider).effectiveNativeUnitId;
    if (!eligible || unitId == null || unitId.isEmpty) {
      if (_nativeAd != null) _disposeAd();
      return const SizedBox.shrink();
    }

    _ensureLoaded(unitId);
    final ad = _nativeAd;
    if (!_loaded || ad == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(height: 150, child: AdWidget(ad: ad));
  }
}
