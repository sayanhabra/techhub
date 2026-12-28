import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_tool.dart';
import 'improvement_workspace.dart';
import 'writing_workspace.dart';

class WritingLabEntryCard extends StatelessWidget {
  const WritingLabEntryCard({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.techHubColors;
    final brightness = Theme.of(context).brightness;
    final accent = AppModuleColors.of(AppModule.writingLab);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        onTap: () => context.push(AppRoutes.aiWritingLab),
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
              child: Icon(Icons.draw_outlined, color: accent.primary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.writingTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l.writingIntro,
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

class WritingHero extends StatelessWidget {
  const WritingHero({
    super.key,
    required this.balance,
    this.totalToolsCount = 20,
    this.availableToolsCount,
  });

  final String balance;
  final int totalToolsCount;
  final int? availableToolsCount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.writingLab);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadii.hero,
        gradient: accent.gradient,
        boxShadow: AppShadows.heroGlow(accent.primary, theme.brightness),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium!.copyWith(
          color: accent.foregroundOnGradient,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: AppRadii.button,
                  ),
                  child: Icon(
                    Icons.draw_outlined,
                    size: 26,
                    color: accent.foregroundOnGradient,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    availableToolsCount != null
                        ? '$availableToolsCount / $totalToolsCount'
                        : '$totalToolsCount',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accent.foregroundOnGradient,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l.writingHero,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: accent.foregroundOnGradient,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.writingIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: accent.foregroundOnGradient.withValues(alpha: 0.92),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: AppRadii.button,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: accent.foregroundOnGradient,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      balance,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: accent.foregroundOnGradient,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WritingToolCard extends StatelessWidget {
  const WritingToolCard({super.key, required this.tool});
  final WritingTool tool;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final accent = AppModuleColors.of(AppModule.writingLab);
    final isAvailable = tool.availability == ToolAvailability.available;
    final status = switch (tool.availability) {
      ToolAvailability.comingSoon => l.writingSoon,
      ToolAvailability.available => l.writingGenerate,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        semanticLabel: '${tool.title}. ${tool.description}',
        onTap: () {
          if (isAvailable) {
            showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => Dialog.fullscreen(
                child: improvementIds.contains(tool.id)
                    ? Consumer(
                        builder: (_, ref, _) {
                          final userId = ref.watch(
                            authControllerProvider.select((s) => s.user?.id),
                          );
                          return ImprovementWorkspace(
                            key: ValueKey(userId),
                            tool: tool,
                          );
                        },
                      )
                    : Consumer(
                        builder: (_, ref, _) {
                          final userId = ref.watch(
                            authControllerProvider.select((s) => s.user?.id),
                          );
                          return WritingWorkspace(
                            key: ValueKey(userId),
                            tool: tool,
                          );
                        },
                      ),
              ),
            );
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('${tool.title} · $status'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        },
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
                  child: Icon(tool.icon, color: accent.primary, size: 22),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Spacer(),
                TechHubBadge(
                  label: status,
                  variant: isAvailable
                      ? TechHubBadgeVariant.module
                      : TechHubBadgeVariant.neutral,
                  module: AppModule.writingLab,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              tool.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              tool.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              tool.estimatedCredits != null
                  ? '${l.writingEstimate} · ${tool.estimatedCredits}'
                  : '${l.writingEstimate} · —',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WritingCategorySection extends StatelessWidget {
  const WritingCategorySection({
    super.key,
    required this.title,
    required this.tools,
  });
  final String title;
  final List<WritingTool> tools;
  @override
  Widget build(BuildContext context) {
    final accent = AppModuleColors.of(AppModule.writingLab);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.sectionGap),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: accent.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, c) {
            final columns = (c.maxWidth / 310).floor().clamp(1, 3);
            final width = (c.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tool in tools)
                  SizedBox(
                    width: width,
                    child: WritingToolCard(tool: tool),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
