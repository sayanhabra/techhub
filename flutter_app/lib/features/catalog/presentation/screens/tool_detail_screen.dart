import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/tool_detail_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:techhub_app/features/tools/data/tool_registry.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_workspace_dispatcher.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Tool detail & local execution route (`/tools/:slug`).
///
/// Renders the local interactive workspace when [ToolRegistry] verifies an
/// approved offline/hybrid executor, or an honest unsupported state otherwise.
class ToolDetailScreen extends ConsumerWidget {
  const ToolDetailScreen({super.key, required this.slug, this.heroTag});

  final String slug;
  final String? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final toolAsync = ref.watch(toolDetailProvider(slug));
    final bootstrap = ref
        .watch(catalogBootstrapControllerProvider)
        .asData
        ?.value;
    final registry = ref.watch(toolRegistryProvider);
    final activeTool = toolAsync.asData?.value;
    final isFavorite =
        activeTool != null &&
        ref.watch(favoriteSlugsProvider).contains(activeTool.slug);

    return Scaffold(
      appBar: AppBar(
        title: Text(activeTool?.name ?? l10n.toolDetailsTitle),
        actions: [
          if (activeTool != null)
            IconButton(
              tooltip: isFavorite
                  ? l10n.removeFavorite
                  : l10n.addFavoriteTooltip,
              onPressed: () async {
                final category = bootstrap?.categoryById(activeTool.categoryId);
                final added = await ref
                    .read(favoritesControllerProvider.notifier)
                    .toggleCatalogTool(activeTool, category: category);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        added
                            ? l10n.addedToFavorites
                            : l10n.removedFromFavorites,
                      ),
                    ),
                  );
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
        child: toolAsync.when(
          loading: () =>
              Center(child: TechHubLoadingIndicator(label: l10n.loading)),
          error: (error, _) {
            final message = error is ApiException
                ? error.message
                : l10n.authNetworkError;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: TechHubEmptyState(
                  icon: Icons.cloud_off_rounded,
                  svgIcon: AppIcons.offline,
                  title: l10n.catalogLoadErrorTitle,
                  subtitle: message,
                  actionLabel: l10n.retry,
                  actionSvgIcon: AppIcons.refresh,
                  onAction: () => ref.invalidate(toolDetailProvider(slug)),
                ),
              ),
            );
          },
          data: (tool) {
            if (tool == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TechHubEmptyState(
                        icon: Icons.build_circle_outlined,
                        illustration: AppIllustrations.featureProductivity,
                        title: l10n.toolNotFoundTitle,
                        subtitle: l10n.toolNotFoundSubtitle,
                      ),
                      TechHubPrimaryButton(
                        label: l10n.backToHome,
                        svgIcon: AppIcons.home,
                        onPressed: () => context.go(AppRoutes.home),
                      ),
                    ],
                  ),
                ),
              );
            }

            final category = bootstrap?.categoryById(tool.categoryId);
            final accentColor = category != null
                ? CatalogVisualMapper.parseAccentColor(category.accentHex)
                : theme.colorScheme.primary;
            final effectiveHeroTag = heroTag ?? 'detail-tool-${tool.slug}';
            final executionLabel = CatalogVisualMapper.executionModeLabel(
              tool.executionMode,
              l10n,
            );
            final capability = registry.capabilityFor(tool);
            final workspace = ToolWorkspaceDispatcher.buildWorkspace(
              tool: tool,
              registry: registry,
            );

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: AppRadii.largeCard,
                        boxShadow: AppShadows.card(theme.brightness),
                      ),
                      child: TechHubCard(
                        backgroundColor: colors.elevatedSurface,
                        borderColor: colors.border,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Hero(
                              tag: effectiveHeroTag,
                              child: Container(
                                width: 60,
                                height: 60,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(
                                    alpha: theme.brightness == Brightness.dark
                                        ? 0.22
                                        : 0.12,
                                  ),
                                  borderRadius: AppRadii.card,
                                ),
                                child: Builder(
                                  builder: (_) {
                                    final svg =
                                        CatalogVisualMapper.svgAssetForTool(
                                          slug: tool.slug,
                                          iconName: tool.iconName,
                                        );
                                    if (svg != null) {
                                      return TechHubIcon(
                                        svg,
                                        size: 30,
                                        color: accentColor,
                                      );
                                    }
                                    return Icon(
                                      CatalogVisualMapper.iconFromName(
                                        tool.iconName,
                                      ),
                                      size: 30,
                                      color: accentColor,
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tool.name,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (tool.shortDescription.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(
                                      tool.shortDescription,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xxs,
                                    children: [
                                      if (category != null)
                                        TechHubBadge(
                                          label: category.name,
                                          variant: TechHubBadgeVariant.neutral,
                                        ),
                                      TechHubBadge(
                                        label: executionLabel,
                                        variant: tool.isOfflineCapable
                                            ? TechHubBadgeVariant.success
                                            : TechHubBadgeVariant.warning,
                                        icon: tool.isOfflineCapable
                                            ? Icons.offline_bolt_outlined
                                            : Icons.cloud_outlined,
                                      ),
                                      if (capability ==
                                              ToolCapabilityKind.local ||
                                          capability ==
                                              ToolCapabilityKind.hybrid)
                                        TechHubBadge(
                                          label: l10n.localExecutionReadyBadge,
                                          variant: TechHubBadgeVariant.success,
                                          icon: Icons.check_circle_outline,
                                        ),
                                      if (tool.isFeatured)
                                        TechHubBadge(
                                          label: l10n.featuredTagLabel,
                                          variant: TechHubBadgeVariant.info,
                                          icon: Icons.star_outline_rounded,
                                        ),
                                      if (tool.isPremium)
                                        TechHubBadge(
                                          label: l10n.premiumLabel,
                                          variant: TechHubBadgeVariant.premium,
                                          icon: Icons.workspace_premium_rounded,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (workspace != null)
                      workspace
                    else ...[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.card,
                          boxShadow: AppShadows.card(theme.brightness),
                        ),
                        child: TechHubCard(
                          backgroundColor: colors.elevatedSurface,
                          borderColor: colors.border,
                          child: Column(
                            children: [
                              _MetadataRow(
                                label: l10n.executionModeLabel,
                                value: executionLabel,
                              ),
                              const Divider(),
                              _MetadataRow(
                                label: l10n.minAppVersionLabel,
                                value: tool.minAppVersion,
                              ),
                              for (final entry in tool.configJson.entries) ...[
                                const Divider(),
                                _MetadataRow(
                                  label: entry.key,
                                  value: '${entry.value}',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TechHubCard(
                        backgroundColor: colors.surfaceVariant,
                        child: TechHubEmptyState(
                          icon: Icons.construction_rounded,
                          svgIcon: AppIcons.information,
                          illustration:
                              CatalogVisualMapper.illustrationForCategory(
                                category?.slug,
                              ),
                          title: l10n.previewNoticeTitle,
                          subtitle: l10n.previewNoticeSubtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
