import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/credit_recharge/presentation/controllers/credit_recharge_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Localized user-friendly AI credit recharge purchase history (no raw tokens/errors).
class PurchaseHistoryScreen extends ConsumerWidget {
  const PurchaseHistoryScreen({super.key});

  String _safeStatus(
    AppLocalizations l10n,
    String purchaseState,
    String consumptionState,
  ) {
    if (purchaseState == 'revoked') return l10n.monetizationStatusRevoked;
    if (purchaseState == 'canceled') return l10n.monetizationStatusCanceled;
    if (purchaseState == 'pending') return l10n.monetizationStatusPending;
    if (consumptionState == 'consume_pending_retry') {
      return l10n.monetizationStatusProcessing;
    }
    return l10n.monetizationStatusCompleted;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(creditRechargeControllerProvider);
    final controller = ref.read(creditRechargeControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.monetizationPurchaseHistoryTitle)),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: switch (state.phase) {
          CreditStorePhase.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          CreditStorePhase.error => ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.monetizationUnableToLoadHistory),
              ),
            ],
          ),
          _ when state.purchases.isEmpty => ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.monetizationNoPurchases),
              ),
            ],
          ),
          _ => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.purchases.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final p = state.purchases[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  l10n.monetizationAvailableCreditsLabel(p.grantedCredits),
                ),
                subtitle: Text(
                  _safeStatus(l10n, p.purchaseState, p.consumptionState),
                ),
              );
            },
          ),
        },
      ),
    );
  }
}
