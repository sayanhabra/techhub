import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/key_points_entities.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Shared visual helper providing distinct icons and semantic colors per mode.
abstract final class KeyPointsModeVisuals {
  static IconData iconFor(ExtractionMode mode) => switch (mode) {
    ExtractionMode.keyPoints => Icons.checklist_rounded,
    ExtractionMode.factsAndFigures => Icons.analytics_outlined,
    ExtractionMode.datesAndDeadlines => Icons.event_outlined,
    ExtractionMode.actionItems => Icons.task_alt_rounded,
    ExtractionMode.namesAndEntities => Icons.badge_outlined,
    ExtractionMode.decisionsAndConclusions => Icons.gavel_rounded,
    ExtractionMode.risksAndConcerns => Icons.warning_amber_rounded,
    ExtractionMode.custom => Icons.tune_rounded,
  };

  static Color accentFor(ExtractionMode mode, ColorScheme scheme) =>
      switch (mode) {
        ExtractionMode.datesAndDeadlines => const Color(0xFFD97706),
        ExtractionMode.actionItems => const Color(0xFF0D9488),
        ExtractionMode.risksAndConcerns => scheme.error,
        ExtractionMode.decisionsAndConclusions => const Color(0xFF4F46E5),
        ExtractionMode.factsAndFigures => const Color(0xFF2563EB),
        ExtractionMode.namesAndEntities => const Color(0xFF7C3AED),
        _ => AppColors.primary,
      };

  static String labelFor(AppLocalizations l10n, ExtractionMode mode) =>
      switch (mode) {
        ExtractionMode.keyPoints => l10n.aiKeyPtsModeKeyPoints,
        ExtractionMode.factsAndFigures => l10n.aiKeyPtsModeFacts,
        ExtractionMode.datesAndDeadlines => l10n.aiKeyPtsModeDates,
        ExtractionMode.actionItems => l10n.aiKeyPtsModeActions,
        ExtractionMode.namesAndEntities => l10n.aiKeyPtsModeEntities,
        ExtractionMode.decisionsAndConclusions => l10n.aiKeyPtsModeDecisions,
        ExtractionMode.risksAndConcerns => l10n.aiKeyPtsModeRisks,
        ExtractionMode.custom => l10n.aiKeyPtsModeCustom,
      };
}

/// Compact multi-select chip wrap for choosing one or more extraction modes.
class KeyPointsModeSelector extends StatelessWidget {
  const KeyPointsModeSelector({
    required this.selectedModes,
    required this.onToggle,
    super.key,
  });

  final Set<ExtractionMode> selectedModes;
  final ValueChanged<ExtractionMode> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: ExtractionMode.values
          .map((mode) {
            final selected = selectedModes.contains(mode);
            final accent = KeyPointsModeVisuals.accentFor(mode, colorScheme);
            return FilterChip(
              selected: selected,
              onSelected: (_) => onToggle(mode),
              avatar: Icon(
                KeyPointsModeVisuals.iconFor(mode),
                size: 16,
                color: selected ? accent : colorScheme.onSurfaceVariant,
              ),
              label: Text(KeyPointsModeVisuals.labelFor(l10n, mode)),
              selectedColor: accent.withValues(alpha: 0.14),
              checkmarkColor: accent,
              side: BorderSide(
                color: selected ? accent : colorScheme.outlineVariant,
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

/// Expandable structured category card for extraction results.
class ExtractedCategorySectionCard extends StatelessWidget {
  const ExtractedCategorySectionCard({
    required this.category,
    super.key,
  });

  final ExtractedCategoryGroup category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.techHubColors;
    final accent = KeyPointsModeVisuals.accentFor(category.mode, colorScheme);
    final title = KeyPointsModeVisuals.labelFor(l10n, category.mode);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.elevatedSurface,
        borderRadius: AppRadii.card,
        border: Border.all(color: colors.border),
        boxShadow: AppShadows.card(theme.brightness),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
          initiallyExpanded: !category.isEmpty,
          leading: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(
              KeyPointsModeVisuals.iconFor(category.mode),
              size: 18,
              color: accent,
            ),
          ),
          title: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            category.isEmpty
                ? l10n.aiKeyPtsEmptyCategory
                : '${category.items.length}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: category.isEmpty
                  ? colorScheme.onSurfaceVariant
                  : accent,
              fontWeight: FontWeight.w600,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          children: [
            if (category.isEmpty || category.items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        category.notes ?? l10n.aiKeyPtsNoItemsFound,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              if (category.notes != null && category.notes!.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    category.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              ...category.items.map(
                (item) => _ExtractedItemTile(
                  item: item,
                  accent: accent,
                ),
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}

class _ExtractedItemTile extends StatelessWidget {
  const _ExtractedItemTile({
    required this.item,
    required this.accent,
  });

  final ExtractedPointItem item;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SelectableText(
                  item.text,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.aiKeyPtsCopyItem,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.toCopyText()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.aiKeyPtsItemCopied),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                icon: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (item.dateValue != null ||
              item.owner != null ||
              item.label != null ||
              item.isInferred ||
              item.confidence == ExtractionConfidence.uncertain ||
              (item.sourceRef != null && item.sourceRef!.label.isNotEmpty)) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (item.label != null && item.label!.isNotEmpty)
                  _MetaPill(
                    text: item.label!,
                    color: accent,
                  ),
                if (item.dateValue != null && item.dateValue!.isNotEmpty)
                  _MetaPill(
                    text: item.dateValue!,
                    color: const Color(0xFFD97706),
                    icon: Icons.event_outlined,
                  ),
                if (item.owner != null && item.owner!.isNotEmpty)
                  _MetaPill(
                    text: item.owner!,
                    color: const Color(0xFF0D9488),
                    icon: Icons.person_outline_rounded,
                  ),
                if (item.isInferred)
                  _MetaPill(
                    text: l10n.aiKeyPtsInferredBadge,
                    color: colorScheme.tertiary,
                  ),
                if (item.confidence == ExtractionConfidence.uncertain)
                  _MetaPill(
                    text: l10n.aiKeyPtsUncertainBadge,
                    color: colorScheme.secondary,
                  ),
                if (item.sourceRef != null && item.sourceRef!.label.isNotEmpty)
                  _MetaPill(
                    text: item.sourceRef!.label,
                    color: colorScheme.onSurfaceVariant,
                    icon: Icons.description_outlined,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.text,
    required this.color,
    this.icon,
  });

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: AppRadii.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
