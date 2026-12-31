import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/credit_recharge/presentation/screens/credit_store_screen.dart';
import 'package:techhub_app/features/monetization/presentation/screens/credit_history_screen.dart';
import 'package:techhub_app/features/monetization/presentation/screens/purchase_history_screen.dart';
import 'package:techhub_app/features/subscriptions/presentation/screens/premium_subscription_screen.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Unified TechHub+ monetization entry point reusing existing subscription,
/// AI credit recharge, and server-authoritative entitlement state.
class MonetizationHubScreen extends ConsumerWidget {
  const MonetizationHubScreen({super.key});

  static final Uri _playSubscriptionsUri = Uri.parse(
    'https://play.google.com/store/account/subscriptions',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entitlement = ref.watch(entitlementProvider);

    final membershipTitle = entitlement.isInternalTester
        ? l10n.monetizationInternalTester
        : entitlement.premiumEnabled
        ? l10n.monetizationPremiumPlan
        : l10n.monetizationFreePlan;
    final membershipSubtitle = entitlement.isInternalTester
        ? l10n.monetizationTesterSubtitle
        : entitlement.premiumEnabled
        ? l10n.monetizationPremiumSubtitle
        : l10n.monetizationFreeSubtitle;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.monetizationTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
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
                Text(
                  membershipTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  membershipSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: scheme.onPrimary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.monetizationAvailableCreditsLabel(
                          entitlement.aiCreditBalance,
                        ),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _HubTile(
            icon: Icons.workspace_premium_rounded,
            title: l10n.monetizationPremiumPlansTitle,
            subtitle: l10n.monetizationPremiumPlansSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PremiumSubscriptionScreen(),
              ),
            ),
          ),
          _HubTile(
            icon: Icons.add_circle_outline_rounded,
            title: l10n.monetizationBuyCreditsTitle,
            subtitle: l10n.monetizationBuyCreditsSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CreditStoreScreen(),
              ),
            ),
          ),
          _HubTile(
            icon: Icons.history_rounded,
            title: l10n.monetizationCreditHistoryTitle,
            subtitle: l10n.monetizationCreditHistorySubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CreditHistoryScreen(),
              ),
            ),
          ),
          _HubTile(
            icon: Icons.receipt_long_rounded,
            title: l10n.monetizationPurchaseHistoryTitle,
            subtitle: l10n.monetizationPurchaseHistorySubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PurchaseHistoryScreen(),
              ),
            ),
          ),
          if (entitlement.premiumEnabled && !entitlement.isInternalTester)
            _HubTile(
              icon: Icons.manage_accounts_outlined,
              title: l10n.monetizationManageSubscriptionTitle,
              subtitle: l10n.monetizationManageSubscriptionSubtitle,
              onTap: () => launchUrl(
                _playSubscriptionsUri,
                mode: LaunchMode.externalApplication,
              ),
            ),
        ],
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
