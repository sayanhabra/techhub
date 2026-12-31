import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AdConsentStatus {
  unknown,
  granted,
  denied,
  unavailable,
}

/// Abstract User Messaging Platform (UMP) consent contract.
abstract class ConsentService {
  Future<AdConsentStatus> refreshConsent();
  bool get canRequestAds;
}

/// Safe fail-closed default until UMP consent forms are configured in AdMob Console.
class FailClosedConsentService implements ConsentService {
  @override
  bool get canRequestAds => false;

  @override
  Future<AdConsentStatus> refreshConsent() async => AdConsentStatus.unavailable;
}

final consentServiceProvider = Provider<ConsentService>((ref) {
  return FailClosedConsentService();
});

final canRequestAdsProvider = Provider<bool>((ref) {
  return ref.watch(consentServiceProvider).canRequestAds;
});
