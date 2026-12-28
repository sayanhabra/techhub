import 'planning_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'labels.dart';
import 'providers.dart';

extension ToolVisuals on ProductivityTool {
  IconData get icon => switch (this) {
    ProductivityTool.dailyPlanner => Icons.today,
    ProductivityTool.weeklyPlanner => Icons.date_range,
    ProductivityTool.goalPlanner => Icons.flag_outlined,
    ProductivityTool.projectPlanner => Icons.account_tree_outlined,
    ProductivityTool.taskBreakdown => Icons.format_list_numbered,
    ProductivityTool.meetingAgenda => Icons.event_note,
    ProductivityTool.meetingSummary => Icons.summarize_outlined,
    ProductivityTool.actionItemExtractor => Icons.task_alt,
    ProductivityTool.meetingFollowupPlanner => Icons.forward_to_inbox,
    ProductivityTool.decisionMatrix => Icons.grid_view,
    ProductivityTool.prosConsAnalyzer => Icons.balance,
    ProductivityTool.swotAnalyzer => Icons.view_quilt_outlined,
    ProductivityTool.rootCauseAnalyzer => Icons.troubleshoot,
    ProductivityTool.priorityMatrix => Icons.low_priority,
    ProductivityTool.timeBlockPlanner => Icons.view_timeline_outlined,
    ProductivityTool.focusSessionPlanner => Icons.timer_outlined,
    ProductivityTool.sopGenerator => Icons.description_outlined,
    ProductivityTool.checklistGenerator => Icons.checklist,
    ProductivityTool.workflowOptimizer => Icons.schema_outlined,
    ProductivityTool.habitPlanner => Icons.repeat,
  };
}

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton(this.tool, {super.key});
  final ProductivityTool tool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final pinned = ref.watch(
      productivityFavoritesProvider.select((s) => s.contains(tool.id)),
    );
    return IconButton(
      tooltip:
          '${pinned ? l.productivityUnpin : l.productivityPin} · ${l.toolLabel(tool)}',
      isSelected: pinned,
      icon: const Icon(Icons.star_border_rounded),
      selectedIcon: Icon(
        Icons.star_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      onPressed: () async {
        final ok = await ref
            .read(productivityFavoritesProvider.notifier)
            .toggle(tool);
        if (!ok && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l.productivitySaveError)));
        }
      },
    );
  }
}

/// Only reviewed workspaces may supply a form. An absent form is always a preview.
class ProductivityWorkspace extends ConsumerWidget {
  const ProductivityWorkspace({super.key, required this.tool});
  final ProductivityTool tool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner = ref.watch(productivityOwnerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.productivityTitle),
        actions: [FavoriteButton(tool)],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        foregroundColor: theme.colorScheme.onSecondaryContainer,
                        child: Icon(tool.icon),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l.categoryLabel(tool.category),
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      l.toolLabel(tool),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.toolDescription(tool),
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  if (implementedWorkspaces.contains(tool))
                    PlanningForm(
                      key: ValueKey((owner, tool)),
                      tool: tool,
                      owner: owner,
                    )
                  else
                    TechHubCard(
                      child: Column(
                        children: [
                          Icon(
                            tool.icon,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l.visionComingSoon,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(l.productivitySoon, textAlign: TextAlign.center),
                        ],
                      ),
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
