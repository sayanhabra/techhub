import 'plan_editor.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/execution.dart';
import '../domain/productivity.dart';
import 'plan_labels.dart';
import 'habit_tracker.dart';
import 'package:intl/intl.dart';

String _heading(AppLocalizations l, String key) =>
    key == 'schedule' ? l.executionPlanLater : l.field(key);

String _task(RankedTask t, AppLocalizations l) => [
  t.task,
  l.field(t.importance),
  ?t.deadline,
  if (t.effort != null) '${t.effort} ${l.planMinutes}',
].join(' · ');

String _interval(SessionInterval item, int start, AppLocalizations l) =>
    '${l.field(item.kind)} · $start–${start + item.minutes} ${l.planMinutes}';

Map<String, List<String>> executionText(
  ProductivityResult result,
  AppLocalizations l,
) {
  final data = ExecutionData(result.tool, result.data);
  final sections = <String, List<String>>{};
  for (final key in executionOutputs[result.tool]!) {
    final ids = data.ids[key];
    final lines = <String>[];
    if (key == 'habit_schedule') {
      for (final slot in data.slots) {
        final day = DateFormat.EEEE(
          l.localeName,
        ).format(DateTime(2024, 1, slot.day));
        lines.add('$day · ${slot.minutes} ${l.planMinutes} · ${slot.cue}');
      }
    } else if (ids != null) {
      for (final (i, id) in ids.indexed) {
        lines.add(
          '${key == "ranked" ? "${i + 1}. " : "• "}${_task(data.tasks[id - 1], l)}',
        );
      }
    } else if (key == 'intervals') {
      var start = 0;
      for (final item in data.intervals) {
        lines.add(_interval(item, start, l));
        start += item.minutes;
      }
    } else if (key == 'blocks') {
      for (final b in data.blocks) {
        lines.add('${b.start}–${b.end} · ${l.field(b.kind)} · ${b.label}');
      }
    } else if (key == 'groups') {
      for (final group in data.groups) {
        lines.add(group.category);
        for (final item in group.items) {
          lines.add(
            '${item.done ? "[x]" : "[ ]"} ${item.label} · ${item.requiredItem ? l.executionRequiredItem : l.planOptional}',
          );
        }
      }
    } else {
      for (final (i, s) in data.lines[key]!.indexed) {
        lines.add(switch (key) {
          'procedure' ||
          'optimized' ||
          'implementation' ||
          'manual_actions' => '${i + 1}. $s',
          'progression' => '${l.labWeekNumber} ${i + 1} · $s',
          'habit_checks' => '${i + 1}. $s',
          _ => s,
        });
      }
    }
    sections[_heading(l, key)] = lines.isEmpty ? [l.planNone] : lines;
  }
  if (data.slots.isNotEmpty) {
    final dates = data.log.keys.toList()..sort();
    sections[l.labLog] = dates.isEmpty
        ? [l.planNone]
        : [
            for (final day in dates)
              '$day · ${data.log[day]!.length}/${data.lines['habit_checks']!.length} · ${(data.log[day]!.map((i) => i + 1).toList()..sort()).join(', ')}',
          ];
  }
  return sections;
}

class ExecutionPanels extends StatelessWidget {
  const ExecutionPanels(this.result, this.update, {super.key});
  final ProductivityResult result;
  final ValueChanged<Json> update;

  void change(void Function(Json) modify) {
    final copy = jsonDecode(jsonEncode(result.data)) as Json;
    modify(copy);
    update(copy);
  }

  Future<void> edit(
    BuildContext context,
    String title,
    String original,
    void Function(Json, String) apply,
  ) async {
    final l = AppLocalizations.of(context);
    var value = original;
    final output = await showPlanDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: TextFormField(
            initialValue: original,
            autofocus: true,
            maxLength: 240,
            minLines: 2,
            maxLines: 6,
            onChanged: (v) => value = v,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (value.trim().isNotEmpty) Navigator.pop(ctx, value.trim());
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (context.mounted && output != null && output != original) {
      change((data) => apply(data, output));
    }
  }

  Widget panel(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget priority(
    BuildContext context,
    ExecutionData data,
    AppLocalizations l,
  ) {
    final ranked = data.ids['ranked']!;
    void reorder(int from, int to) => change((copy) {
      final order = copy['ranked'] as List;
      order.insert(to, order.removeAt(from));
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final twoColumns =
                box.maxWidth >= MediaQuery.textScalerOf(context).scale(16) * 18;
            return Wrap(
              children: [
                for (final key in quadrantKeys)
                  SizedBox(
                    width: box.maxWidth / (twoColumns ? 2 : 1),
                    child: panel(context, _heading(l, key), [
                      if (data.ids[key]!.isEmpty) Text(l.planNone),
                      for (final id in data.ids[key]!) ...[
                        Text(_task(data.tasks[id - 1], l)),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: PopupMenuButton<String>(
                            tooltip: l.executionMove,
                            icon: const Icon(Icons.drive_file_move_outline),
                            itemBuilder: (_) => [
                              for (final destination in quadrantKeys)
                                if (destination != key)
                                  PopupMenuItem(
                                    value: destination,
                                    child: Text(_heading(l, destination)),
                                  ),
                            ],
                            onSelected: (to) => change((copy) {
                              (copy[key] as List).remove(id);
                              (copy[to] as List).add(id);
                            }),
                          ),
                        ),
                      ],
                    ]),
                  ),
              ],
            );
          },
        ),
        panel(context, l.executionRanked, [
          for (final (i, id) in ranked.indexed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${i + 1}. ${data.tasks[id - 1].task}'),
                Wrap(
                  children: [
                    IconButton(
                      tooltip: l.decisionLabEditResult,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => edit(
                        context,
                        l.executionTask,
                        data.tasks[id - 1].task,
                        (copy, v) => copy['tasks'][id - 1]['task'] = v,
                      ),
                    ),
                    IconButton(
                      tooltip: l.executionUp,
                      icon: const Icon(Icons.arrow_upward),
                      onPressed: i == 0 ? null : () => reorder(i, i - 1),
                    ),
                    IconButton(
                      tooltip: l.executionDown,
                      icon: const Icon(Icons.arrow_downward),
                      onPressed: i == ranked.length - 1
                          ? null
                          : () => reorder(i, i + 1),
                    ),
                  ],
                ),
              ],
            ),
        ]),
      ],
    );
  }

  Widget checklist(
    BuildContext context,
    ExecutionData data,
    AppLocalizations l,
  ) {
    final all = data.groups.expand((g) => g.items).toList();
    final done = all.where((i) => i.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$done / ${all.length}'),
        if (all.isNotEmpty)
          LinearProgressIndicator(
            value: done / all.length,
            semanticsLabel: l.executionGroups,
            semanticsValue: "$done / ${all.length}",
          ),
        for (final (g, group) in data.groups.indexed)
          panel(context, group.category, [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: l.decisionLabEditResult,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => edit(
                  context,
                  l.executionGroups,
                  group.category,
                  (copy, v) => copy['groups'][g]['category'] = v,
                ),
              ),
            ),
            for (final (i, item) in group.items.indexed)
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: item.done,
                      title: Text(
                        item.label,
                        style: TextStyle(
                          decoration: item.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        item.requiredItem
                            ? l.executionRequiredItem
                            : l.planOptional,
                      ),
                      onChanged: (v) => change(
                        (copy) =>
                            copy['groups'][g]['items'][i]['done'] = v ?? false,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l.decisionLabEditResult,
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l.decisionLabEditResult),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          item.requiredItem
                              ? l.planOptional
                              : l.executionRequiredItem,
                        ),
                      ),
                      if (group.items.length > 1)
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l.deleteAction),
                        ),
                    ],
                    onSelected: (action) {
                      if (action == 'edit') {
                        edit(context, group.category, item.label, (copy, v) {
                          final row = copy['groups'][g]['items'][i] as Json;
                          row['label'] = v;
                          row['done'] = false;
                        });
                      } else {
                        change((copy) {
                          final items = copy['groups'][g]['items'] as List;
                          if (action == 'delete') {
                            items.removeAt(i);
                          } else {
                            items[i]['required'] = !item.requiredItem;
                          }
                        });
                      }
                    },
                  ),
                ],
              ),
            if (group.items.length < 10)
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l.decisionLabAdd),
                onPressed: () => edit(
                  context,
                  group.category,
                  '',
                  (copy, v) => (copy['groups'][g]['items'] as List).add({
                    'label': v,
                    'required': true,
                    'done': false,
                  }),
                ),
              ),
          ]),
      ],
    );
  }

  Future<void> retime(
    BuildContext context,
    ExecutionData data,
    int index,
    AppLocalizations l,
  ) async {
    final item = data.blocks[index];
    TimeOfDay clock(String v) => TimeOfDay(
      hour: int.parse(v.substring(0, 2)),
      minute: int.parse(v.substring(3)),
    );
    String stamp(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final start = await showTimePicker(
      context: context,
      initialTime: clock(item.start),
      helpText: l.planStart,
    );
    if (!context.mounted || start == null) return;
    final end = await showTimePicker(
      context: context,
      initialTime: clock(item.end),
      helpText: l.planEnd,
    );
    if (!context.mounted || end == null) return;
    final a = stamp(start), b = stamp(end);
    // Resizing is confined to the original slot so it cannot cross an omitted commitment.
    final raw = result.data['blocks'][index] as Json;
    final low = (raw['slot_start'] as String?) ?? item.start;
    final high = (raw['slot_end'] as String?) ?? item.end;
    if (a.compareTo(low) < 0 || b.compareTo(high) > 0 || a.compareTo(b) >= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${l.planOverlap} $low?$high')));
      return;
    }
    change((copy) {
      final row = copy['blocks'][index] as Json;
      row.addAll({'slot_start': low, 'slot_end': high, 'start': a, 'end': b});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ExecutionData(result.tool, result.data);
    final text = executionText(result, l);
    if (data.tasks.isNotEmpty) return priority(context, data, l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final key in executionOutputs[result.tool]!)
          if (key == 'habit_checks')
            HabitTracker(
              key: ValueKey(result.id),
              data: data,
              onChange: (day, complete) => change((copy) {
                final log =
                    copy.putIfAbsent('_log', () => <String, dynamic>{}) as Json;
                if (complete.isEmpty) {
                  log.remove(day);
                } else {
                  log[day] = complete.toList()..sort();
                }
              }),
              edit: (i) => edit(
                context,
                l.labHabitChecks,
                data.lines[key]![i],
                (copy, v) => copy[key][i] = v,
              ),
            )
          else if (key == 'habit_schedule')
            panel(context, l.labHabitSchedule, [
              for (final (i, slot) in data.slots.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(text[l.labHabitSchedule]![i]),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l.decisionLabEditResult,
                    onPressed: () => edit(
                      context,
                      l.labHabitSchedule,
                      slot.cue,
                      (copy, v) => copy[key][i]['cue'] = v,
                    ),
                  ),
                ),
            ])
          else if (key == 'groups')
            checklist(context, data, l)
          else if (key == 'blocks')
            panel(context, l.executionBlocks, [
              for (final (i, item) in data.blocks.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${item.start}–${item.end} · ${l.field(item.kind)}',
                  ),
                  subtitle: Text(item.label),
                  onTap: item.kind == 'pause'
                      ? null
                      : () => retime(context, data, i, l),
                  leading: item.kind == 'pause'
                      ? const Icon(Icons.coffee_outlined)
                      : IconButton(
                          icon: const Icon(Icons.schedule),
                          tooltip: l.planStart,
                          onPressed: () => retime(context, data, i, l),
                        ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l.decisionLabEditResult,
                    onPressed: () => edit(
                      context,
                      l.executionBlocks,
                      item.label,
                      (copy, v) => copy['blocks'][i]['label'] = v,
                    ),
                  ),
                ),
            ])
          else if (key == 'intervals')
            panel(context, l.executionIntervals, [
              for (final (i, label) in text[l.executionIntervals]!.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    data.intervals[i].kind == 'pause'
                        ? Icons.coffee_outlined
                        : Icons.timer_outlined,
                  ),
                  title: Text(label),
                ),
            ])
          else
            panel(context, l.field(key), [
              if (data.lines[key]!.isEmpty) Text(l.planNone),
              for (final (i, item) in data.lines[key]!.indexed)
                Row(
                  children: [
                    Expanded(child: SelectableText(text[l.field(key)]![i])),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: l.decisionLabEditResult,
                      onPressed: () =>
                          edit(context, l.field(key), item, (copy, v) {
                            if (copy[key] is List) {
                              copy[key][i] = v;
                            } else {
                              copy[key] = v;
                            }
                          }),
                    ),
                  ],
                ),
            ]),
      ],
    );
  }
}
