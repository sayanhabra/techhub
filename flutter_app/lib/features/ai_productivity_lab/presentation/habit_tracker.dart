import 'package:flutter/material.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

import '../domain/execution.dart';

/// Calendar dates are local. No timers, notification permissions or external actions.
class HabitTracker extends StatefulWidget {
  const HabitTracker({
    super.key,
    required this.data,
    required this.onChange,
    required this.edit,
  });
  final ExecutionData data;
  final void Function(String, Set<int>) onChange;
  final ValueChanged<int> edit;
  @override
  State<HabitTracker> createState() => _HabitTrackerState();
}

class _HabitTrackerState extends State<HabitTracker> {
  DateTime date = DateUtils.dateOnly(DateTime.now());
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final day = date.toIso8601String().substring(0, 10);
    final items = widget.data.lines['habit_checks']!;
    final done = widget.data.log[day] ?? <int>{};
    final complete = done.length == items.length;
    final dates = widget.data.log.keys.toList()..sort();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.labHabitChecks,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text('${done.length} / ${items.length}'),
              ),
              LinearProgressIndicator(
                value: done.length / items.length,
                semanticsLabel: l.labHabitChecks,
              ),
            ],
            TextButton.icon(
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                MaterialLocalizations.of(context).formatFullDate(date),
              ),
              onPressed: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (mounted && selected != null) {
                  setState(() => date = selected);
                }
              },
            ),
            for (final (i, label) in items.indexed)
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(label),
                      value: done.contains(i),
                      onChanged: (value) {
                        final updated = {...done};
                        if (value == true) {
                          updated.add(i);
                        } else {
                          updated.remove(i);
                        }
                        widget.onChange(day, updated);
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: l.decisionLabEditResult,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => widget.edit(i),
                  ),
                ],
              ),
            OutlinedButton.icon(
              icon: Icon(complete ? Icons.undo : Icons.done_all),
              label: Text(complete ? l.labUndo : l.labMark),
              onPressed: () => widget.onChange(
                day,
                complete
                    ? <int>{}
                    : List.generate(items.length, (i) => i).toSet(),
              ),
            ),
            ExpansionTile(
              title: Text(l.labLog),
              children: [
                if (dates.isEmpty) Text(l.planNone),
                for (final key in dates.reversed)
                  ListTile(
                    title: Text(key),
                    trailing: Text(
                      '${widget.data.log[key]!.length}/${items.length}',
                    ),
                    onTap: () => setState(() => date = DateTime.parse(key)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
