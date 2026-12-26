import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_export_service.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/providers/vision_history_providers.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

enum _DateRangeFilter { all, today, week, month }

/// Premium owner-scoped History & Favorites screen for AI Vision Studio.
class VisionHistoryScreen extends ConsumerStatefulWidget {
  const VisionHistoryScreen({super.key, this.initialFavoritesOnly = false});

  final bool initialFavoritesOnly;

  @override
  ConsumerState<VisionHistoryScreen> createState() =>
      _VisionHistoryScreenState();
}

class _VisionHistoryScreenState extends ConsumerState<VisionHistoryScreen> {
  final TextEditingController _search = TextEditingController();
  late int _initialTab;
  _DateRangeFilter _dateFilter = _DateRangeFilter.all;
  VisionResultType? _typeFilter;

  @override
  void initState() {
    super.initState();
    _initialTab = widget.initialFavoritesOnly ? 1 : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(visionHistoryControllerProvider.notifier).pruneExpired();
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _typeLabel(AppLocalizations l10n, VisionResultType type) {
    switch (type) {
      case VisionResultType.analysis:
        return l10n.visionTypeAnalysis;
      case VisionResultType.caption:
        return l10n.visionTypeCaption;
      case VisionResultType.ocr:
        return l10n.visionTypeOcr;
      case VisionResultType.translation:
        return l10n.visionTypeTranslation;
      case VisionResultType.productDescription:
        return l10n.visionTypeProduct;
      case VisionResultType.receipt:
        return l10n.visionTypeReceipt;
      case VisionResultType.generatedImage:
        return l10n.visionTypeGenerated;
      case VisionResultType.editedImage:
        return l10n.visionTypeEdited;
    }
  }

  String _statusLabel(AppLocalizations l10n, VisionHistoryStatus status) {
    switch (status) {
      case VisionHistoryStatus.completed:
        return l10n.visionHistoryStatusCompleted;
      case VisionHistoryStatus.failed:
        return l10n.visionHistoryStatusFailed;
      case VisionHistoryStatus.pending:
        return l10n.visionHistoryStatusPending;
    }
  }

  bool _matchesDate(VisionHistoryItem item, DateTime now) {
    final diff = now.difference(item.createdAt.toUtc());
    switch (_dateFilter) {
      case _DateRangeFilter.all:
        return true;
      case _DateRangeFilter.today:
        final local = item.createdAt.toLocal();
        final today = now.toLocal();
        return local.year == today.year &&
            local.month == today.month &&
            local.day == today.day;
      case _DateRangeFilter.week:
        return diff <= const Duration(days: 7);
      case _DateRangeFilter.month:
        return diff <= const Duration(days: 30);
    }
  }

  Future<void> _confirmDelete(BuildContext context, VisionHistoryItem item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.deleteAction),
        content: Text(l10n.visionHistoryDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(visionHistoryControllerProvider.notifier).delete(item.id);
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.visionHistoryClearAll),
        content: Text(l10n.visionHistoryClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(visionHistoryControllerProvider.notifier).clearAll();
    }
  }

  void _showRetentionDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.visionHistoryRetentionTitle),
        content: Text(l10n.visionHistoryRetentionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(MaterialLocalizations.of(dialog).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = ref.watch(visionHistoryControllerProvider);
    final now = DateTime.now().toUtc();
    final query = _search.text.trim().toLowerCase();

    final filtered = items.where((item) {
      if (_typeFilter != null && item.resultType != _typeFilter) return false;
      if (!_matchesDate(item, now)) return false;
      if (query.isEmpty) return true;
      return '${item.title} ${item.toolId} ${item.textPreview ?? ''} ${item.metadata.values.join(' ')}'
          .toLowerCase()
          .contains(query);
    }).toList();

    final hasActiveFilters =
        query.isNotEmpty ||
        _dateFilter != _DateRangeFilter.all ||
        _typeFilter != null;

    Widget buildList({required bool favoritesOnly}) {
      final rows = favoritesOnly
          ? filtered.where((e) => e.isFavorite).toList()
          : filtered;

      if (rows.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  favoritesOnly
                      ? Icons.star_outline_rounded
                      : Icons.history_rounded,
                  size: 48,
                  color: context.techHubColors.textSecondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hasActiveFilters
                      ? l10n.visionHistoryNoMatches
                      : favoritesOnly
                      ? l10n.visionFavoritesEmpty
                      : l10n.visionHistoryEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.techHubColors.textSecondary,
                  ),
                ),
                if (hasActiveFilters) ...[
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    onPressed: () => setState(() {
                      _search.clear();
                      _dateFilter = _DateRangeFilter.all;
                      _typeFilter = null;
                    }),
                    child: Text(l10n.visionResetFilters),
                  ),
                ],
              ],
            ),
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => _HistoryCard(
          item: rows[index],
          typeLabel: _typeLabel(l10n, rows[index].resultType),
          statusLabel: _statusLabel(l10n, rows[index].status),
          onToggleFavorite: () => ref
              .read(visionHistoryControllerProvider.notifier)
              .toggleFavorite(rows[index].id),
          onExport: () => showVisionExportSheet(context, rows[index]),
          onDelete: () => _confirmDelete(context, rows[index]),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      initialIndex: _initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.visionHistoryTitle),
          actions: [
            IconButton(
              tooltip: l10n.visionHistoryRetentionTitle,
              onPressed: () => _showRetentionDialog(context),
              icon: const Icon(Icons.privacy_tip_outlined),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'cache') {
                  await ref
                      .read(visionHistoryControllerProvider.notifier)
                      .clearCachedThumbnails();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(l10n.visionHistoryClearCacheDone),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                } else if (value == 'clear') {
                  await _confirmClearAll(context);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'cache',
                  child: Text(l10n.visionHistoryClearCache),
                ),
                PopupMenuItem(
                  value: 'clear',
                  child: Text(l10n.visionHistoryClearAll),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.visionHistoryTitle),
              Tab(text: l10n.visionFavoritesTitle),
            ],
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: l10n.visionSearchHint,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _search.text.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () => setState(_search.clear),
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final (value, label) in [
                                (_DateRangeFilter.all, l10n.visionHistoryDateAll),
                                (_DateRangeFilter.today, l10n.visionHistoryDateToday),
                                (_DateRangeFilter.week, l10n.visionHistoryDateWeek),
                                (_DateRangeFilter.month, l10n.visionHistoryDateMonth),
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                                  child: ChoiceChip(
                                    label: Text(label),
                                    selected: _dateFilter == value,
                                    onSelected: (_) =>
                                        setState(() => _dateFilter = value),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: AppSpacing.xs),
                                child: ChoiceChip(
                                  label: Text(l10n.visionAllCategories),
                                  selected: _typeFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _typeFilter = null),
                                ),
                              ),
                              for (final type in VisionResultType.values)
                                Padding(
                                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                                  child: ChoiceChip(
                                    label: Text(_typeLabel(l10n, type)),
                                    selected: _typeFilter == type,
                                    onSelected: (_) => setState(
                                      () => _typeFilter =
                                          _typeFilter == type ? null : type,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        buildList(favoritesOnly: false),
                        buildList(favoritesOnly: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.typeLabel,
    required this.statusLabel,
    required this.onToggleFavorite,
    required this.onExport,
    required this.onDelete,
  });

  final VisionHistoryItem item;
  final String typeLabel;
  final String statusLabel;
  final VoidCallback onToggleFavorite;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final locale = MaterialLocalizations.of(context);
    final localDate = item.createdAt.toLocal();

    final statusColor = switch (item.status) {
      VisionHistoryStatus.completed => colors.success,
      VisionHistoryStatus.failed => theme.colorScheme.error,
      VisionHistoryStatus.pending => colors.warning,
    };

    return TechHubCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.thumbnailPath != null &&
                  item.thumbnailPath!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(item.thumbnailPath!),
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 60,
                      height: 60,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$typeLabel · ${locale.formatMediumDate(localDate)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.visionFavoritesTitle,
                onPressed: onToggleFavorite,
                icon: Icon(
                  item.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: item.isFavorite ? theme.colorScheme.primary : null,
                ),
              ),
            ],
          ),
          if (item.textPreview != null &&
              item.textPreview!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.textPreview!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ],
          if (item.status == VisionHistoryStatus.failed &&
              item.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const Divider(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              TextButton.icon(
                onPressed: onExport,
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(l10n.visionExportTitle),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(l10n.deleteAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
