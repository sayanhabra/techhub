import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'plan_labels.dart';
import 'providers.dart';

/// Modal routes outlive their source widget, so check the account here too.
Future<T?> showPlanDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final owner = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(productivityOwnerProvider);
  return showDialog<T>(
    context: context,
    builder: (dialog) => Consumer(
      builder: (context, ref, _) {
        if (ref.watch(productivityOwnerProvider) != owner) {
          return AlertDialog(
            content: Text(AppLocalizations.of(context).visionCreditsSignIn),
          );
        }
        return builder(context);
      },
    ),
  );
}

class PlanEditor extends StatelessWidget {
  const PlanEditor(this.result, this.onChange, {super.key});
  final ProductivityResult result;
  final ValueChanged<Json> onChange;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final planning = result.tool.category == ProductivityCategory.planning;
    final fields = <({String key, int i, String label})>[];
    for (final entry in result.sections.entries) {
      final raw = result.data[entry.key];
      if (raw is! List) continue;
      for (final (i, v) in raw.indexed) {
        final label = switch (v) {
          String s when planning => s,
          Map m when entry.key == 'days' => m['date'] as String,
          Map m when m['task'] is String => m['task'] as String,
          _ => null,
        };
        if (label != null) fields.add((key: entry.key, i: i, label: label));
      }
    }
    if (fields.isEmpty) return const SizedBox.shrink();
    return ExpansionTile(
      title: Text(l.labStoreEdit),
      children: [
        for (final f in fields)
          ListTile(
            title: Text(f.label, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('${l.field(f.key)} · ${f.i + 1}'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => edit(context, f.key, f.i, l),
          ),
      ],
    );
  }

  Future<void> edit(
    BuildContext context,
    String key,
    int index,
    AppLocalizations l,
  ) async {
    final data = jsonDecode(jsonEncode(result.data)) as Json;
    final rows = data[key] as List;
    final row = rows[index];
    final day = key == 'days', slot = key == 'schedule';
    final updates = <String, String>{
      if (row is String)
        'value': row
      else if (day) ...{
        'minutes': '${row['minutes']}',
        'priorities': (row['priorities'] as List).join('\n'),
      } else ...{
        'task': row['task'],
        if (slot) ...{'start': row['start'], 'end': row['end']},
      },
    };
    final form = GlobalKey<FormState>();
    final time = RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$');
    final accept = await showPlanDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(l.field(key)),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final k in updates.keys)
                TextFormField(
                  initialValue: updates[k],
                  maxLength: switch (k) {
                    'start' || 'end' => 5,
                    'minutes' => 4,
                    _ => 2500,
                  },
                  minLines: 1,
                  maxLines: const {'start', 'end', 'minutes'}.contains(k)
                      ? 1
                      : 6,
                  decoration: InputDecoration(
                    labelText: l.field(k == 'value' ? key : k),
                    errorMaxLines: 4,
                  ),
                  onChanged: (v) => updates[k] = v.trim(),
                  validator: (_) {
                    final value = updates[k]!;
                    if (value.isEmpty && k != 'priorities') {
                      return l.planInvalid;
                    }
                    if (k == 'minutes') {
                      final n = int.tryParse(value);
                      if (n == null || n < 0 || n > 1440) return l.planInvalid;
                    }
                    if (k == 'start' || k == 'end') {
                      if (!time.hasMatch(value)) return l.planInvalid;
                      final start = updates['start']!, end = updates['end']!;
                      if (start.compareTo(end) >= 0 ||
                          index > 0 &&
                              start.compareTo(rows[index - 1]['end']) < 0 ||
                          index + 1 < rows.length &&
                              end.compareTo(rows[index + 1]['start']) > 0) {
                        return l.planOverlap;
                      }
                    }
                    return null;
                  },
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: Text(l.planEdit),
          ),
        ],
      ),
    );
    if (accept != true || !context.mounted) return;
    if (row is String) {
      rows[index] = updates['value'];
    } else if (day) {
      row['minutes'] = int.parse(updates['minutes']!);
      row['priorities'] = updates['priorities']!
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else {
      row.addAll(updates);
    }
    if (jsonEncode(data) == jsonEncode(result.data)) return;
    data['_edited'] = true;
    onChange(data);
  }
}
