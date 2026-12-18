import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/demo_catalog_data.dart';
import 'package:techhub_app/features/favorites/presentation/demo_favorites_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Phase 3 tool preview route supporting deep links and Hero transitions
/// without implementing fake utility execution.
class ToolDetailPlaceholderScreen extends ConsumerWidget {
  const ToolDetailPlaceholderScreen({
    super.key,
    required this.slug,
    this.heroTag,
  });

  final String slug;
  final String? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final tool = DemoCatalogData.findBySlug(slug);

    if (tool == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.toolNotFoundTitle)),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TechHubEmptyState(
                    icon: Icons.build_circle_outlined,
                    title: l10n.toolNotFoundTitle,
                    subtitle: l10n.toolNotFoundSubtitle,
                  ),
                  TechHubPrimaryButton(
                    label: l10n.backToHome,
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final category = DemoCatalogData.categoryById(tool.categoryId);
    final isFavorite = ref.watch(demoFavoritesProvider).contains(tool.slug);
    final effectiveHeroTag = heroTag ?? 'detail-tool-${tool.slug}';

    return Scaffold(
      appBar: AppBar(
        title: Text(tool.title),
        actions: [
          IconButton(
            tooltip: isFavorite ? l10n.removeFavorite : l10n.favorites,
            onPressed: () {
              ref.read(demoFavoritesProvider.notifier).toggle(tool.slug);
            },
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? theme.colorScheme.error : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          children: [
            TechHubCard(
              child: Row(
                children: [
                  Hero(
                    tag: effectiveHeroTag,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: category.accentColor.withValues(alpha: 0.14),
                        borderRadius: AppRadii.card,
                      ),
                      child: Icon(
                        tool.icon,
                        size: 30,
                        color: category.accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tool.title, style: theme.textTheme.titleLarge),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${category.localizedTitle(l10n)} • ${tool.isOfflineCapable ? l10n.offlineReady : l10n.onlineRequired}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubCard(
              child: Text(
                tool.subtitle,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubCard(
              backgroundColor: colors.surfaceVariant,
              child: TechHubEmptyState(
                icon: Icons.construction_rounded,
                title: l10n.previewNoticeTitle,
                subtitle: l10n.previewNoticeSubtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
