import 'package:techhub_app/features/advertising/data/ad_configuration.dart';

/// Pure frequency-control policy controller for interstitial ads.
///
/// Uses an injectable clock for deterministic unit testing and guarantees:
/// - Never shows during active processing.
/// - Never exceeds `maxInterstitialsPerSession`.
/// - Enforces `interstitialCooldown` between shows.
/// - Never shows overlapping full-screen ads.
class InterstitialFrequencyController {
  InterstitialFrequencyController({
    required this.config,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AdConfiguration config;
  final DateTime Function() _clock;

  int _shownThisSession = 0;
  DateTime? _lastShownAt;
  bool _isShowing = false;
  int _completedActions = 0;

  int get shownThisSession => _shownThisSession;

  /// Records a completed user workflow action (first action never shows an ad).
  bool canShowInterstitial({
    required bool eligible,
    required bool isProcessing,
  }) {
    _completedActions++;
    if (!eligible || isProcessing || _isShowing) return false;
    if (!config.adsFeatureEnabled || !config.interstitialAdsEnabled) {
      return false;
    }
    if (_completedActions <= 1) return false;
    if (_shownThisSession >= config.maxInterstitialsPerSession) return false;
    final last = _lastShownAt;
    if (last != null && _clock().difference(last) < config.interstitialCooldown) {
      return false;
    }
    return true;
  }

  void markShowStarted() {
    _isShowing = true;
    _shownThisSession++;
    _lastShownAt = _clock();
  }

  void markDismissed() {
    _isShowing = false;
  }
}
