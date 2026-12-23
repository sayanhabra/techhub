import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/presentation/controllers/guides_controller.dart';
import 'package:techhub_app/features/guides/presentation/widgets/guide_visuals.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Step-by-step plain-text Recovery Guide reader (`/guides/:slug`) supporting
/// offline cache display, multilingual fallback badge, prerequisites, warnings,
/// related guides, bookmarks, share, disclaimer, and step progress.
class GuideDetailScreen extends ConsumerWidget {
  const GuideDetailScreen({super.key, required this.slug});

  final String slug;

  String _formatDate(DateTime utcTime) {
    final local = utcTime.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }

  String _buildShareText(GuideEntity guide) {
    final buffer = StringBuffer()
      ..writeln(guide.title)
      ..writeln()
      ..writeln(guide.summary)
      ..writeln()
      ..writeln(guide.disclaimer)
      ..writeln();
    for (final step in guide.steps) {
      buffer.writeln('${step.stepNumber}. ${step.title}');
      buffer.writeln('   ${step.instruction}');
    }
    return buffer.toString().trim();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final detailAsync = ref.watch(guideDetailProvider(slug));
    final bookmarkedSlugs =
        ref.watch(bookmarkedGuideSlugsProvider).asData?.value ??
        const <String>{};
    final completedSteps =
        ref.watch(guideCompletedStepsProvider(slug)).asData?.value ??
        const <int>{};

    final activeGuide = detailAsync.asData?.value?.guide;
    final isBookmarked =
        activeGuide != null && bookmarkedSlugs.contains(activeGuide.slug);

    return Scaffold(
      appBar: AppBar(
        title: Text(activeGuide?.title ?? l10n.guidesTitle),
        actions: [
          if (activeGuide != null) ...[
            IconButton(
              tooltip: isBookmarked
                  ? l10n.guideBookmarkRemove
                  : l10n.guideBookmarkAdd,
              onPressed: () async {
                final added = await ref
                    .read(guidesRepositoryProvider)
                    .toggleBookmark(activeGuide);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        added
                            ? l10n.guideBookmarkedNotice
                            : l10n.guideUnbookmarkedNotice,
                      ),
                    ),
                  );
              },
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? theme.colorScheme.primary : null,
              ),
            ),
            IconButton(
              tooltip: l10n.shareAction,
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  text: _buildShareText(activeGuide),
                  subject: activeGuide.title,
                ),
              ),
              icon: const TechHubIcon(AppIcons.share),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: detailAsync.when(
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
                  onAction: () => ref.invalidate(guideDetailProvider(slug)),
                ),
              ),
            );
          },
          data: (result) {
            if (result == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TechHubEmptyState(
                          icon: Icons.menu_book_outlined,
                          illustration: AppIllustrations.featureRecovery,
                          title: l10n.guideNotFoundTitle,
                          subtitle: l10n.guideNotFoundSubtitle,
                        ),
                        TechHubPrimaryButton(
                          label: l10n.openGuidesAction,
                          svgIcon: AppIcons.backupRestore,
                          onPressed: () => context.go(AppRoutes.guides),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final guide = result.guide;
            final accent = GuideVisuals.platformColor(guide.platform);
            final totalSteps = guide.steps.length;
            final completedCount = guide.steps
                .where((s) => completedSteps.contains(s.stepNumber))
                .length;
            final progress = totalSteps == 0
                ? 0.0
                : completedCount / totalSteps;
            final showFallbackNote =
                guide.isFallbackLanguage ||
                (Localizations.localeOf(context).languageCode !=
                    guide.actualLanguage);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  children: [
                    TechHubCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Hero(
                                tag: 'guide-${guide.slug}',
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: AppRadii.card,
                                  ),
                                  child: Builder(
                                    builder: (_) {
                                      final svg = GuideVisuals.platformSvgAsset(
                                        guide.platform,
                                      );
                                      if (svg != null) {
                                        return TechHubIcon(
                                          svg,
                                          size: 28,
                                          color: accent,
                                        );
                                      }
                                      return Icon(
                                        GuideVisuals.platformIcon(
                                          guide.platform,
                                        ),
                                        size: 28,
                                        color: accent,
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
                                      guide.title,
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(
                                      guide.summary,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            children: [
                              Chip(
                                label: Text(
                                  guide.categoryName.isNotEmpty
                                      ? guide.categoryName
                                      : GuideVisuals.platformLabel(
                                          guide.platform,
                                          l10n,
                                        ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  GuideVisuals.difficultyLabel(
                                    guide.difficulty,
                                    l10n,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  l10n.guideReadTime(
                                    guide.estimatedReadMinutes,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  l10n.androidSdkRequirement(
                                    guide.androidMinSdk,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  '${l10n.updatedLabel}: ${_formatDate(guide.updatedAt)}',
                                ),
                              ),
                              if (result.isFromCache)
                                Chip(
                                  avatar: TechHubIcon(
                                    AppIcons.offline,
                                    size: 16,
                                    color: colors.success,
                                  ),
                                  label: Text(l10n.guideOfflineCopyBadge),
                                ),
                            ],
                          ),
                          if (showFallbackNote) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.guideFallbackLanguageBadge(
                                GuideVisuals.languageDisplayName(
                                  guide.actualLanguage,
                                  l10n,
                                ),
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.accent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.guideServerContentNote,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Honest Educational Disclaimer
                    TechHubCard(
                      backgroundColor: colors.accent.withValues(alpha: 0.10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TechHubIcon(
                            AppIcons.information,
                            color: colors.accent,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.guideDisclaimerTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colors.accent,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  guide.disclaimer,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (guide.prerequisites.isNotEmpty) ...[
                      _BulletSectionCard(
                        icon: Icons.checklist_rtl_rounded,
                        svgIcon: AppIcons.todoList,
                        color: theme.colorScheme.primary,
                        title: l10n.guidePrerequisitesTitle,
                        items: guide.prerequisites,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    if (guide.warnings.isNotEmpty) ...[
                      _BulletSectionCard(
                        icon: Icons.warning_amber_rounded,
                        svgIcon: AppIcons.warning,
                        color: theme.colorScheme.error,
                        title: l10n.guideWarningsTitle,
                        items: guide.warnings,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Step Progress Indicator
                    if (totalSteps > 0) ...[
                      TechHubCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.guideProgressLabel(
                                completedCount,
                                totalSteps,
                              ),
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            LinearProgressIndicator(value: progress),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Safe Plain-Text Steps
                    for (var i = 0; i < guide.steps.length; i++) ...[
                      _GuideStepCard(
                        step: guide.steps[i],
                        isCompleted: completedSteps.contains(
                          guide.steps[i].stepNumber,
                        ),
                        onToggle: () => ref
                            .read(guidesRepositoryProvider)
                            .toggleStepCompleted(
                              guide.slug,
                              guide.steps[i].stepNumber,
                            ),
                      ),
                      if (i < guide.steps.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],

                    if (guide.relatedSlugs.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      TechHubSectionHeader(title: l10n.guideRelatedTitle),
                      const SizedBox(height: AppSpacing.xs),
                      TechHubCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < guide.relatedSlugs.length;
                              i++
                            ) ...[
                              ListTile(
                                leading: const TechHubIcon(
                                  AppIcons.backupRestore,
                                  size: 20,
                                ),
                                title: Text(guide.relatedSlugs[i]),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                ),
                                onTap: () => context.push(
                                  AppRoutes.guideDetailPath(
                                    guide.relatedSlugs[i],
                                  ),
                                ),
                              ),
                              if (i < guide.relatedSlugs.length - 1)
                                const Divider(),
                            ],
                          ],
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

class _BulletSectionCard extends StatelessWidget {
  const _BulletSectionCard({
    required this.icon,
    this.svgIcon,
    required this.color,
    required this.title,
    required this.items,
  });

  final IconData icon;
  final String? svgIcon;
  final Color color;
  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (svgIcon != null)
                TechHubIcon(svgIcon!, size: 18, color: color)
              else
                Icon(icon, size: 18, color: color),
              const SizedBox(width: AppSpacing.xs),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: theme.textTheme.bodySmall),
                Expanded(child: Text(item, style: theme.textTheme.bodySmall)),
              ],
            ),
            const SizedBox(height: 2),
          ],
        ],
      ),
    );
  }
}

class _GuideStepCard extends StatelessWidget {
  const _GuideStepCard({
    required this.step,
    required this.isCompleted,
    required this.onToggle,
  });

  final GuideStepEntity step;
  final bool isCompleted;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      onTap: onToggle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isCompleted
                ? colors.success
                : theme.colorScheme.primary.withValues(alpha: 0.12),
            child: isCompleted
                ? TechHubIcon(
                    AppIcons.success,
                    size: 18,
                    color: theme.colorScheme.onPrimary,
                  )
                : Text(
                    '${step.stepNumber}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(step.instruction, style: theme.textTheme.bodyMedium),
                if (step.androidSettingsAction != null &&
                    step.androidSettingsAction!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    borderRadius: AppRadii.chip,
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: step.androidSettingsAction!),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(l10n.copiedToClipboard)),
                        );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant,
                        borderRadius: AppRadii.chip,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const TechHubIcon(AppIcons.settings, size: 14),
                          const SizedBox(width: AppSpacing.xxs),
                          Flexible(
                            child: Text(
                              l10n.guideSettingsActionLabel(
                                step.androidSettingsAction!,
                              ),
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
