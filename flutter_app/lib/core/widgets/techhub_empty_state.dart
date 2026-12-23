import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/techhub_secondary_button.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Reusable empty/error state view with icon or illustration, message, and optional action.
class TechHubEmptyState extends StatelessWidget {
  const TechHubEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.svgIcon,
    this.illustration,
    this.actionLabel,
    this.actionSvgIcon,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? svgIcon;
  final String? illustration;
  final String? actionLabel;
  final String? actionSvgIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (illustration != null)
            TechHubIllustration(illustration!, size: 72)
          else
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: svgIcon != null
                  ? TechHubIcon(
                      svgIcon!,
                      size: 28,
                      color: theme.colorScheme.primary,
                    )
                  : Icon(icon, size: 28, color: theme.colorScheme.primary),
            ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            TechHubSecondaryButton(
              label: actionLabel!,
              onPressed: onAction,
              icon: actionSvgIcon == null ? Icons.refresh_rounded : null,
              svgIcon: actionSvgIcon,
            ),
          ],
        ],
      ),
    );
  }
}
