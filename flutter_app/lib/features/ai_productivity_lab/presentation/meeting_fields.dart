import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'plan_labels.dart';

class MeetingFields extends StatelessWidget {
  const MeetingFields({super.key, required this.tool, required this.values});
  final ProductivityTool tool;
  final Map<String, TextEditingController> values;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: colors.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              l.meetingLabPrivacy,
              style: TextStyle(color: colors.onSecondaryContainer),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final key in planningFields[tool]!)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: field(context, key, l),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget field(BuildContext context, String key, AppLocalizations l) {
    final controller = values[key]!;
    final optional = const {
      'meeting_title',
      'meeting_date',
      'deadline',
      'decisions',
      'questions',
      'actions',
    }.contains(key);
    final date = key == 'meeting_date' || key == 'deadline';
    final duration = key == 'duration';
    final label =
        (key == 'actions' ? l.meetingLabActionItems : l.field(key)) +
        (optional ? ' · ${l.planOptional}' : '');
    if (key == 'detail') {
      return DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: controller.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final choice in ['brief', 'standard', 'detailed'])
            DropdownMenuItem(value: choice, child: Text(l.field(choice))),
        ],
        onChanged: (v) {
          if (v != null) controller.text = v;
        },
      );
    }
    return TextFormField(
      controller: controller,
      readOnly: date,
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: duration ? TextInputType.number : TextInputType.multiline,
      minLines: date || duration || key == 'meeting_title'
          ? 1
          : key == 'notes'
          ? 7
          : 2,
      maxLines: date || duration ? 1 : 12,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      maxLength: date
          ? null
          : duration
          ? 3
          : key == 'notes'
          ? 5600
          : key == 'meeting_title'
          ? 240
          : 2500,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
        suffixIcon: date
            ? IconButton(
                tooltip: l.deleteAction,
                onPressed: controller.clear,
                icon: const Icon(Icons.clear),
              )
            : null,
      ),
      onTap: date
          ? () async {
              final selected = await showDatePicker(
                context: context,
                initialDate:
                    DateTime.tryParse(controller.text) ?? DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime(2100, 12, 31),
              );
              if (context.mounted && selected != null) {
                controller.text = selected.toIso8601String().substring(0, 10);
              }
            }
          : null,
      validator: (v) {
        final text = v?.trim() ?? '';
        final maxChars = duration
            ? 3
            : key == 'notes'
            ? 5600
            : key == 'meeting_title'
            ? 240
            : 2500;
        if (text.runes.length > maxChars) {
          return l.labFieldSize(maxChars);
        }
        if (text.isEmpty) return optional ? null : l.planInvalid;
        if (duration) {
          final n = int.tryParse(text);
          if (n == null || n < 5 || n > 480) return l.planInvalid;
        }
        if (key == 'deadline' &&
            text.compareTo(
                  DateTime.now().toUtc().toIso8601String().substring(0, 10),
                ) <
                0) {
          return l.planInvalid;
        }
        return null;
      },
    );
  }
}

String meetingLine(MeetingRow row, int index, AppLocalizations l) {
  final data = row.data;
  final excerpt = data['evidence'] as String?;
  final owner = data['owner'] as String? ?? l.meetingLabUnknown;
  final parts = <String>[
    switch (row.kind) {
      'agenda' || 'closing' =>
        '${index + 1}. ${data['topic']} · ${data['minutes']} ${l.planMinutes}',
      'timeline' => '${data['when']} · ${data['task']}',
      'action_items' => '${index + 1}. ${data['task']}',
      _ => data['point'] as String,
    },
    if (row.kind == 'action_items' || row.kind == 'timeline')
      '${l.meetingLabOwner} · $owner',
    if (row.kind == 'action_items') ...[
      '${l.meetingLabDue} · ${data['due'] ?? l.meetingLabUnknown}',
      '${l.meetingLabPriority} · ${l.field(data['priority'] as String)}',
      '${l.planDependsOn} · ${(data['dependencies'] as List).isEmpty ? l.planNone : (data['dependencies'] as List).join(', ')}',
    ],
    if (excerpt != null) '${l.meetingLabEvidence} · “$excerpt”',
  ];
  return parts.join('\n');
}
