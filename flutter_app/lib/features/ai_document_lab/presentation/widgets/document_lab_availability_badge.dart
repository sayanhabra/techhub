import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Compact semantic badge showing tool availability or Pro entitlement metadata.
class DocumentLabAvailabilityBadge extends StatelessWidget {
  const DocumentLabAvailabilityBadge({
    super.key,
    required this.availability,
  });

  final DocumentLabAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    final (label, color) = switch (availability) {
      DocumentLabAvailability.available => (
        l10n.aiDocLabAvailableBadge,
        colors.success,
      ),
      DocumentLabAvailability.comingSoon => (
        l10n.aiDocLabComingSoonBadge,
        theme.colorScheme.primary,
      ),
      DocumentLabAvailability.maintenance => (
        l10n.aiDocLabMaintenanceBadge,
        colors.warning,
      ),
      DocumentLabAvailability.disabled => (
        l10n.aiDocLabDisabledBadge,
        theme.colorScheme.error,
      ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: AppRadii.chip,
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Subtle Pro indicator badge for tools marked premium in the feature catalog.
class DocumentLabPremiumBadge extends StatelessWidget {
  const DocumentLabPremiumBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = context.techHubColors.accent;

    return Semantics(
      label: l10n.aiDocLabPremiumBadge,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          borderRadius: AppRadii.chip,
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium_rounded, size: 12, color: accent),
            const SizedBox(width: 3),
            Text(
              l10n.aiDocLabPremiumBadge,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.brightness == Brightness.dark
                    ? accent
                    : AppColors.lightTextPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
