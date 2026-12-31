import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/advertising/data/ad_configuration.dart';
import 'package:techhub_app/features/advertising/data/consent_service.dart';

final adConfigurationProvider = Provider<AdConfiguration>((ref) {
  return AdConfiguration.fromEnvironment();
});

/// Server-authoritative ad eligibility reusing existing [adsEnabledProvider].
///
/// Never shows ads to Premium users, Internal Testers, or users without consent.
final adEligibilityProvider = Provider<bool>((ref) {
  final cfg = ref.watch(adConfigurationProvider);
  if (!cfg.adsFeatureEnabled) return false;
  final entitlementAllowsAds = ref.watch(adsEnabledProvider);
  if (!entitlementAllowsAds) return false;
  final consentAllowed = ref.watch(canRequestAdsProvider);
  return consentAllowed;
});
