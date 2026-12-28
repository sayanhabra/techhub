import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_gradients.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';

/// Responsive gradient hero surface backed by [AppGradients] and [AppShadows].
class TechHubHeroCard extends StatelessWidget {
  const TechHubHeroCard({
    super.key,
    required this.title,
    this.subtitle,
    this.gradient = AppGradients.brandPrimary,
    this.leading,
    this.badge,
    this.action,
  });

  final String title;
  final String? subtitle;
  final LinearGradient gradient;
  final Widget? leading;
  final Widget? badge;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = gradient.colors.first;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: AppRadii.hero,
        boxShadow: AppShadows.heroGlow(accent, theme.brightness),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium!.copyWith(color: Colors.white),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null || badge != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  leading ?? const SizedBox.shrink(),
                  ?badge,
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
