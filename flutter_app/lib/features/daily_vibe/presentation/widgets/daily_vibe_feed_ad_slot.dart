import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_entitlement_provider.dart';

/// Non-intrusive, feed-only ad slot gated by existing `ads_enabled` remote
/// flag and suppressed automatically for `isPremium` users.
///
/// Never rendered inside the Quote Designer, export flow, or share controls.
/// No production ad unit IDs are included.
class DailyVibeFeedAdSlot extends ConsumerWidget {
  const DailyVibeFeedAdSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlement = ref.watch(dailyVibeEntitlementProvider);
    if (!entitlement.shouldShowFeedAds) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = context.techHubColors;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: AppRadii.input,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: colors.textSecondary),
            ),
            child: Text(
              'AD',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Development ad slot placeholder — no ad SDK or production IDs configured.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
