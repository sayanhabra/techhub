import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/barcode_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_barcode_history_item.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_history_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_providers.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_scanner_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_history_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_customization_panel.dart';

/// Unified QR & Barcode History and Favorites workspace.
///
/// Works both standalone (via `AppRoutes.qrHistory`) and embedded inside
/// `ToolDetailScreen` (via `qr-history` slug).
class QrBarcodeHistoryScreen extends ConsumerStatefulWidget {
  const QrBarcodeHistoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<QrBarcodeHistoryScreen> createState() =>
      _QrBarcodeHistoryScreenState();
}

class _QrBarcodeHistoryScreenState
    extends ConsumerState<QrBarcodeHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  IconData _iconForItem(QrBarcodeHistoryItem item) {
    if (item.isBarcode) return Icons.view_week_rounded;
    return switch (item.contentType) {
      QrContentType.websiteUrl ||
      QrContentType.socialProfile => Icons.link_rounded,
      QrContentType.wifi => Icons.wifi_rounded,
      QrContentType.upiPayment => Icons.account_balance_wallet_outlined,
      QrContentType.vCard ||
      QrContentType.businessInfo => Icons.contact_page_outlined,
      QrContentType.phone => Icons.call_outlined,
      QrContentType.email => Icons.email_outlined,
      QrContentType.sms => Icons.sms_outlined,
      QrContentType.geoLocation => Icons.location_on_outlined,
      QrContentType.calendarEvent => Icons.event_outlined,
      QrContentType.plainText => Icons.qr_code_2_rounded,
    };
  }

  Future<void> _confirmClearAll(QrHistoryStrings s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearConfirmTitle),
        content: Text(s.clearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.clearAllAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(qrBarcodeHistoryControllerProvider.notifier).clearAll();
    }
  }

  Future<void> _confirmDelete(
    QrHistoryStrings s,
    QrBarcodeHistoryItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteConfirmTitle),
        content: Text(s.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(qrBarcodeHistoryControllerProvider.notifier)
          .deleteById(item.id);
    }
  }

  Future<void> _openDetails(
    QrHistoryStrings s,
    QrBarcodeHistoryItem item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HistoryDetailSheet(
        item: item,
        strings: s,
        formatDate: _formatDate,
        onToggleFavorite: () => ref
            .read(qrBarcodeHistoryControllerProvider.notifier)
            .toggleFavorite(item.id),
        onDelete: () async {
          Navigator.of(context).pop();
          await _confirmDelete(s, item);
        },
        onOpenGenerator: () {
          Navigator.of(context).pop();
          final target = item.isBarcode
              ? BarcodeGeneratorExecutor.toolSlug
              : QrGeneratorExecutor.toolSlug;
          context.push(AppRoutes.toolDetailPath(target));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final s = QrHistoryStrings.of(context);
    final state = ref.watch(qrBarcodeHistoryControllerProvider);
    final controller = ref.read(qrBarcodeHistoryControllerProvider.notifier);
    final items = state.filteredItems;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QrNoticeBanner(
          icon: Icons.privacy_tip_outlined,
          message: s.privacyNotice,
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: s.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      controller.setSearchQuery('');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
          onChanged: (q) {
            controller.setSearchQuery(q);
            setState(() {});
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: Text(s.filterAll),
              selected: state.originFilter == QrHistoryOriginFilter.all,
              onSelected: (_) =>
                  controller.setOriginFilter(QrHistoryOriginFilter.all),
            ),
            ChoiceChip(
              label: Text(s.filterGenerated),
              selected: state.originFilter == QrHistoryOriginFilter.generated,
              onSelected: (_) =>
                  controller.setOriginFilter(QrHistoryOriginFilter.generated),
            ),
            ChoiceChip(
              label: Text(s.filterScanned),
              selected: state.originFilter == QrHistoryOriginFilter.scanned,
              onSelected: (_) =>
                  controller.setOriginFilter(QrHistoryOriginFilter.scanned),
            ),
            ChoiceChip(
              label: Text(s.filterQr),
              selected: state.symbologyFilter == QrHistorySymbologyFilter.qr,
              onSelected: (_) => controller.setSymbologyFilter(
                state.symbologyFilter == QrHistorySymbologyFilter.qr
                    ? QrHistorySymbologyFilter.all
                    : QrHistorySymbologyFilter.qr,
              ),
            ),
            ChoiceChip(
              label: Text(s.filterBarcode),
              selected:
                  state.symbologyFilter == QrHistorySymbologyFilter.barcode,
              onSelected: (_) => controller.setSymbologyFilter(
                state.symbologyFilter == QrHistorySymbologyFilter.barcode
                    ? QrHistorySymbologyFilter.all
                    : QrHistorySymbologyFilter.barcode,
              ),
            ),
            FilterChip(
              avatar: Icon(
                state.favoritesOnly
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: 16,
              ),
              label: Text(s.filterFavorites),
              selected: state.favoritesOnly,
              onSelected: (_) => controller.toggleFavoritesOnly(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            TextButton.icon(
              onPressed: controller.toggleSortOrder,
              icon: const Icon(Icons.sort_rounded, size: 18),
              label: Text(
                state.sortOrder == QrHistorySortOrder.newestFirst
                    ? s.newestFirst
                    : s.oldestFirst,
              ),
            ),
            const Spacer(),
            if (state.items.isNotEmpty)
              TextButton.icon(
                onPressed: () => _confirmClearAll(s),
                icon: Icon(
                  Icons.delete_sweep_outlined,
                  size: 18,
                  color: theme.colorScheme.error,
                ),
                label: Text(
                  s.clearAllAction,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
        if (state.errorMessage != null) ...[
          const SizedBox(height: AppSpacing.xs),
          QrNoticeBanner(
            icon: Icons.error_outline_rounded,
            message: state.errorMessage!,
            isWarning: true,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (items.isEmpty)
          TechHubCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Column(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 48,
                    color: colors.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    s.emptyTitle,
                    style: theme.textTheme.titleSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.emptySubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          for (final item in items) ...[
            TechHubCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                onTap: () => _openDetails(s, item),
                leading: CircleAvatar(
                  backgroundColor: colors.surfaceVariant,
                  child: Icon(
                    _iconForItem(item),
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                ),
                title: Text(
                  item.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${item.displayFormat} • ${item.itemKind == QrBarcodeHistoryKind.generated ? s.filterGenerated : s.filterScanned} • ${_formatDate(item.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => controller.toggleFavorite(item.id),
                      tooltip: s.filterFavorites,
                      icon: Icon(
                        item.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: item.isFavorite
                            ? colors.warning
                            : colors.textSecondary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _confirmDelete(s, item),
                      tooltip: s.deleteAction,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        const SizedBox(height: AppSpacing.lg),
      ],
    );

    if (widget.embedded) return body;

    return Scaffold(
      appBar: AppBar(title: Text(s.screenTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [body],
      ),
    );
  }
}

class _HistoryDetailSheet extends ConsumerWidget {
  const _HistoryDetailSheet({
    required this.item,
    required this.strings,
    required this.formatDate,
    required this.onToggleFavorite,
    required this.onDelete,
    required this.onOpenGenerator,
  });

  final QrBarcodeHistoryItem item;
  final QrHistoryStrings strings;
  final String Function(DateTime) formatDate;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDelete;
  final VoidCallback onOpenGenerator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final actions = ref.read(qrSmartActionServiceProvider);
    final liveItem =
        ref
            .watch(qrBarcodeHistoryControllerProvider)
            .items
            .where((e) => e.id == item.id)
            .firstOrNull ??
        item;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.detailsTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    liveItem.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: liveItem.isFavorite
                        ? colors.warning
                        : colors.textSecondary,
                  ),
                ),
              ],
            ),
            Text(
              '${liveItem.displayFormat} • ${formatDate(liveItem.createdAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: liveItem.isBarcode && liveItem.barcodeFormat != null
                  ? FutureBuilder<String>(
                      future: ref
                          .read(barcodeGeneratorServiceProvider)
                          .renderToSvg(
                            BarcodeContentEntity(
                              id: liveItem.id,
                              format: liveItem.barcodeFormat!,
                              value: liveItem.content,
                              title: liveItem.displayTitle,
                              createdAt: liveItem.createdAt,
                            ),
                            options: const BarcodeRenderOptions(),
                          ),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox(height: 90);
                        }
                        return Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: AppRadii.card,
                            border: Border.all(color: colors.border),
                          ),
                          child: SvgPicture.string(
                            snapshot.data!,
                            height: 100,
                            fit: BoxFit.contain,
                          ),
                        );
                      },
                    )
                  : QrPreviewCanvas(
                      payload: liveItem.content,
                      customization: const QrCustomizationEntity(),
                      size: 190,
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceVariant.withValues(alpha: 0.55),
                borderRadius: AppRadii.input,
                border: Border.all(color: colors.border),
              ),
              child: SelectableText(
                liveItem.content,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    await actions.copyText(liveItem.content);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(strings.copiedFeedback)),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(strings.copyAction),
                ),
                OutlinedButton.icon(
                  onPressed: () => actions.shareText(liveItem.content),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(strings.shareAction),
                ),
                OutlinedButton.icon(
                  onPressed: onOpenGenerator,
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: Text(strings.regenerateAction),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: theme.colorScheme.error,
                  ),
                  label: Text(
                    strings.deleteAction,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
