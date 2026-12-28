import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';

void main() {
  group('AppConfig internal testing flag', () {
    test('defaults to production / false', () {
      expect(AppConfig.defaultInternalTesting, isFalse);
      final cfg = AppConfig.fromEnvironment(
        environmentOverride: 'dev',
        internalTestingOverride: false,
      );
      expect(cfg.isInternalBuild, isFalse);
      expect(cfg.appDisplayName, 'TechHub+');
      expect(cfg.enableAds, isTrue);
    });

    test('internal override updates branding and build-level ad switch only', () {
      final cfg = AppConfig.fromEnvironment(
        environmentOverride: 'dev',
        internalTestingOverride: true,
      );
      expect(cfg.isInternalBuild, isTrue);
      expect(cfg.appDisplayName, 'TechHub+ Beta');
      expect(cfg.enableAds, isFalse);
      // Flag alone never unlocks EntitlementModel.freeFallback.
      expect(EntitlementModel.freeFallback.premiumEnabled, isFalse);
      expect(EntitlementModel.freeFallback.isInternalTester, isFalse);
    });
  });

  group('EntitlementModel', () {
    test('parses internal_tester response accurately', () {
      final model = EntitlementModel.fromJson({
        'access_level': 'internal_tester',
        'is_internal_tester': true,
        'premium_enabled': true,
        'ads_enabled': false,
        'subscription_required': false,
        'local_premium_unlimited': true,
        'can_access_premium_tools': true,
        'can_access_premium_templates': true,
        'can_access_premium_export': true,
        'can_access_premium_history': true,
        'can_use_advanced_ai_tools': true,
        'ai_credit_balance': 85,
        'ai_credit_limit': 100,
        'daily_ai_request_limit': 15,
      });
      expect(model.accessLevel, AccessLevel.internalTester);
      expect(model.isInternalTester, isTrue);
      expect(model.shouldShowAds, isFalse);
      expect(model.shouldShowPaywalls, isFalse);
      expect(model.aiCreditBalance, 85);
      expect(model.aiCreditLimit, 100);
    });

    test('fails closed on tampered/mismatch payload', () {
      final model = EntitlementModel.fromJson({
        'access_level': 'free',
        'is_internal_tester': true,
        'premium_enabled': false,
        'ads_enabled': true,
        'subscription_required': true,
      });
      expect(model.accessLevel, AccessLevel.free);
      expect(model.isInternalTester, isFalse);
      expect(model.shouldShowAds, isTrue);
      expect(model.shouldShowPaywalls, isTrue);
    });
  });
}
