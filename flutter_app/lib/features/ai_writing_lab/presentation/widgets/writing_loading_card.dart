import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';

/// Calm, distraction-free loading card for AI Writing Lab generation.
///
/// Intentionally avoids fake progress percentages and respects reduced motion.
class WritingLoadingCard extends StatelessWidget {
  const WritingLoadingCard({
    super.key,
    required this.title,
    this.subtitle,
    this.onCancel,
    this.cancelLabel,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onCancel;
  final String? cancelLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final accent = AppModuleColors.of(AppModule.writingLab);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: accent.border(theme.brightness),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    gradient: accent.gradient,
                    borderRadius: AppRadii.button,
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: accent.foregroundOnGradient,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadii.chip,
              child: LinearProgressIndicator(
                minHeight: 4,
                color: accent.primary,
                backgroundColor: colors.surfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const FractionallySizedBox(
              widthFactor: 0.92,
              child: TechHubSkeleton(height: 12, borderRadius: AppRadii.chip),
            ),
            const SizedBox(height: AppSpacing.xs),
            const FractionallySizedBox(
              widthFactor: 0.78,
              child: TechHubSkeleton(height: 12, borderRadius: AppRadii.chip),
            ),
            const SizedBox(height: AppSpacing.xs),
            const FractionallySizedBox(
              widthFactor: 0.60,
              child: TechHubSkeleton(height: 12, borderRadius: AppRadii.chip),
            ),
            if (onCancel != null && cancelLabel != null) ...[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onCancel,
                  child: Text(cancelLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
