import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays localized synchronization status (`Local only`, `Pending`,
/// `Synchronizing`, `Synced`, `Failed`, `Authentication required`) with an
/// explicit `Sync Now` / `Retry Sync` action.
class SyncStatusCard extends ConsumerWidget {
  const SyncStatusCard({super.key, this.compact = false});

  final bool compact;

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
    final syncState = ref.watch(syncControllerProvider);

    final (
      String? svgIcon,
      IconData? fallbackIcon,
      Color color,
      String title,
      String? subtitle,
    ) = switch (syncState.status) {
      SyncOverallStatus.localOnly => (
        null,
        Icons.devices_outlined,
        colors.textSecondary,
        l10n.syncStatusLocalOnly,
        l10n.syncStatusLocalOnlySubtitle,
      ),
      SyncOverallStatus.authRequired => (
        AppIcons.lock,
        null,
        colors.accent,
        l10n.syncStatusAuthRequired,
        l10n.syncStatusAuthRequiredSubtitle,
      ),
      SyncOverallStatus.synchronizing => (
        AppIcons.refresh,
        null,
        theme.colorScheme.primary,
        l10n.syncStatusSynchronizing,
        syncState.pendingCount > 0
            ? l10n.syncPendingCount(syncState.pendingCount)
            : null,
      ),
      SyncOverallStatus.pending => (
        syncState.isOnline ? AppIcons.upload : AppIcons.offline,
        null,
        colors.accent,
        l10n.syncStatusPending,
        syncState.isOnline
            ? (syncState.pendingCount > 0
                  ? l10n.syncPendingCount(syncState.pendingCount)
                  : null)
            : l10n.syncOfflineNotice,
      ),
      SyncOverallStatus.synced => (
        AppIcons.success,
        null,
        colors.success,
        l10n.syncStatusSynced,
        syncState.lastSyncedAt != null
            ? l10n.syncLastSyncedAt(_formatTimestamp(syncState.lastSyncedAt!))
            : null,
      ),
      SyncOverallStatus.failed => (
        syncState.conflictCount > 0 ? AppIcons.warning : AppIcons.error,
        null,
        theme.colorScheme.error,
        syncState.conflictCount > 0
            ? l10n.syncConflictTitle
            : l10n.syncStatusFailed,
        syncState.conflictCount > 0
            ? l10n.syncConflictCountNotice(syncState.conflictCount)
            : (syncState.lastErrorMessage ??
                  (syncState.isOnline ? null : l10n.syncOfflineNotice)),
      ),
    };

    Widget buildStatusIcon() {
      if (syncState.status == SyncOverallStatus.synchronizing) {
        return SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        );
      }
      if (svgIcon != null) {
        return TechHubIcon(svgIcon, size: compact ? 18 : 20, color: color);
      }
      return Icon(fallbackIcon, size: compact ? 18 : 20, color: color);
    }

    if (compact) {
      return TechHubCard(
        backgroundColor: colors.surfaceVariant,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            buildStatusIcon(),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (syncState.status != SyncOverallStatus.localOnly &&
                syncState.status != SyncOverallStatus.authRequired)
              TextButton(
                onPressed: syncState.status == SyncOverallStatus.synchronizing
                    ? null
                    : () => syncState.status == SyncOverallStatus.failed
                          ? ref
                                .read(syncControllerProvider.notifier)
                                .retryFailed()
                          : ref.read(syncControllerProvider.notifier).syncNow(),
                child: Text(
                  syncState.status == SyncOverallStatus.failed
                      ? l10n.syncRetryAction
                      : l10n.syncNowAction,
                ),
              ),
          ],
        ),
      );
    }

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: buildStatusIcon(),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (!syncState.isOnline &&
              syncState.status != SyncOverallStatus.localOnly &&
              syncState.status != SyncOverallStatus.pending) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.syncOfflineNotice,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ],
          if (syncState.status != SyncOverallStatus.localOnly) ...[
            const SizedBox(height: AppSpacing.md),
            if (syncState.status == SyncOverallStatus.authRequired)
              TechHubSecondaryButton(
                label: l10n.signIn,
                svgIcon: AppIcons.secureLogin,
                isExpanded: true,
                onPressed: () => context.push(
                  Uri(
                    path: AppRoutes.login,
                    queryParameters: {'redirect': AppRoutes.profile},
                  ).toString(),
                ),
              )
            else
              TechHubSecondaryButton(
                label: syncState.status == SyncOverallStatus.failed
                    ? l10n.syncRetryAction
                    : l10n.syncNowAction,
                svgIcon: syncState.status == SyncOverallStatus.failed
                    ? AppIcons.retry
                    : AppIcons.refresh,
                isExpanded: true,
                onPressed: syncState.status == SyncOverallStatus.synchronizing
                    ? null
                    : () => syncState.status == SyncOverallStatus.failed
                          ? ref
                                .read(syncControllerProvider.notifier)
                                .retryFailed()
                          : ref.read(syncControllerProvider.notifier).syncNow(),
              ),
          ],
        ],
      ),
    );
  }
}
