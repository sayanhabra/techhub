import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/credit_recharge/domain/credit_pack_models.dart';
import 'package:techhub_app/features/credit_recharge/presentation/controllers/credit_recharge_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Localized user-friendly unified AI credit transaction history (no raw tokens/keys).
class CreditHistoryScreen extends ConsumerWidget {
  const CreditHistoryScreen({super.key});

  String _labelForType(AppLocalizations l10n, String raw) {
    return switch (raw) {
      'free_credit_reset' => l10n.monetizationTxDailyReset,
      'allocation' => l10n.monetizationTxGrant,
      'reservation' => l10n.monetizationTxReserved,
      'settlement' => l10n.monetizationTxUsed,
      'refund' => l10n.monetizationTxRefund,
      'expiration' => l10n.monetizationTxExpired,
      _ => l10n.monetizationTxActivity,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(creditRechargeControllerProvider);
    final controller = ref.read(creditRechargeControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.monetizationCreditHistoryTitle)),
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
          _ when state.history.isEmpty => ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.monetizationNoCreditTransactions),
              ),
            ],
          ),
          _ => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.history.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => _HistoryRow(
              item: state.history[index],
              title: _labelForType(l10n, state.history[index].transactionType),
            ),
          ),
        },
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item, required this.title});

  final CreditHistoryItem item;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final positive = item.amount >= 0;
    final amountText = positive ? '+${item.amount}' : '${item.amount}';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(item.status),
      trailing: Text(
        amountText,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: positive ? Colors.green.shade700 : scheme.error,
        ),
      ),
    );
  }
}
