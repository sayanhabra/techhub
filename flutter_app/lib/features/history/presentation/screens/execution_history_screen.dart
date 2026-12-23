import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/history/domain/tool_execution_log.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays safe metadata-only local tool execution logs and clear controls.
class ExecutionHistoryScreen extends ConsumerWidget {
  const ExecutionHistoryScreen({super.key});

  Future<void> _confirmClear(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearHistoryConfirmTitle),
        content: Text(l10n.clearHistoryConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.clearHistoryAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(historyControllerProvider.notifier).clearAll();
    }
  }

  String _formatTimestamp(DateTime utcTime) {
    final local = utcTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final logsAsync = ref.watch(executionLogsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.executionHistoryTitle),
        actions: [
          if ((logsAsync.asData?.value ?? const []).isNotEmpty)
            TextButton.icon(
              onPressed: () => _confirmClear(context, ref, l10n),
              icon: TechHubIcon(
                AppIcons.delete,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              label: Text(l10n.clearHistoryAction),
            ),
        ],
      ),
      body: SafeArea(
        child: logsAsync.when(
          loading: () =>
              Center(child: TechHubLoadingIndicator(label: l10n.loading)),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: TechHubEmptyState(
                icon: Icons.error_outline_rounded,
                svgIcon: AppIcons.error,
                title: l10n.initializationErrorTitle,
                subtitle: l10n.initializationErrorSubtitle,
                actionLabel: l10n.retry,
                actionSvgIcon: AppIcons.refresh,
                onAction: () => ref.invalidate(executionLogsListProvider),
              ),
            ),
          ),
          data: (logs) {
            if (logs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: TechHubCard(
                      child: TechHubEmptyState(
                        icon: Icons.receipt_long_outlined,
                        svgIcon: AppIcons.history,
                        illustration: AppIllustrations.featureProductivity,
                        title: l10n.executionHistoryEmptyTitle,
                        subtitle: l10n.executionHistoryEmptySubtitle,
                      ),
                    ),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              itemCount: logs.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final entry = logs[index];
                final isSuccess =
                    entry.status == ToolExecutionLogStatus.success;
                final statusColor = isSuccess
                    ? colors.success
                    : theme.colorScheme.error;
                final toolSvg = CatalogVisualMapper.svgAssetForTool(
                  slug: entry.slug,
                  iconName: '',
                );

                return TechHubCard(
                  onTap: () =>
                      context.push(AppRoutes.toolDetailPath(entry.slug)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TechHubIcon(
                            toolSvg ?? AppIcons.history,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              entry.toolName,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TechHubIcon(
                                  isSuccess ? AppIcons.success : AppIcons.error,
                                  size: 12,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isSuccess
                                      ? l10n.executionStatusSuccess
                                      : l10n.executionStatusFailure,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        entry.safeSummary,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        entry.durationMs != null
                            ? '${_formatTimestamp(entry.executedAt)} • ${entry.durationMs} ms'
                            : _formatTimestamp(entry.executedAt),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
