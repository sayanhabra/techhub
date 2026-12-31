import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:techhub_app/features/advertising/data/consent_service.dart';

/// Real Google User Messaging Platform (UMP) consent implementation.
///
/// Fails closed on any error and initializes [MobileAds] at most once only
/// when the consent SDK permits requesting ads.
class UmpConsentService implements ConsentService {
  bool _canRequestAds = false;
  bool _sdkInitialized = false;

  @override
  bool get canRequestAds => _canRequestAds;

  @override
  Future<AdConsentStatus> refreshConsent() async {
    final completer = Completer<AdConsentStatus>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          final allowed = await ConsentInformation.instance.canRequestAds();
          _canRequestAds = allowed;
          if (allowed && !_sdkInitialized) {
            await MobileAds.instance.initialize();
            _sdkInitialized = true;
          }
          if (!completer.isCompleted) {
            completer.complete(
              allowed ? AdConsentStatus.granted : AdConsentStatus.denied,
            );
          }
        } catch (_) {
          _canRequestAds = false;
          if (!completer.isCompleted) {
            completer.complete(AdConsentStatus.unavailable);
          }
        }
      },
      (_) {
        _canRequestAds = false;
        if (!completer.isCompleted) {
          completer.complete(AdConsentStatus.unavailable);
        }
      },
    );
    return completer.future;
  }
}
