import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'meeting_fields.dart';
import 'plan_labels.dart';

class PlanSections extends StatelessWidget {
  const PlanSections(this.result, {super.key});
  final ProductivityResult result;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final accent = AppModuleColors.of(AppModule.productivityLab);
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in result.sections.entries)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadii.card,
                  boxShadow: AppShadows.card(theme.brightness),
                ),
                child: TechHubCard(
                  backgroundColor: colors.elevatedSurface,
                  borderColor: colors.border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l.field(entry.key),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: accent.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    for (final (i, row) in entry.value.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: switch (row) {
                          Slot() => _TimelineEntry(
                            Icons.schedule,
                            '${row.start} – ${row.end}',
                            [row.task],
                          ),
                          Day() => _TimelineEntry(
                            Icons.event_outlined,
                            '${MaterialLocalizations.of(context).formatFullDate(row.date)} · ${row.minutes} ${l.planMinutes}',
                            row.priorities,
                          ),
                          Effort() => _TaskBranch(row, i, entry.value),
                          MeetingRow() => _TimelineEntry(
                            switch (row.kind) {
                              'action_items' => Icons.task_alt,
                              'timeline' => Icons.schedule,
                              _ => Icons.forum_outlined,
                            },
                            meetingLine(row, i, l).split('\n').first,
                            meetingLine(row, i, l).split('\n').skip(1),
                          ),
                          Lines(:final items) =>
                            items.isEmpty
                                ? Text(
                                    entry.key == 'action_items'
                                        ? l.labUiNoAction
                                        : l.planNone,
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (final (index, item) in items.indexed)
                                        if (entry.key == 'milestones')
                                          _TimelineEntry(
                                            Icons.flag_outlined,
                                            '${index + 1}. $item',
                                            const [],
                                          )
                                        else
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: AppSpacing.xs,
                                            ),
                                            child: Text(
                                              items.length == 1
                                                  ? item
                                                  : '• $item',
                                            ),
                                          ),
                                    ],
                                  ),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry(this.icon, this.title, this.lines);
  final IconData icon;
  final String title;
  final Iterable<String> lines;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.productivityLab);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: accent.primary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: t.textTheme.titleSmall),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(line),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskBranch extends StatelessWidget {
  const _TaskBranch(this.task, this.index, this.tasks);
  final Effort task;
  final int index;
  final List<PlanSection> tasks;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    var cursor = index;
    var depth = 0;
    while (depth < 3 && tasks[cursor] is Effort) {
      final deps = (tasks[cursor] as Effort).dependencies;
      if (deps.isEmpty || deps.first < 1 || deps.first > cursor) break;
      cursor = deps.first - 1;
      depth++;
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(start: depth * 8.0),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        expandedAlignment: AlignmentDirectional.centerStart,
        title: Text('${index + 1}. ${task.task}'),
        subtitle: Text(
          [
            ?task.role,
            '${task.low}–${task.high} ${l.planMinutes}',
            if (task.dependencies.isNotEmpty)
              '${l.planDependsOn} · ${task.dependencies.join(", ")}',
          ].join('\n'),
        ),
        children: [
          Text(l.planAcceptance, style: Theme.of(context).textTheme.titleSmall),
          for (final c in task.criteria) Text('• $c'),
          if (task.criteria.isEmpty) Text(l.planNone),
        ],
      ),
    );
  }
}
