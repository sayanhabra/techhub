import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';
import 'package:techhub_app/core/widgets/techhub_empty_state.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_activity.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Displays genuine persisted AI Document Lab history or an honest empty state.
class DocumentLabRecentActivityCard extends StatelessWidget {
  const DocumentLabRecentActivityCard({super.key, required this.activities});

  final List<DocumentLabActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;

    if (activities.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadii.card,
          boxShadow: AppShadows.card(brightness),
        ),
        child: TechHubCard(
          backgroundColor: colors.elevatedSurface,
          borderColor: colors.border,
          child: TechHubEmptyState(
            icon: Icons.history_edu_outlined,
            title: l10n.aiDocLabEmptyActivityTitle,
            subtitle: l10n.aiDocLabEmptyActivitySubtitle,
          ),
        ),
      );
    }

    final formatter = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    );

    return DecoratedBox(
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
        child: Column(
          children: [
            for (var i = 0; i < activities.length; i++) ...[
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.surfaceVariant,
                  child: Icon(
                    Icons.description_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                title: Text(
                  activities[i].toolName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: Text(
                  activities[i].lastSummary.isNotEmpty
                      ? activities[i].lastSummary
                      : formatter.format(activities[i].lastUsedAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                trailing: Text(
                  formatter.format(activities[i].lastUsedAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
              if (i < activities.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }
}

/// Entitlement-aware Pro information card with zero hardcoded pricing.
class DocumentLabPremiumBanner extends StatelessWidget {
  const DocumentLabPremiumBanner({
    super.key,
    required this.isPremiumUser,
    required this.subscriptionsEnabled,
  });

  final bool isPremiumUser;
  final bool subscriptionsEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.accent.withValues(alpha: 0.35),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.accent.withValues(
                  alpha: brightness == Brightness.dark ? 0.22 : 0.14,
                ),
                borderRadius: AppRadii.button,
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                color: colors.accent,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.aiDocLabPremiumSectionTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    isPremiumUser
                        ? l10n.aiDocLabPremiumActiveSubtitle
                        : l10n.aiDocLabPremiumInfoSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (!subscriptionsEnabled && !isPremiumUser) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.aiDocLabPremiumUnavailableNote,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
