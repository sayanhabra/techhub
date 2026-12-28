import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/utils/document_lab_visuals.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_availability_badge.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Reusable card representing an individual AI Document Lab tool.
///
/// Clearly communicates availability and Pro status without enabling
/// navigation to unimplemented workflows.
class DocumentLabToolCard extends StatelessWidget {
  const DocumentLabToolCard({
    super.key,
    required this.tool,
    required this.accentColor,
    required this.onTap,
  });

  final DocumentLabTool tool;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final title = DocumentLabVisuals.resolveText(l10n, tool.titleKey);
    final description = DocumentLabVisuals.resolveText(
      l10n,
      tool.descriptionKey,
    );
    final svg = DocumentLabVisuals.svgAssetForIcon(tool.iconName);
    final isInteractive = tool.canNavigate;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        onTap: onTap,
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        semanticLabel: '$title. $description',
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentColor.withValues(
                  alpha: isInteractive
                      ? (brightness == Brightness.dark ? 0.22 : 0.12)
                      : 0.08,
                ),
                borderRadius: AppRadii.button,
              ),
              child: svg != null
                  ? TechHubIcon(
                      svg,
                      size: 22,
                      color: isInteractive
                          ? accentColor
                          : accentColor.withValues(alpha: 0.72),
                    )
                  : Icon(
                      DocumentLabVisuals.iconForName(tool.iconName),
                      size: 22,
                      color: isInteractive
                          ? accentColor
                          : accentColor.withValues(alpha: 0.72),
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DocumentLabAvailabilityBadge(
                        availability: tool.availability,
                      ),
                      if (tool.isPremium) const DocumentLabPremiumBadge(),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Icon(
                isInteractive
                    ? Icons.chevron_right_rounded
                    : Icons.schedule_rounded,
                size: 18,
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
