import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'plan_labels.dart';

class ExecutionFields extends StatefulWidget {
  const ExecutionFields({
    super.key,
    required this.tool,
    required this.values,
    required this.tasks,
    required this.sharedInput,
  });
  final ProductivityTool tool;
  final Map<String, TextEditingController> values;
  final List<Json> tasks;
  final Widget Function(String, AppLocalizations) sharedInput;
  @override
  State<ExecutionFields> createState() => _ExecutionFieldsState();
}

class _ExecutionFieldsState extends State<ExecutionFields> {
  Widget priorityTask(Json row, AppLocalizations l) {
    return Card(
      key: ObjectKey(row),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextFormField(
              initialValue: row['task'] as String?,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              maxLength: 240,
              maxLines: 2,
              decoration: InputDecoration(labelText: l.executionTask),
              onChanged: (v) => row['task'] = v.trim(),
              validator: (v) => (v ?? '').trim().runes.length > 240
                  ? l.labFieldSize(240)
                  : (v ?? '').trim().isEmpty
                  ? l.planInvalid
                  : null,
            ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: row['importance'] as String,
              decoration: InputDecoration(labelText: l.executionImportance),
              items: [
                for (final level in ['high', 'medium', 'low'])
                  DropdownMenuItem(value: level, child: Text(l.field(level))),
              ],
              onChanged: (v) => row['importance'] = v,
            ),
            TextFormField(
              initialValue: row['effort']?.toString(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${l.executionEffort} · ${l.planOptional}',
                helperText: '1–60000',
              ),
              onChanged: (v) => row['effort'] = int.tryParse(v.trim()),
              validator: (v) {
                if ((v ?? '').trim().isEmpty) return null;
                final n = int.tryParse(v!.trim());
                return n == null || n < 1 || n > 60000
                    ? l.executionRange
                    : null;
              },
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.event),
                  label: Text(
                    row['deadline'] as String? ??
                        '${l.planDeadline} · ${l.planOptional}',
                  ),
                  onPressed: () async {
                    final day = await showDatePicker(
                      context: context,
                      initialDate:
                          DateTime.tryParse(row['deadline'] as String? ?? '') ??
                          DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100, 12, 31),
                    );
                    if (mounted && day != null) {
                      setState(
                        () => row['deadline'] = day.toIso8601String().substring(
                          0,
                          10,
                        ),
                      );
                    }
                  },
                ),
                if (row['deadline'] != null)
                  IconButton(
                    tooltip: l.planDeadline,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => row.remove('deadline')),
                  ),
                if (widget.tasks.length > 1)
                  IconButton(
                    tooltip: l.deleteAction,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => widget.tasks.remove(row)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget field(String key, AppLocalizations l) {
    if (const {'start', 'end', 'busy', 'break_minutes'}.contains(key)) {
      return widget.sharedInput(key, l);
    }
    final controller = widget.values[key]!;
    if (key == 'days') {
      final days = controller.text.isEmpty
          ? <int>{}
          : controller.text.split(',').map(int.parse).toSet();
      return FormField<Set<int>>(
        initialValue: days,
        validator: (v) => v == null || v.isEmpty ? l.labChooseDay : null,
        builder: (state) {
          final selected = state.value!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.labDays),
              Wrap(
                spacing: 6,
                children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(
                        DateFormat.EEEE(
                          l.localeName,
                        ).format(DateTime(2024, 1, day)),
                      ),
                      selected: selected.contains(day),
                      onSelected: (flag) {
                        final updated = {...selected};
                        if (flag) {
                          updated.add(day);
                        } else {
                          updated.remove(day);
                        }
                        controller.text = (updated.toList()..sort()).join(',');
                        state.didChange(updated);
                      },
                    ),
                ],
              ),
              if (state.hasError)
                Text(
                  state.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          );
        },
      );
    }
    if (key == 'detail') {
      return DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: controller.text,
        decoration: InputDecoration(
          labelText: l.executionDetailLabel,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final v in ['brief', 'standard', 'detailed'])
            DropdownMenuItem(value: v, child: Text(l.field(v))),
        ],
        onChanged: (v) {
          if (v != null) controller.text = v;
        },
      );
    }
    final range = switch (key) {
      'available_minutes' => (1, 720),
      'duration' => (5, 480),
      'focus_minutes' => (5, 180),
      'rest_minutes' => (0, 60),
      _ => null,
    };
    final optional = const {'constraints', 'limits', 'context'}.contains(key);
    final label = switch (key) {
      'limits' || 'constraints' => '${l.field(key)} · ${l.planOptional}',
      'duration' => l.executionDurationMinutes,
      'tasks' => l.executionTaskList,
      'notes' => l.executionProcessNotes,
      'resources' => l.executionResourcesLabel,
      'context' => '${l.executionContext} · ${l.planOptional}',
      _ => l.field(key),
    };
    final short = const {'process', 'role', 'checklist_type'}.contains(key);
    return TextFormField(
      controller: controller,
      minLines: range != null || short ? 1 : 2,
      maxLines: range != null ? 1 : 5,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      maxLength: range != null
          ? 3
          : short
          ? 240
          : optional
          ? 800
          : 2500,
      keyboardType: range == null
          ? TextInputType.multiline
          : TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
      ),
      validator: (v) {
        final text = (v ?? '').trim();
        final maxChars = range != null
            ? 3
            : short
            ? 240
            : optional
            ? 800
            : 2500;
        if (text.runes.length > maxChars) {
          return l.labFieldSize(maxChars);
        }
        if (text.isEmpty && !optional) return l.planInvalid;
        if (range != null) {
          final n = int.tryParse(text);
          if (n == null || n < range.$1 || n > range.$2) {
            return l.executionRange;
          }
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.tool == ProductivityTool.workflowOptimizer)
          Text(l.labManualOnly),
        if (widget.tool == ProductivityTool.habitPlanner) Text(l.labGentle),
        if (widget.tool == ProductivityTool.priorityMatrix) ...[
          for (final row in widget.tasks) priorityTask(row, l),
          OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l.decisionLabAdd),
            onPressed: widget.tasks.length >= 16
                ? null
                : () => setState(
                    () => widget.tasks.add({'importance': 'medium'}),
                  ),
          ),
        ],
        if (widget.tool == ProductivityTool.focusSessionPlanner)
          Text(l.executionSessions),
        if (widget.tool == ProductivityTool.sopGenerator)
          Text(l.executionPolicy),
        for (final key in planningFields[widget.tool]!)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: field(key, l),
          ),
        const SizedBox(height: 10),
      ],
    );
  }
}
