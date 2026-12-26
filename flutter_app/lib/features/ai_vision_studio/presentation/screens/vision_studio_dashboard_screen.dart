import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart'
    show documentLabCreditBalanceProvider;
import 'package:techhub_app/features/ai_vision_studio/data/vision_catalog.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/entities/vision_tool.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/providers/vision_history_providers.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/providers/vision_studio_providers.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_color_palette_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_social_crop_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_tool_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/services/vision_studio_local_bridge.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_studio_cards.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Independent dashboard for AI Vision Studio (`/ai-vision-studio`).
///
/// Phase 16.1 displays all 20 planned tools across 5 categories as
/// coming-soon placeholders, reuses the existing credit wallet, and shows
/// an honest empty state for Recently Used.
class VisionStudioDashboardScreen extends ConsumerStatefulWidget {
  const VisionStudioDashboardScreen({super.key});

  @override
  ConsumerState<VisionStudioDashboardScreen> createState() =>
      _VisionStudioDashboardScreenState();
}

class _VisionStudioDashboardScreenState
    extends ConsumerState<VisionStudioDashboardScreen> {
  final TextEditingController _search = TextEditingController();
  VisionCategory? _selectedCategory;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openTool(BuildContext context, VisionTool tool) {
    final l10n = AppLocalizations.of(context);
    switch (tool.id) {
      case 'color_palette_extractor':
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const VisionColorPaletteScreen(),
          ),
        );
      case 'social_crop_advisor':
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const VisionSocialCropScreen(),
          ),
        );
      case 'background_remover':
        context.push(
          AppRoutes.toolDetailPath(
            VisionStudioLocalBridge.backgroundRemoverSlug,
          ),
        );
      case 'product_photo_enhancer':
      case 'lighting_fixer':
        context.push(
          AppRoutes.toolDetailPath(VisionStudioLocalBridge.imageEditorSlug),
        );
      case 'portrait_retoucher':
      case 'style_transfer':
      case 'image_upscaler':
        _showComingSoon(context, '${tool.title} · ${l10n.visionComingSoon}');
      default:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VisionToolScreen(tool: tool),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAuthenticated = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );
    final creditAsync = ref.watch(documentLabCreditBalanceProvider);
    final totalCredits = creditAsync.value?.totalAvailable;
    final creditLabel = !isAuthenticated
        ? l10n.visionCreditsSignIn
        : totalCredits != null
        ? '${l10n.visionCreditsLabel} · $totalCredits'
        : creditAsync.isLoading
        ? '${l10n.visionCreditsLabel}…'
        : l10n.visionCreditsOffline;

    final historyItems = ref.watch(visionHistoryControllerProvider);
    final favoriteCount = historyItems.where((e) => e.isFavorite).length;
    final remoteCatalog = ref.watch(visionRemoteCatalogProvider).value;
    final allTools = visionCatalog(
      l10n,
      serverCredits: remoteCatalog?.creditsByToolId ?? const {},
      enabledToolIds: remoteCatalog?.enabledToolIds ?? const {},
    );
    final featuredTools = allTools.where((t) => t.featured).toList();
    final query = _search.text.trim().toLowerCase();
    final filteredTools = allTools
        .where(
          (t) =>
              (_selectedCategory == null || t.category == _selectedCategory) &&
              '${t.title} ${t.description}'.toLowerCase().contains(query),
        )
        .toList();

    final width = MediaQuery.sizeOf(context).width;
    final categoryColumns = width >= 840 ? 5 : 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.visionTitle),
        actions: [
          IconButton(
            tooltip: l10n.visionFavoritesTitle,
            onPressed: () => context.push(AppRoutes.aiVisionFavorites),
            icon: const Icon(Icons.star_outline_rounded),
          ),
          IconButton(
            tooltip: l10n.visionHistoryTitle,
            onPressed: () => context.push(AppRoutes.aiVisionHistory),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(visionRemoteCatalogProvider);
            ref.invalidate(documentLabCreditBalanceProvider);
            try {
              await ref.read(visionRemoteCatalogProvider.future);
            } catch (_) {
              // Keeps local placeholder catalog visible offline.
            }
          },
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  VisionStudioHero(
                    creditLabel: creditLabel,
                    onSelectImage: () => _openTool(context, featuredTools.first),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Quick generation shortcuts (derived from real catalog tools)
                  if (featuredTools.isNotEmpty) ...[
                    TechHubSectionHeader(title: l10n.visionShortcutsTitle),
                    const SizedBox(height: AppSpacing.xs),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tool in featuredTools)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.xs,
                              ),
                              child: ActionChip(
                                avatar: Icon(tool.icon, size: 18),
                                label: Text(tool.title),
                                onPressed: () => _openTool(context, tool),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Search bar
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.visionSearchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () => setState(_search.clear),
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Category filter chips
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.visionAllCategories),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      for (final cat in VisionCategory.values)
                        ChoiceChip(
                          label: Text(visionCategoryLabel(l10n, cat)),
                          selected: _selectedCategory == cat,
                          onSelected: (_) => setState(
                            () => _selectedCategory = _selectedCategory == cat
                                ? null
                                : cat,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Category cards
                  TechHubSectionHeader(title: l10n.visionCategoriesTitle),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: VisionCategory.values.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: categoryColumns,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      mainAxisExtent: 108,
                    ),
                    itemBuilder: (context, index) {
                      final cat = VisionCategory.values[index];
                      final count = allTools
                          .where((t) => t.category == cat)
                          .length;
                      return VisionCategoryCard(
                        category: cat,
                        count: count,
                        isSelected: _selectedCategory == cat,
                        onTap: () => setState(
                          () => _selectedCategory = _selectedCategory == cat
                              ? null
                              : cat,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Featured tools
                  if (query.isEmpty && _selectedCategory == null) ...[
                    TechHubSectionHeader(title: l10n.visionFeaturedTitle),
                    const SizedBox(height: AppSpacing.sm),
                    _ToolsWrap(
                      tools: featuredTools,
                      onToolTap: (tool) => _openTool(context, tool),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // All filtered tools
                  TechHubSectionHeader(title: l10n.visionAllToolsTitle),
                  const SizedBox(height: AppSpacing.sm),
                  if (filteredTools.isEmpty)
                    TechHubCard(
                      child: Column(
                        children: [
                          Text(l10n.visionNoResults),
                          TextButton(
                            onPressed: () => setState(() {
                              _selectedCategory = null;
                              _search.clear();
                            }),
                            child: Text(l10n.visionResetFilters),
                          ),
                        ],
                      ),
                    )
                  else
                    _ToolsWrap(
                      tools: filteredTools,
                      onToolTap: (tool) => _openTool(context, tool),
                    ),
                  const SizedBox(height: AppSpacing.lg),

                  // Recently used, History & Favorites (real local data only)
                  TechHubSectionHeader(title: l10n.visionRecentTitle),
                  const SizedBox(height: AppSpacing.sm),
                  if (historyItems.isEmpty)
                    TechHubCard(
                      child: Row(
                        children: [
                          const Icon(Icons.history_outlined),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text(l10n.visionRecentEmpty)),
                        ],
                      ),
                    )
                  else
                    TechHubCard(
                      onTap: () => context.push(AppRoutes.aiVisionHistory),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final recent in historyItems.take(3))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.history_rounded, size: 18),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      recent.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stacked = constraints.maxWidth < 520;
                      final historyCard = TechHubCard(
                        onTap: () => context.push(AppRoutes.aiVisionHistory),
                        child: Row(
                          children: [
                            const Icon(Icons.folder_outlined),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.visionHistoryTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    historyItems.isEmpty
                                        ? l10n.visionHistoryEmpty
                                        : '${historyItems.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                      final favoritesCard = TechHubCard(
                        onTap: () => context.push(AppRoutes.aiVisionFavorites),
                        child: Row(
                          children: [
                            const Icon(Icons.star_outline_rounded),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.visionFavoritesTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    favoriteCount == 0
                                        ? l10n.visionFavoritesEmpty
                                        : '$favoriteCount',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                      if (stacked) {
                        return Column(
                          children: [
                            historyCard,
                            const SizedBox(height: AppSpacing.sm),
                            favoritesCard,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: historyCard),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: favoritesCard),
                        ],
                      );
                    },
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

class _ToolsWrap extends StatelessWidget {
  const _ToolsWrap({required this.tools, required this.onToolTap});

  final List<VisionTool> tools;
  final ValueChanged<VisionTool> onToolTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 310).floor().clamp(1, 3);
        final width =
            (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final tool in tools)
              SizedBox(
                width: width,
                child: VisionToolCard(
                  tool: tool,
                  onTap: () => onToolTap(tool),
                ),
              ),
          ],
        );
      },
    );
  }
}
