import 'plan_view.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show guestOwnerUserId;
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'labels.dart';
import 'providers.dart';
import 'workspace.dart';

class ProductivityEntryCard extends StatelessWidget {
  const ProductivityEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.techHubColors;
    final brightness = Theme.of(context).brightness;
    final accent = AppModuleColors.of(AppModule.productivityLab);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        onTap: () => context.push(AppRoutes.aiProductivityLab),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.iconBackground(brightness),
                borderRadius: AppRadii.button,
              ),
              child: Icon(
                Icons.dashboard_customize_outlined,
                color: accent.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.productivityTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l.productivityIntro,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.textMuted),
          ],
        ),
      ),
    );
  }
}

class ProductivityDashboard extends ConsumerStatefulWidget {
  const ProductivityDashboard({super.key});
  @override
  ConsumerState<ProductivityDashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<ProductivityDashboard> {
  ProductivityCategory? category;
  String query = '';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void clearFilters() {
    search.clear();
    setState(() {
      query = '';
      category = null;
      favoritesOnly = false;
    });
  }

  bool favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner = ref.watch(productivityOwnerProvider);
    final pinned = favoritesOnly
        ? ref.watch(productivityFavoritesProvider)
        : const <String>{};
    final remote = ref.watch(productivityCatalogProvider);
    final catalog = remote.asData?.value ?? ProductivityCatalog.offline;
    final filtered = catalog.tools.where((c) {
      final tool = c.tool;
      return (!favoritesOnly || pinned.contains(tool.id)) &&
          (category == null || tool.category == category) &&
          '${l.toolLabel(tool)} ${l.toolDescription(tool)} ${l.categoryLabel(tool.category)} ${tool.id.replaceAll('_', ' ')}'
              .toLowerCase()
              .contains(query);
    }).toList();
    void refresh() {
      ref.invalidate(productivityCatalogProvider);
      if (owner != guestOwnerUserId) {
        ref.invalidate(productivityBalanceProvider(owner));
        ref.invalidate(productivityRecentProvider(owner));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.productivityTitle),
        actions: [
          IconButton(
            onPressed: refresh,
            tooltip: l.labUiRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              key: const PageStorageKey("productivity-dashboard"),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
              children: [
                _HeroPanel(owner),
                const SizedBox(height: 20),
                TextField(
                  controller: search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) =>
                      setState(() => query = v.trim().toLowerCase()),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: l.searchToolsHint,
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l.labUiClear,
                            onPressed: clearFilters,
                            icon: const Icon(Icons.close),
                          ),
                    border: OutlineInputBorder(borderRadius: AppRadii.input),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilterChip(
                      label: Text(l.favorites),
                      avatar: const Icon(Icons.star_outline, size: 18),
                      selected: favoritesOnly,
                      onSelected: (v) => setState(() => favoritesOnly = v),
                    ),
                    ChoiceChip(
                      label: Text(l.allCategories),
                      selected: category == null,
                      onSelected: (_) => setState(() => category = null),
                    ),
                    for (final c in ProductivityCategory.values)
                      ChoiceChip(
                        label: Text(l.categoryLabel(c)),
                        selected: category == c,
                        onSelected: (v) =>
                            setState(() => category = v ? c : null),
                      ),
                  ],
                ),
                if (remote.isLoading) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const TechHubSkeleton(
                    height: 88,
                    borderRadius: AppRadii.card,
                  ),
                ],
                if (remote.hasError)
                  _Retry(
                    l.productivityOffline,
                    () => ref.invalidate(productivityCatalogProvider),
                  ),
                if (query.isEmpty && category == null && !favoritesOnly) ...[
                  if (owner != guestOwnerUserId)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: TechHubCard(child: RecentSavedPlans(owner)),
                    ),
                  if (owner != guestOwnerUserId) _Recent(owner),
                ],
                if (query.isNotEmpty || category != null || favoritesOnly)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: clearFilters,
                      icon: const Icon(Icons.filter_alt_off_outlined),
                      label: Text(l.labUiClear),
                    ),
                  ),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        favoritesOnly && pinned.isEmpty
                            ? l.favoritesEmptyTitle
                            : l.noResultsTitle,
                      ),
                    ),
                  ),
                for (final c in ProductivityCategory.values)
                  if (filtered.any((item) => item.tool.category == c)) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 12),
                      child: Semantics(
                        header: true,
                        child: Text(
                          l.categoryLabel(c),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppModuleColors.of(
                              AppModule.productivityLab,
                            ).primary,
                          ),
                        ),
                      ),
                    ),
                    _ToolGrid(
                      filtered
                          .where((item) => item.tool.category == c)
                          .toList(),
                      loading: remote.isLoading,
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends ConsumerWidget {
  const _HeroPanel(this.owner);
  final String owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.productivityLab);
    final l = AppLocalizations.of(context);
    final balance = owner == guestOwnerUserId
        ? null
        : ref.watch(productivityBalanceProvider(owner));
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadii.hero,
        gradient: accent.gradient,
        boxShadow: AppShadows.heroGlow(accent.primary, theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: AppRadii.button,
            ),
            child: Icon(
              Icons.dashboard_customize_outlined,
              size: 28,
              color: accent.foregroundOnGradient,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l.productivityIntro,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: accent.foregroundOnGradient,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.planInfo,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: accent.foregroundOnGradient.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: AppRadii.button,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
              ),
            ),
            child:
                balance?.when(
                  data: (n) => Text(
                    '${l.visionCreditsLabel} · $n',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: accent.foregroundOnGradient,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  loading: () => SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      semanticsLabel: l.visionCreditsLabel,
                      strokeWidth: 2,
                      color: accent.foregroundOnGradient,
                    ),
                  ),
                  error: (_, _) => Text(
                    l.visionCreditsOffline,
                    style: TextStyle(color: accent.foregroundOnGradient),
                  ),
                ) ??
                Text(
                  l.visionCreditsSignIn,
                  style: TextStyle(color: accent.foregroundOnGradient),
                ),
          ),
        ],
      ),
    );
  }
}

class _ToolGrid extends StatelessWidget {
  const _ToolGrid(this.items, {required this.loading});
  final bool loading;
  final List<ToolConfig> items;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final accent = AppModuleColors.of(AppModule.productivityLab);
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final count = (box.maxWidth / (290 * scale.clamp(1, 2))).floor().clamp(
          1,
          3,
        );
        final width = (box.maxWidth - 12 * (count - 1)) / count;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.card,
                    boxShadow: AppShadows.card(brightness),
                  ),
                  child: TechHubCard(
                    backgroundColor: colors.elevatedSurface,
                    borderColor: colors.border,
                    onTap: () => context.push(
                      AppRoutes.productivityToolPath(item.tool.id),
                    ),
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: accent.iconBackground(brightness),
                                borderRadius: AppRadii.button,
                              ),
                              child: Icon(
                                item.tool.icon,
                                color: accent.primary,
                                size: 22,
                              ),
                            ),
                            const Spacer(),
                            FavoriteButton(item.tool),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l.toolLabel(item.tool),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.toolDescription(item.tool),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TechHubBadge(
                          label: loading
                              ? l.loading
                              : item.available &&
                                    item.credits != null &&
                                    implementedWorkspaces.contains(item.tool)
                              ? '${l.visionEstimateLabel} · ${item.credits}'
                              : implementedWorkspaces.contains(item.tool)
                              ? l.planUnavailable
                              : l.visionComingSoon,
                          variant:
                              !loading &&
                                  item.available &&
                                  implementedWorkspaces.contains(item.tool)
                              ? TechHubBadgeVariant.module
                              : TechHubBadgeVariant.neutral,
                          module: AppModule.productivityLab,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Recent extends ConsumerWidget {
  const _Recent(this.owner);
  final String owner;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = productivityRecentProvider(owner);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ExpansionTile(
        title: Text(l.productivityRecent),
        leading: const Icon(Icons.history),
        children: [
          ref
              .watch(provider)
              .when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) =>
                    _Retry(l.productivityError, () => ref.invalidate(provider)),
                data: (rows) => rows.isEmpty
                    ? Text(l.productivityEmpty)
                    : Column(
                        children: [
                          for (final row in rows)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(row.tool.icon),
                              title: Text(l.toolLabel(row.tool)),
                              subtitle: Text(
                                MaterialLocalizations.of(
                                  context,
                                ).formatMediumDate(row.createdAt),
                              ),
                              onTap: () => context.push(
                                AppRoutes.productivityToolPath(row.tool.id),
                              ),
                            ),
                        ],
                      ),
              ),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry(this.message, this.retry);
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(message),
      TextButton(
        onPressed: retry,
        child: Text(AppLocalizations.of(context).retry),
      ),
    ],
  );
}
