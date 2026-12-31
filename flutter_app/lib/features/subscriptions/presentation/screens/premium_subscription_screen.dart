import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/subscriptions/domain/subscription_models.dart';
import 'package:techhub_app/features/subscriptions/presentation/controllers/subscription_controller.dart';

/// TechHub+ Premium subscription screen (server-authoritative, store-priced).
///
/// Prices are strictly retrieved from Google Play via [BillingStoreClient] and
/// are never hardcoded in Flutter.
class PremiumSubscriptionScreen extends ConsumerWidget {
  const PremiumSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(subscriptionControllerProvider);
    final entitlement = ref.watch(entitlementProvider);
    final controller = ref.read(subscriptionControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('TechHub+ Premium')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HeroCard(
              isTester: entitlement.isInternalTester,
              isPremium: entitlement.premiumEnabled,
            ),
            const SizedBox(height: 16),
            if (state.phase == SubscriptionUiPhase.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (state.phase == SubscriptionUiPhase.storeUnavailable)
              Card(
                color: scheme.surfaceContainerHighest,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.storefront_outlined),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Google Play subscriptions are not available yet. '
                          'Free tools and daily AI credits remain active.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (state.statusMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  state.statusMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  state.errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (state.current?.subscription != null) ...[
              const SizedBox(height: 16),
              _CurrentStatusCard(current: state.current!),
            ],
            const SizedBox(height: 16),
            ...state.plans.map(
              (plan) => _PlanCard(
                plan: plan,
                storeInfo: state.productFor(plan),
                enabled:
                    state.phase == SubscriptionUiPhase.ready &&
                    !entitlement.isInternalTester &&
                    !entitlement.premiumEnabled,
                onSubscribe: () => controller.subscribe(plan),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: state.phase == SubscriptionUiPhase.ready
                  ? controller.restorePurchases
                  : null,
              icon: const Icon(Icons.restore),
              label: const Text('Restore Purchases'),
            ),
            const SizedBox(height: 16),
            Text(
              'Subscriptions renew automatically through Google Play unless '
              'canceled before the end of the current billing period. '
              'Manage or cancel anytime in Google Play settings. '
              'Purchased AI credits remain separate and do not expire when '
              'a subscription ends.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.isTester, required this.isPremium});

  final bool isTester;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = isTester
        ? 'Internal Tester Access Active'
        : isPremium
        ? 'TechHub+ Premium Active'
        : 'Unlock TechHub+ Premium';
    final subtitle = isTester
        ? 'Server-verified tester entitlement is active. No purchase needed.'
        : isPremium
        ? 'All entitled Premium tools and monthly AI credits are active.'
        : 'Access Premium tools and monthly AI credits across all AI Labs.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPremium || isTester
                ? Icons.verified_rounded
                : Icons.workspace_premium_rounded,
            color: scheme.onPrimary,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimary.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentStatusCard extends StatelessWidget {
  const _CurrentStatusCard({required this.current});

  final CurrentSubscriptionModel current;

  @override
  Widget build(BuildContext context) {
    final sub = current.subscription!;
    final expiry = sub.currentPeriodEnd?.toLocal().toString().split(' ').first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Subscription',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text('Status: ${sub.status}'),
            if (expiry != null) Text('Expires: $expiry'),
            Text('Auto-renew: ${sub.autoRenewing ? 'On' : 'Off'}'),
            Text('Available AI credits: ${current.totalAvailableCredits}'),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.storeInfo,
    required this.enabled,
    required this.onSubscribe,
  });

  final SubscriptionPlanModel plan;
  final StoreProductInfo? storeInfo;
  final bool enabled;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    final priceLabel = storeInfo?.formattedPrice ?? 'Price unavailable';
    final periodLabel = plan.isYearly ? 'Yearly' : 'Monthly';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  priceLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('$periodLabel • ${plan.monthlyAiCredits} AI credits / month'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: enabled && storeInfo != null ? onSubscribe : null,
                child: Text(storeInfo != null ? 'Subscribe' : 'Unavailable'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
