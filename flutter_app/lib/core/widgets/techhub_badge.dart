import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';

/// Semantic visual variants for [TechHubBadge].
enum TechHubBadgeVariant {
  neutral,
  success,
  warning,
  error,
  info,
  premium,
  module,
}

/// Compact, theme-aware status/category/premium badge.
class TechHubBadge extends StatelessWidget {
  const TechHubBadge({
    super.key,
    required this.label,
    this.variant = TechHubBadgeVariant.neutral,
    this.icon,
    this.module,
  });

  final String label;
  final TechHubBadgeVariant variant;
  final IconData? icon;
  final AppModule? module;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;

    final Color foreground = switch (variant) {
      TechHubBadgeVariant.neutral => colors.textSecondary,
      TechHubBadgeVariant.success => colors.success,
      TechHubBadgeVariant.warning => colors.warning,
      TechHubBadgeVariant.error => theme.colorScheme.error,
      TechHubBadgeVariant.info => colors.info,
      TechHubBadgeVariant.premium => colors.accent,
      TechHubBadgeVariant.module =>
        AppModuleColors.of(module ?? AppModule.utilities).primary,
    };

    final Color background = variant == TechHubBadgeVariant.neutral
        ? colors.surfaceVariant
        : foreground.withValues(alpha: brightness == Brightness.dark ? 0.2 : 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
