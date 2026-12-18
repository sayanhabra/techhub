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
      IconData icon,
      Color color,
      String title,
      String? subtitle,
    ) = switch (syncState.status) {
      SyncOverallStatus.localOnly => (
        Icons.devices_outlined,
        colors.textSecondary,
        l10n.syncStatusLocalOnly,
        l10n.syncStatusLocalOnlySubtitle,
      ),
      SyncOverallStatus.authRequired => (
        Icons.lock_outline_rounded,
        colors.accent,
        l10n.syncStatusAuthRequired,
        l10n.syncStatusAuthRequiredSubtitle,
      ),
      SyncOverallStatus.synchronizing => (
        Icons.sync_rounded,
        theme.colorScheme.primary,
        l10n.syncStatusSynchronizing,
        syncState.pendingCount > 0
            ? l10n.syncPendingCount(syncState.pendingCount)
            : null,
      ),
      SyncOverallStatus.pending => (
        syncState.isOnline
            ? Icons.cloud_upload_outlined
            : Icons.cloud_off_rounded,
        colors.accent,
        l10n.syncStatusPending,
        syncState.isOnline
            ? (syncState.pendingCount > 0
                  ? l10n.syncPendingCount(syncState.pendingCount)
                  : null)
            : l10n.syncOfflineNotice,
      ),
      SyncOverallStatus.synced => (
        Icons.cloud_done_outlined,
        colors.success,
        l10n.syncStatusSynced,
        syncState.lastSyncedAt != null
            ? l10n.syncLastSyncedAt(_formatTimestamp(syncState.lastSyncedAt!))
            : null,
      ),
      SyncOverallStatus.failed => (
        Icons.sync_problem_rounded,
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

    if (compact) {
      return TechHubCard(
        backgroundColor: colors.surfaceVariant,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (syncState.status == SyncOverallStatus.synchronizing)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(icon, size: 18, color: color),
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
                child: syncState.status == SyncOverallStatus.synchronizing
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: color,
                        ),
                      )
                    : Icon(icon, color: color, size: 20),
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
                icon: Icons.login_rounded,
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
                icon: Icons.sync_rounded,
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
