import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Decimal-safe line item displayed inside [VisionReceiptCard].
@immutable
class VisionReceiptItemView {
  const VisionReceiptItemView({
    required this.name,
    this.quantity,
    this.unitPrice,
    this.lineTotal,
  });

  final String name;
  final String? quantity;
  final String? unitPrice;
  final String? lineTotal;
}

/// Structured, arithmetic-warning-aware receipt card (never fabricates missing fields).
class VisionReceiptCard extends StatelessWidget {
  const VisionReceiptCard({
    super.key,
    this.merchantName,
    this.date,
    this.receiptNumber,
    this.currency,
    this.items = const [],
    this.subtotal,
    this.tax,
    this.discount,
    this.total,
    this.paymentMethod,
    this.warnings = const [],
    this.onClear,
  });

  final String? merchantName;
  final String? date;
  final String? receiptNumber;
  final String? currency;
  final List<VisionReceiptItemView> items;
  final String? subtotal;
  final String? tax;
  final String? discount;
  final String? total;
  final String? paymentMethod;
  final List<String> warnings;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final prefix = (currency != null && currency!.isNotEmpty)
        ? '$currency '
        : '';

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (warnings.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.warning.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in warnings)
                    Text(w, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
          if (merchantName != null)
            SelectableText(
              merchantName!,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          if (date != null)
            _MetaRow(label: l10n.visionReceiptDate, value: date!, colors: colors),
          if (receiptNumber != null)
            _MetaRow(label: l10n.visionReceiptNumber, value: receiptNumber!, colors: colors),
          if (paymentMethod != null)
            _MetaRow(label: l10n.visionReceiptPayment, value: paymentMethod!, colors: colors),
          if (items.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.quantity != null
                            ? '${item.name} × ${item.quantity}'
                            : item.name,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    if (item.lineTotal != null)
                      Text(
                        '$prefix${item.lineTotal}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
          ],
          if (subtotal != null || tax != null || discount != null || total != null) ...[
            const Divider(height: AppSpacing.lg),
            if (subtotal != null)
              _MetaRow(
                label: l10n.aiInvoiceSubtotal,
                value: '$prefix$subtotal',
                colors: colors,
              ),
            if (tax != null)
              _MetaRow(
                label: l10n.aiInvoiceTax,
                value: '$prefix$tax',
                colors: colors,
              ),
            if (discount != null)
              _MetaRow(
                label: l10n.visionReceiptDiscount,
                value: '-$prefix$discount',
                colors: colors,
              ),
            if (total != null)
              _MetaRow(
                label: l10n.aiInvoiceGrandTotal,
                value: '$prefix$total',
                colors: colors,
                emphasize: true,
              ),
          ],
          if (onClear != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(l10n.visionRemoveImage),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    required this.colors,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final TechHubPalette colors;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasize
                  ? theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    )
                  : theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
            ),
          ),
          SelectableText(
            value,
            style: emphasize
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
