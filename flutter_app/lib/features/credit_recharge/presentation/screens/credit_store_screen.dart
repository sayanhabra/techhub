import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';
import 'package:techhub_app/features/advertising/presentation/controllers/rewarded_ad_controller.dart';
import 'package:techhub_app/features/credit_recharge/domain/credit_pack_models.dart';
import 'package:techhub_app/features/credit_recharge/presentation/controllers/credit_recharge_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// TechHub+ AI Credit Store screen (available to both Free and Premium users).
///
/// Prices are never hardcoded; Google Play supplies localized pricing.
class CreditStoreScreen extends ConsumerWidget {
  const CreditStoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(creditRechargeControllerProvider);
    final entitlement = ref.watch(entitlementProvider);
    final adConfig = ref.watch(adConfigurationProvider);
    final adEligible = ref.watch(adEligibilityProvider);
    final rewardedState = ref.watch(rewardedAdNotifierProvider);
    final rewardedController = ref.read(rewardedAdNotifierProvider.notifier);
    final controller = ref.read(creditRechargeControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Credit Store')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: scheme.primary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Available AI Credits: ${entitlement.aiCreditBalance}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Purchased credits never expire with subscriptions.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (state.phase == CreditStorePhase.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (state.phase == CreditStorePhase.storeUnavailable)
              Card(
                color: scheme.surfaceContainerHighest,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Google Play credit purchases are not available yet. '
                    'No Premium subscription is required to buy AI credits.',
                  ),
                ),
              ),
            if (state.statusMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.statusMessage!,
                  style: TextStyle(color: scheme.primary),
                ),
              ),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.errorMessage!,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            const SizedBox(height: 12),
            if (!entitlement.premiumEnabled && !entitlement.isInternalTester)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Icon(Icons.play_circle_outline_rounded, color: scheme.primary),
                  title: Text(
                    l10n.adsEarnBonusCredits,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    rewardedState.phase ==
                            RewardedAdFlowPhase.verificationPending
                        ? 'Verifying reward with server…'
                        : rewardedState.phase == RewardedAdFlowPhase.credited
                        ? 'Bonus AI credits verified and added.'
                        : rewardedState.phase ==
                              RewardedAdFlowPhase.dailyLimitReached
                        ? 'Daily rewarded ad limit reached.'
                        : rewardedState.errorMessage != null
                        ? rewardedState.errorMessage!
                        : adConfig.rewardedAdsEnabled && adEligible
                        ? l10n.adsRewardOptionalHint
                        : l10n.adsRewardUnavailable,
                  ),
                  trailing: FilledButton.tonal(
                    onPressed:
                        adConfig.rewardedAdsEnabled &&
                            adEligible &&
                            !rewardedState.isBusy
                        ? rewardedController.startRewardedAd
                        : null,
                    child: Text(l10n.adsWatchAd),
                  ),
                ),
              ),
            ...state.packs.map((pack) => _CreditPackCard(pack: pack)),
            if (state.purchases.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Recent Recharge Purchases',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...state.purchases.map(
                (p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text('${p.grantedCredits} AI credits'),
                  subtitle: Text('${p.purchaseState} • ${p.consumptionState}'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CreditPackCard extends StatelessWidget {
  const _CreditPackCard({required this.pack});

  final CreditPackModel pack;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pack.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${pack.credits} AI credits'),
                ],
              ),
            ),
            const Text('Store price pending'),
          ],
        ),
      ),
    );
  }
}
