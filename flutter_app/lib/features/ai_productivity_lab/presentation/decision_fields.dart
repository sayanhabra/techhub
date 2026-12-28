import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/decision_grid.dart';
import '../domain/productivity.dart';
import 'plan_labels.dart';

class DecisionFields extends StatefulWidget {
  const DecisionFields({
    super.key,
    required this.tool,
    required this.values,
    required this.grid,
  });
  final ProductivityTool tool;
  final Map<String, TextEditingController> values;
  final DecisionGrid grid;
  @override
  State<DecisionFields> createState() => _DecisionFieldsState();
}

class _DecisionFieldsState extends State<DecisionFields> {
  DecisionGrid get grid => widget.grid;
  bool get matrix => widget.tool == ProductivityTool.decisionMatrix;
  Widget group(bool options, AppLocalizations l) {
    final labels = options ? grid.names : grid.criteria;
    final title = options ? l.decisionLabAlternatives : l.decisionLabCriteria;
    final min = options ? 2 : 1;
    final max = options ? 6 : 8;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final add in [false, true])
              IconButton(
                tooltip:
                    '${add ? l.decisionLabAdd : l.decisionLabRemove} · $title',
                onPressed: labels.length == (add ? max : min)
                    ? null
                    : () => setState(() => grid.resize(options, add)),
                icon: Icon(
                  add ? Icons.add_circle_outline : Icons.remove_circle_outline,
                ),
              ),
          ],
        ),
        for (final (i, name) in labels.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: LayoutBuilder(
              builder: (context, box) {
                final stack =
                    box.maxWidth <
                    MediaQuery.textScalerOf(context).scale(16) * 26;
                final weightWidth = stack ? box.maxWidth : box.maxWidth * .32;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: options || stack
                          ? box.maxWidth
                          : box.maxWidth - weightWidth - 8,
                      child: TextFormField(
                        initialValue: name,
                        maxLengthEnforcement: MaxLengthEnforcement.none,
                        maxLength: 80,
                        decoration: InputDecoration(
                          labelText: '$title ${i + 1}',
                          errorMaxLines: 4,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (v) => setState(() => labels[i] = v),
                        validator: (_) => DecisionGrid.valid(labels, min, max)
                            ? null
                            : l.decisionLabUnique,
                      ),
                    ),
                    if (!options) ...[
                      SizedBox(
                        width: weightWidth,
                        child: TextFormField(
                          initialValue: grid.weights[i].toString(),
                          keyboardType: TextInputType.number,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          maxLength: 3,
                          decoration: InputDecoration(
                            labelText: l.decisionLabWeight,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            final w = v.trim().isEmpty ? 1 : int.tryParse(v);
                            if (w != null && w >= 1 && w <= 100) {
                              setState(() => grid.weights[i] = w);
                            }
                          },
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final n = int.tryParse(v);
                            return n == null || n < 1 || n > 100
                                ? '1–100'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.decisionLabNotice),
        for (final key in planningFields[widget.tool]!) ...[
          const SizedBox(height: 14),
          Builder(
            builder: (_) {
              final optional =
                  quadrants.contains(key) ||
                  const {
                    'market',
                    'constraints',
                    'incident',
                    'factors',
                  }.contains(key);
              return TextFormField(
                controller: widget.values[key],
                minLines: 2,
                maxLines: 5,
                maxLengthEnforcement: MaxLengthEnforcement.none,
                maxLength: optional ? 900 : 2500,
                decoration: InputDecoration(
                  labelText:
                      l.field(key) + (optional ? ' · ${l.planOptional}' : ''),
                  errorMaxLines: 3,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? '').trim().runes.length > (optional ? 900 : 2500)
                    ? l.labFieldSize(optional ? 900 : 2500)
                    : !optional && (v ?? '').trim().isEmpty
                    ? l.planInvalid
                    : null,
              );
            },
          ),
        ],
        if (matrix || widget.tool == ProductivityTool.prosConsAnalyzer)
          group(true, l),
        if (matrix) ...[
          Text(l.decisionLabRule),
          group(false, l),
          ScoreTable(grid, onChanged: () => setState(() {})),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

class ScoreTable extends StatelessWidget {
  const ScoreTable(this.grid, {super.key, required this.onChanged});
  final DecisionGrid grid;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String option(int i) =>
        grid.names[i].trim().isEmpty ? '#${i + 1}' : grid.names[i];
    String criterion(int j) =>
        '${grid.criteria[j].trim().isEmpty ? j + 1 : grid.criteria[j]} · ×${grid.weights[j]}';
    Widget score(int i, int j) => PopupMenuButton<int>(
      tooltip: '${l.decisionLabScore} · ${option(i)} · ${criterion(j)}',
      onSelected: (v) {
        grid.scores[i][j] = v < 0 ? null : v;
        onChanged();
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: -1, child: Text(l.decisionLabClear)),
        for (int n = 0; n <= 10; n++)
          PopupMenuItem(value: n, child: Text('$n')),
      ],
      child: Container(
        constraints: const BoxConstraints(minWidth: 60, minHeight: 48),
        alignment: Alignment.center,
        color: theme.colorScheme.surfaceContainerHighest,
        child: Text(grid.scores[i][j]?.toString() ?? '—'),
      ),
    );
    Widget label(String value, {bool heading = false}) => Semantics(
      header: heading,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Text(
          value,
          style: heading
              ? theme.textTheme.titleSmall
              : theme.textTheme.bodyMedium,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final columns = grid.criteria.length + 2;
        final compact =
            box.maxWidth <
            columns * MediaQuery.textScalerOf(context).scale(16) * 7;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label(l.labUiCompare, heading: true),
            if (compact)
              for (final i in grid.names.asMap().keys) ...[
                const Divider(),
                label(option(i), heading: true),
                for (final j in grid.criteria.asMap().keys)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Expanded(child: label(criterion(j))),
                        SizedBox(width: 72, child: score(i, j)),
                      ],
                    ),
                  ),
                label('${l.decisionLabTotal} · ${grid.display(i)}'),
              ]
            else
              Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder.all(
                  color: theme.colorScheme.outlineVariant,
                ),
                children: [
                  TableRow(
                    children: [
                      label(l.decisionLabAlternatives, heading: true),
                      for (final j in grid.criteria.asMap().keys)
                        label(criterion(j), heading: true),
                      label(l.decisionLabTotal, heading: true),
                    ],
                  ),
                  for (final i in grid.names.asMap().keys)
                    TableRow(
                      children: [
                        label(option(i)),
                        for (final j in grid.criteria.asMap().keys) score(i, j),
                        label(grid.display(i)),
                      ],
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
