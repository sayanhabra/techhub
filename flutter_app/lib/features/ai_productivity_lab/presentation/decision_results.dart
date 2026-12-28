import 'plan_editor.dart';
import 'package:flutter/material.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/decision_grid.dart';
import '../domain/productivity.dart';
import 'plan_labels.dart';
import 'decision_fields.dart';

String heading(AppLocalizations l, String key) => switch (key) {
  'statement' => l.decisionLabProblemStatement,
  'next_action' => l.decisionLabSuggested,
  _ => l.field(key),
};

Map<String, List<String>> decisionText(
  ProductivityResult result,
  AppLocalizations l,
) {
  final data = result.data;
  final text = <String, List<String>>{};
  if (result.tool == ProductivityTool.decisionMatrix) {
    final grid = DecisionGrid.fromJson(data);
    text[l.decisionLabMatrix] = [
      l.decisionLabRule,
      l.decisionLabManual,
      for (final (i, name) in grid.names.indexed)
        [
          name,
          for (final (j, key) in grid.criteria.indexed)
            '$key (×${grid.weights[j]}) · ${grid.scores[i][j] ?? "—"}',
          '${l.decisionLabTotal} · ${grid.display(i)}',
        ].join('\n'),
    ];
  }
  if (data.containsKey('facts')) {
    text[l.decisionLabFacts] = [data['facts'] as String];
  }
  for (final key in outputFields[result.tool]!) {
    final value = data[key];
    final items = value is List ? List<String>.from(value) : [value as String];
    text[heading(l, key)] = [
      if (quadrants.contains(key)) ...[
        '${l.decisionLabSupplied} · ${(data['supplied'][key] as String).isEmpty ? l.planNone : data['supplied'][key]}',
        l.decisionLabInferred,
      ],
      if (items.isEmpty) l.planNone,
      for (final (i, item) in items.indexed)
        if (perOption.contains(key))
          '${data['alternatives'][i]} · $item'
        else if (key == 'whys')
          '${i + 1}. $item'
        else
          item,
    ];
  }
  return text;
}

class DecisionPanels extends StatelessWidget {
  const DecisionPanels(this.result, this.update, {super.key});
  final ProductivityResult result;
  final ValueChanged<Json> update;

  Future<void> edit(
    BuildContext context,
    String key,
    int index,
    String item,
  ) async {
    final l = AppLocalizations.of(context);
    var value = item;
    final changed = await showPlanDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(heading(l, key)),
        content: SingleChildScrollView(
          child: TextFormField(
            initialValue: item,
            minLines: 2,
            maxLines: 6,
            maxLength: 240,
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
    if (!context.mounted || changed == null || changed == item) return;
    final current = result.data[key];
    final data = {...result.data};
    if (current is List) {
      final entries = List<String>.from(current);
      if (index == entries.length) {
        entries.add(changed);
      } else {
        entries[index] = changed;
      }
      data[key] = entries;
    } else {
      data[key] = changed;
    }
    update(data);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = result.data;
    final grid = result.tool == ProductivityTool.decisionMatrix
        ? DecisionGrid.fromJson(data)
        : null;
    final text = decisionText(result, l);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grid != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.decisionLabMatrix, style: theme.textTheme.titleLarge),
                  Text(l.decisionLabRule),
                  ScoreTable(
                    grid,
                    onChanged: () => update({...data, ...grid.snapshot()}),
                  ),
                  Text(l.decisionLabManual),
                ],
              ),
            ),
          ),
        if (data.containsKey('facts'))
          Card(
            child: ListTile(
              title: Text(l.decisionLabFacts),
              subtitle: SelectableText(data['facts'] as String),
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
            final split =
                box.maxWidth >= 610 &&
                MediaQuery.textScalerOf(context).scale(16) < 22;
            return Wrap(
              children: [
                for (final (idx, key) in outputFields[result.tool]!.indexed)
                  SizedBox(
                    width:
                        split &&
                            idx < 4 &&
                            result.tool != ProductivityTool.rootCauseAnalyzer
                        ? box.maxWidth / 2
                        : box.maxWidth,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Builder(
                          builder: (_) {
                            final title = heading(l, key);
                            final lines = text[title]!;
                            final value = data[key];
                            final items = value is List
                                ? List<String>.from(value)
                                : [value as String];
                            final offset = quadrants.contains(key) ? 2 : 0;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: theme.colorScheme.primary,
                                        ),
                                  ),
                                ),
                                if (offset > 0) ...[
                                  SelectableText(lines.first),
                                  const Divider(),
                                  Text(
                                    l.decisionLabInferred,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ],
                                if (items.isEmpty)
                                  TextButton.icon(
                                    icon: const Icon(Icons.add),
                                    label: Text(l.decisionLabAdd),
                                    onPressed: () => edit(context, key, 0, ''),
                                  ),
                                for (final (i, item) in items.indexed)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          child: SelectableText(
                                            lines[i + offset],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l.decisionLabEditResult,
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            edit(context, key, i, item),
                                      ),
                                    ],
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
