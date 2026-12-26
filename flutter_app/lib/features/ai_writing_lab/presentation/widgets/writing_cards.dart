import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'writing_workspace.dart';
import 'improvement_workspace.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_tool.dart';

class WritingLabEntryCard extends StatelessWidget {
  const WritingLabEntryCard({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TechHubCard(
      onTap: () => context.push(AppRoutes.aiWritingLab),
      child: Row(
        children: [
          Icon(
            Icons.draw_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.writingTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(l.writingIntro),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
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

  static const Color _accentViolet = Color(0xFF4C1D95);
  static const Color _accentPurple = Color(0xFF7C3AED);
  static const Color _accentPink = Color(0xFFDB2777);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_accentViolet, _accentPurple, _accentPink],
        ),
        boxShadow: [
          BoxShadow(
            color: _accentPurple.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium!.copyWith(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.draw_outlined,
                    size: 28,
                    color: Colors.white,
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
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    availableToolsCount != null
                        ? '$availableToolsCount / $totalToolsCount'
                        : '$totalToolsCount',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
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
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.writingIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.92),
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
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      balance,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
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
    final status = switch (tool.availability) {
      ToolAvailability.comingSoon => l.writingSoon,
      ToolAvailability.available => l.writingGenerate,
    };
    return TechHubCard(
      onTap: () {
        if (tool.availability == ToolAvailability.available) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Icon(tool.icon),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  status,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(tool.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(tool.description),
          const SizedBox(height: AppSpacing.md),
          Text(
            tool.estimatedCredits != null
                ? '${l.writingEstimate} · ${tool.estimatedCredits}'
                : '${l.writingEstimate} · —',
            style: theme.textTheme.labelMedium,
          ),
        ],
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: AppSpacing.xl),
      Text(title, style: Theme.of(context).textTheme.titleLarge),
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
