import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Flexible-height premium module card using centralized [AppModuleAccent] tokens.
class TechHubModuleCard extends StatelessWidget {
  const TechHubModuleCard({
    super.key,
    required this.title,
    required this.module,
    required this.onTap,
    this.subtitle,
    this.svgIcon,
    this.icon,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final AppModule module;
  final VoidCallback onTap;
  final String? svgIcon;
  final IconData? icon;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final accent = AppModuleColors.of(module);

    return Semantics(
      button: true,
      label: title,
      child: Container(
        decoration: BoxDecoration(
          color: colors.elevatedSurface,
          borderRadius: AppRadii.card,
          border: Border.all(color: colors.border),
          boxShadow: AppShadows.card(brightness),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.card,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.card,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: accent.iconBackground(brightness),
                            borderRadius: AppRadii.button,
                          ),
                          child: svgIcon != null
                              ? TechHubIcon(
                                  svgIcon!,
                                  size: 22,
                                  color: accent.primary,
                                )
                              : Icon(
                                  icon ?? Icons.apps_rounded,
                                  size: 22,
                                  color: accent.primary,
                                ),
                        ),
                        ?badge,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
