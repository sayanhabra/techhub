import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import '../../data/writing_library.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart'
    show documentLabCreditBalanceProvider;
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../data/writing_catalog.dart';
import '../../domain/entities/writing_tool.dart';
import '../providers/writing_dashboard_provider.dart';
import '../widgets/writing_cards.dart';

class WritingDashboardScreen extends ConsumerStatefulWidget {
  const WritingDashboardScreen({super.key});
  @override
  ConsumerState<WritingDashboardScreen> createState() =>
      _WritingDashboardState();
}

class _WritingDashboardState extends ConsumerState<WritingDashboardScreen> {
  final search = TextEditingController();
  WritingCategory? category;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.techHubColors;
    final brightness = Theme.of(context).brightness;
    final accent = AppModuleColors.of(AppModule.writingLab);
    final owner = ref.watch(writingOwnerProvider);
    final recent = owner == null
        ? null
        : ref
              .watch(writingRecordsProvider(owner))
              .value
              ?.where((r) => !r.isDraft && r.ownerUserId == owner)
              .firstOrNull;
    void history() => context.push(AppRoutes.aiWritingHistory);
    final signedIn = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );
    final credits = ref.watch(documentLabCreditBalanceProvider);
    final total = credits.value?.totalAvailable;
    final balance = !signedIn
        ? l.writingLogin
        : total != null
        ? '${l.writingBalance} · $total'
        : credits.isLoading
        ? '${l.writingBalance}…'
        : l.writingOffline;
    final categories = <WritingCategory?, String>{
      null: l.writingAll,
      WritingCategory.editing: l.writingEditing,
      WritingCategory.communication: l.writingCommunication,
      WritingCategory.marketing: l.writingMarketing,
      WritingCategory.creative: l.writingCreative,
    };
    final query = search.text.trim().toLowerCase();
    final featuresAsync = ref.watch(writingDashboardProvider);
    final features = featuresAsync.value;
    final allTools = writingCatalog(
      l,
      features?.costs ?? const {},
      maxInputLength: features?.maxInput ?? 8000,
    ).map(
      (t) => features?.enabled.contains(t.id) == true
          ? t.copyWith(availability: ToolAvailability.available)
          : t,
    ).toList();
    final availableCount = allTools
        .where((t) => t.availability == ToolAvailability.available)
        .length;
    final tools = allTools
        .where(
          (t) =>
              (category == null || category == t.category) &&
              '${t.title} ${t.description}'.toLowerCase().contains(query),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.writingTitle),
        actions: [
          IconButton(
            tooltip: l.libraryTitle,
            onPressed: history,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(writingDashboardProvider);
                ref.invalidate(documentLabCreditBalanceProvider);
                try {
                  await ref.read(writingDashboardProvider.future);
                } catch (_) {
                  // Handled gracefully via AsyncValue state.
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  WritingHero(
                    balance: balance,
                    totalToolsCount: allTools.length,
                    availableToolsCount: features != null
                        ? availableCount
                        : null,
                  ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l.writingSearch,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                            onPressed: () => setState(search.clear),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    for (final entry in categories.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: category == entry.key,
                        onSelected: (_) => setState(() => category = entry.key),
                      ),
                  ],
                ),
                if (tools.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        Text(l.writingNone),
                        TextButton(
                          onPressed: () => setState(() {
                            category = null;
                            search.clear();
                          }),
                          child: Text(l.writingReset),
                        ),
                      ],
                    ),
                  ),
                if (featuresAsync.isLoading && features == null) ...[
                  const SizedBox(height: AppSpacing.md),
                  const TechHubSkeleton(
                    height: 92,
                    borderRadius: AppRadii.card,
                  ),
                ],
                for (final group in WritingCategory.values)
                  if (tools.any((t) => t.category == group))
                    WritingCategorySection(
                      title: categories[group]!,
                      tools: tools.where((t) => t.category == group).toList(),
                    ),
                const SizedBox(height: AppSpacing.sectionGap),
                Text(
                  l.writingRecent,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.card,
                    boxShadow: AppShadows.card(brightness),
                  ),
                  child: TechHubCard(
                    backgroundColor: colors.elevatedSurface,
                    borderColor: colors.border,
                    onTap: history,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: accent.iconBackground(brightness),
                            borderRadius: AppRadii.button,
                          ),
                          child: Icon(Icons.history, color: accent.primary),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            recent?.title ??
                                (signedIn ? l.writingEmpty : l.libraryLogin),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
