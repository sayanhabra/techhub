import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';

/// Calm, distraction-free loading card for AI Writing Lab generation.
///
/// Intentionally avoids fake progress percentages.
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

  static const Color _accentPurple = Color(0xFF7C3AED);
  static const Color _accentPink = Color(0xFFDB2777);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TechHubCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_accentPurple, _accentPink],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: Colors.white,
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
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              minHeight: 4,
              color: _accentPurple,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _SkeletonLine(widthFactor: 0.92, theme: theme),
          const SizedBox(height: AppSpacing.xs),
          _SkeletonLine(widthFactor: 0.78, theme: theme),
          const SizedBox(height: AppSpacing.xs),
          _SkeletonLine(widthFactor: 0.60, theme: theme),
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
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.widthFactor, required this.theme});

  final double widthFactor;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}
