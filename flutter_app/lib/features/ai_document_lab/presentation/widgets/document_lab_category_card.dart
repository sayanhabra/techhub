import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/utils/document_lab_visuals.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Responsive quick-access card representing one AI Document Lab category.
class DocumentLabCategoryCard extends StatelessWidget {
  const DocumentLabCategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final DocumentLabCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final accent = DocumentLabVisuals.parseAccent(category.accentHex);
    final title = DocumentLabVisuals.resolveText(l10n, category.titleKey);
    final countText = l10n.aiDocLabToolsCount(category.toolCount);
    final svg = DocumentLabVisuals.svgAssetForIcon(category.iconName);

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title, $countText',
      child: AnimatedContainer(
        duration: AppDurations.resolve(context, AppDurations.fast),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withValues(alpha: brightness == Brightness.dark ? 0.2 : 0.1)
              : colors.elevatedSurface,
          borderRadius: AppRadii.card,
          border: Border.all(
            color: isSelected ? accent : colors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected ? AppShadows.none : AppShadows.card(brightness),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.card,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.card,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent.withValues(
                            alpha: brightness == Brightness.dark ? 0.22 : 0.12,
                          ),
                          borderRadius: AppRadii.button,
                        ),
                        child: svg != null
                            ? TechHubIcon(svg, size: 20, color: accent)
                            : Icon(
                                DocumentLabVisuals.iconForName(
                                  category.iconName,
                                ),
                                size: 20,
                                color: accent,
                              ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: AppRadii.chip,
                        ),
                        child: Text(
                          '${category.toolCount}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          countText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
