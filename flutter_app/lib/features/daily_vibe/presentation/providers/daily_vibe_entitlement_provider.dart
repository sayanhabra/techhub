import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/daily_vibe_template_entity.dart';

/// Computes DailyVibe entitlements strictly from existing backend `isPremium`
/// status and remote `FeatureFlag`s (`ads_enabled`, `daily_vibe_enabled`).
///
/// Zero fake purchase flows or hardcoded subscription prices.
final dailyVibeEntitlementProvider = Provider<DailyVibePremiumEntitlement>((
  ref,
) {
  final auth = ref.watch(authControllerProvider);
  final flags =
      ref.watch(catalogBootstrapControllerProvider).value?.featureFlags ??
      const <String, bool>{};

  return DailyVibePremiumEntitlement(
    isPremiumUser: auth.user?.isPremium ?? false,
    // No billing/subscription SDK is wired yet in TechHub+.
    subscriptionFlowReady: flags['subscriptions_enabled'] ?? false,
    adsFlagEnabled: flags['ads_enabled'] ?? false,
    dailyVibeFlagEnabled: flags['daily_vibe_enabled'] ?? true,
  );
});

/// Exposes bundled, license-documented procedural DailyVibe template packs.
final dailyVibeTemplatePacksProvider = Provider<List<TemplatePack>>((ref) {
  return TemplatePack.bundledPacks;
});
