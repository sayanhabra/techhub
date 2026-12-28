import 'package:flutter/material.dart';
import 'package:techhub_app/core/widgets/techhub_badge.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Compact semantic badge showing tool availability metadata.
class DocumentLabAvailabilityBadge extends StatelessWidget {
  const DocumentLabAvailabilityBadge({
    super.key,
    required this.availability,
  });

  final DocumentLabAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, variant) = switch (availability) {
      DocumentLabAvailability.available => (
        l10n.aiDocLabAvailableBadge,
        TechHubBadgeVariant.success,
      ),
      DocumentLabAvailability.comingSoon => (
        l10n.aiDocLabComingSoonBadge,
        TechHubBadgeVariant.info,
      ),
      DocumentLabAvailability.maintenance => (
        l10n.aiDocLabMaintenanceBadge,
        TechHubBadgeVariant.warning,
      ),
      DocumentLabAvailability.disabled => (
        l10n.aiDocLabDisabledBadge,
        TechHubBadgeVariant.error,
      ),
    };

    return Semantics(
      label: label,
      child: TechHubBadge(label: label, variant: variant),
    );
  }
}

/// Subtle Pro indicator badge for tools marked premium in the feature catalog.
class DocumentLabPremiumBadge extends StatelessWidget {
  const DocumentLabPremiumBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.aiDocLabPremiumBadge,
      child: TechHubBadge(
        label: l10n.aiDocLabPremiumBadge,
        variant: TechHubBadgeVariant.premium,
        icon: Icons.workspace_premium_rounded,
      ),
    );
  }
}
