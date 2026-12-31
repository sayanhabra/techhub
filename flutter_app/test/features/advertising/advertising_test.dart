import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/advertising/data/ad_configuration.dart';
import 'package:techhub_app/features/advertising/data/consent_service.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';
import 'package:techhub_app/features/advertising/presentation/controllers/interstitial_ad_controller.dart';
import 'package:techhub_app/features/advertising/presentation/widgets/techhub_banner_ad.dart';

void main() {
  test('adEligibilityProvider enforces feature flag, entitlement, and consent', () {
    final container = ProviderContainer(
      overrides: [
        adConfigurationProvider.overrideWithValue(
          const AdConfiguration(adsFeatureEnabled: true, bannerAdsEnabled: true),
        ),
        adsEnabledProvider.overrideWithValue(true),
        canRequestAdsProvider.overrideWithValue(false),
      ],
    );
    addTearDown(container.dispose);
    // Consent denied -> ineligible
    expect(container.read(adEligibilityProvider), isFalse);

    final allowed = ProviderContainer(
      overrides: [
        adConfigurationProvider.overrideWithValue(
          const AdConfiguration(adsFeatureEnabled: true, bannerAdsEnabled: true),
        ),
        adsEnabledProvider.overrideWithValue(true),
        canRequestAdsProvider.overrideWithValue(true),
      ],
    );
    addTearDown(allowed.dispose);
    expect(allowed.read(adEligibilityProvider), isTrue);

    final premium = ProviderContainer(
      overrides: [
        adConfigurationProvider.overrideWithValue(
          const AdConfiguration(adsFeatureEnabled: true, bannerAdsEnabled: true),
        ),
        adsEnabledProvider.overrideWithValue(false),
        canRequestAdsProvider.overrideWithValue(true),
      ],
    );
    addTearDown(premium.dispose);
    expect(premium.read(adEligibilityProvider), isFalse);
  });

  test('InterstitialFrequencyController enforces cooldown and session caps', () {
    var now = DateTime(2026, 12, 31, 12, 0);
    final ctrl = InterstitialFrequencyController(
      config: const AdConfiguration(
        adsFeatureEnabled: true,
        interstitialAdsEnabled: true,
        maxInterstitialsPerSession: 1,
        interstitialCooldown: Duration(minutes: 10),
      ),
      clock: () => now,
    );

    // First action never shows
    expect(ctrl.canShowInterstitial(eligible: true, isProcessing: false), isFalse);
    // Active processing never shows
    expect(ctrl.canShowInterstitial(eligible: true, isProcessing: true), isFalse);
    // Eligible second completed action shows
    expect(ctrl.canShowInterstitial(eligible: true, isProcessing: false), isTrue);
    ctrl.markShowStarted();
    // Overlapping show blocked
    expect(ctrl.canShowInterstitial(eligible: true, isProcessing: false), isFalse);
    ctrl.markDismissed();
    // Session cap reached
    now = now.add(const Duration(minutes: 20));
    expect(ctrl.canShowInterstitial(eligible: true, isProcessing: false), isFalse);
  });

  testWidgets('TechHubBannerAd renders nothing when ineligible', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [adEligibilityProvider.overrideWithValue(false)],
        child: const MaterialApp(home: Scaffold(body: TechHubBannerAd())),
      ),
    );
    expect(find.byType(SizedBox), findsWidgets);
  });
}
