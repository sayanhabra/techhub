import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/document_lab_dashboard_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/utils/document_lab_visuals.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_category_card.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_dashboard_skeleton.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_hero_card.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_info_sheet.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_recent_activity_card.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_tool_card.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Premium independent workspace dashboard for AI Document Lab (`/ai-document-lab`).
///
/// Phase 14.11 displays the typed 15-tool catalog across 4 categories,
/// real persisted activity (or honest empty state), existing AI credit balance,
/// and enables navigation to all implemented tools.
class AiDocumentLabDashboardScreen extends ConsumerWidget {
  const AiDocumentLabDashboardScreen({super.key});

  void _handleToolTap(
    BuildContext context,
    DocumentLabTool tool,
    AppLocalizations l10n,
  ) {
    final title = DocumentLabVisuals.resolveText(l10n, tool.titleKey);
    if (tool.canNavigate) {
      context.push(tool.routeId!);
      return;
    }

    final message = tool.availability == DocumentLabAvailability.comingSoon
        ? l10n.aiDocLabComingSoonMessage(title)
        : l10n.aiDocLabDisabledMessage(title);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(documentLabDashboardControllerProvider);
    final controller = ref.read(
      documentLabDashboardControllerProvider.notifier,
    );
    final isAuthenticated = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );
    final creditSummary = ref
        .watch(documentLabCreditBalanceProvider)
        .asData
        ?.value;
    final recentActivity = ref.watch(documentLabRecentActivityProvider);
    final premiumInfo = ref.watch(documentLabPremiumInfoProvider);

    final width = MediaQuery.sizeOf(context).width;
    final categoryColumns = width >= 840 ? 4 : 2;
    final categories = state.categories;
    final catalog = state.catalog;
    final selectedCategoryId = state.selectedCategoryId;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiDocLabTitle),
        actions: [
          if (isAuthenticated && creditSummary != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Center(
                child: Semantics(
                  label: l10n.aiDocLabCreditsLabel(
                    creditSummary.totalAvailable,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 15,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${creditSummary.totalAvailable}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: l10n.aiDocLabInfoTooltip,
            onPressed: () => showDocumentLabInfoSheet(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refresh,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: [
              if (state.isLoading && catalog == null)
                const DocumentLabDashboardSkeleton()
              else if (!state.moduleEnabled)
                TechHubCard(
                  child: TechHubEmptyState(
                    icon: Icons.visibility_off_outlined,
                    title: l10n.aiDocLabModuleDisabledTitle,
                    subtitle: l10n.aiDocLabModuleDisabledSubtitle,
                    actionLabel: l10n.retry,
                    onAction: controller.refresh,
                  ),
                )
              else ...[
                // Hero Section
                DocumentLabHeroCard(
                  totalToolsCount: catalog?.tools.length ?? 0,
                  creditsAvailable: creditSummary?.totalAvailable,
                  isAuthenticated: isAuthenticated,
                ),
                const SizedBox(height: AppSpacing.md),

                // Honest offline or refresh-error status banner
                if (state.isOfflineFallback) ...[
                  TechHubCard(
                    backgroundColor: colors.surfaceVariant,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          state.errorMessage != null
                              ? Icons.cloud_off_rounded
                              : Icons.info_outline_rounded,
                          size: 18,
                          color: state.errorMessage != null
                              ? theme.colorScheme.error
                              : theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            state.errorMessage ?? l10n.aiDocLabOfflineBanner,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: state.isRefreshing
                              ? null
                              : controller.refresh,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Quick Access Categories Grid
                if (categories.isNotEmpty) ...[
                  TechHubSectionHeader(
                    title: l10n.aiDocLabQuickAccessTitle,
                    actionLabel: selectedCategoryId != null
                        ? l10n.clearFilters
                        : null,
                    onActionTap: selectedCategoryId != null
                        ? () => controller.selectCategory(null)
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: categoryColumns,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      mainAxisExtent: width >= 840 ? 140 : 136,
                    ),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return DocumentLabCategoryCard(
                        category: cat,
                        isSelected: selectedCategoryId == cat.categoryId,
                        onTap: () => controller.selectCategory(cat.categoryId),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                ],

                // All Tools Section Header & Filter Chips
                TechHubSectionHeader(title: l10n.aiDocLabAllToolsTitle),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(l10n.aiDocLabAllCategoriesChip),
                        selected: selectedCategoryId == null,
                        onSelected: (_) => controller.selectCategory(null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      for (final cat in categories) ...[
                        ChoiceChip(
                          label: Text(
                            DocumentLabVisuals.resolveText(l10n, cat.titleKey),
                          ),
                          selected: selectedCategoryId == cat.categoryId,
                          onSelected: (_) =>
                              controller.selectCategory(cat.categoryId),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Tools grouped by category (15 planned tools)
                for (final cat in categories)
                  if (selectedCategoryId == null ||
                      selectedCategoryId == cat.categoryId) ...[
                    _CategoryToolsGroup(
                      category: cat,
                      tools: catalog?.toolsForCategory(cat.categoryId) ??
                          const [],
                      onToolTap: (tool) => _handleToolTap(context, tool, l10n),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                const SizedBox(height: AppSpacing.sm),

                // Recent Activity (strictly real persisted data or empty state)
                TechHubSectionHeader(title: l10n.aiDocLabRecentActivityTitle),
                const SizedBox(height: AppSpacing.sm),
                DocumentLabRecentActivityCard(activities: recentActivity),
                const SizedBox(height: AppSpacing.sectionGap),

                // Premium Info Section (entitlement-aware, zero hardcoded pricing)
                DocumentLabPremiumBanner(
                  isPremiumUser: premiumInfo.isPremiumUser,
                  subscriptionsEnabled: premiumInfo.subscriptionsEnabled,
                ),
              ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryToolsGroup extends StatelessWidget {
  const _CategoryToolsGroup({
    required this.category,
    required this.tools,
    required this.onToolTap,
  });

  final DocumentLabCategory category;
  final List<DocumentLabTool> tools;
  final ValueChanged<DocumentLabTool> onToolTap;

  @override
  Widget build(BuildContext context) {
    if (tools.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final accent = DocumentLabVisuals.parseAccent(
      category.accentHex,
      fallback: AppModuleColors.of(AppModule.documentLab).primary,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 840 ? 2 : 1;
        final rowCount = (tools.length / columns).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DocumentLabVisuals.resolveText(l10n, category.titleKey),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DocumentLabVisuals.resolveText(
                      l10n,
                      category.descriptionKey,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            for (var row = 0; row < rowCount; row++) ...[
              if (columns == 1)
                DocumentLabToolCard(
                  tool: tools[row],
                  accentColor: accent,
                  onTap: () => onToolTap(tools[row]),
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < columns; col++) ...[
                        if (col > 0) const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: (row * columns + col) < tools.length
                              ? DocumentLabToolCard(
                                  tool: tools[row * columns + col],
                                  accentColor: accent,
                                  onTap: () =>
                                      onToolTap(tools[row * columns + col]),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              if (row < rowCount - 1) const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}
