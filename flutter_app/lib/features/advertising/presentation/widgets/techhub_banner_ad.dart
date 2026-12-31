import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';

/// Server-entitlement-aware banner ad widget.
///
/// Makes ZERO ad requests when ineligible (Premium, Internal Tester, or no
/// consent) and collapses cleanly on failure or offline mode.
class TechHubBannerAd extends ConsumerStatefulWidget {
  const TechHubBannerAd({super.key});

  @override
  ConsumerState<TechHubBannerAd> createState() => _TechHubBannerAdState();
}

class _TechHubBannerAdState extends ConsumerState<TechHubBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;
  String? _loadedUnitId;

  @override
  void dispose() {
    _banner?.dispose();
    _banner = null;
    super.dispose();
  }

  void _disposeBanner() {
    _banner?.dispose();
    _banner = null;
    _loaded = false;
    _loadedUnitId = null;
  }

  void _ensureLoaded(String unitId) {
    if (_banner != null && _loadedUnitId == unitId) return;
    _disposeBanner();
    _loadedUnitId = unitId;
    final ad = BannerAd(
      adUnitId: unitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) {
            _disposeBanner();
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (failedAd, _) {
          failedAd.dispose();
          if (mounted) {
            setState(_disposeBanner);
          } else {
            _disposeBanner();
          }
        },
      ),
    );
    _banner = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    final eligible = ref.watch(adEligibilityProvider);
    final unitId = ref.watch(adConfigurationProvider).effectiveBannerUnitId;
    if (!eligible || unitId == null || unitId.isEmpty) {
      if (_banner != null) _disposeBanner();
      return const SizedBox.shrink();
    }

    _ensureLoaded(unitId);
    final banner = _banner;
    if (!_loaded || banner == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      child: Center(
        child: SizedBox(
          width: banner.size.width.toDouble(),
          height: banner.size.height.toDouble(),
          child: AdWidget(ad: banner),
        ),
      ),
    );
  }
}
