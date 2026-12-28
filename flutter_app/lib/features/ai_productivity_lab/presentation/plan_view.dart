import 'plan_editor.dart';
import 'plan_sections.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'plan_store.dart';
import '../data/plan_export.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'labels.dart';
import 'meeting_fields.dart';
import 'plan_labels.dart';
import 'decision_results.dart';
import 'execution_results.dart';
import 'providers.dart';

part 'plan_history.dart';

Future<void> openSavedPlan(
  BuildContext context,
  String owner,
  ProductivityTool tool,
  Json row,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        if (ref.watch(productivityOwnerProvider) != owner) {
          return const SizedBox.shrink();
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: PlanView(
            ProductivityResult(
              row['id'] as String,
              tool,
              row['data'] as Json,
              row['used'] as int,
              row['remaining'] as int,
            ),
            owner,
            saved: true,
          ),
        );
      },
    ),
  );
}

class PlanView extends ConsumerStatefulWidget {
  const PlanView(
    this.result,
    this.owner, {
    this.saved = false,
    this.onEdit,
    super.key,
  });
  final ProductivityResult result;
  final String owner;
  final bool saved;

  final ValueChanged<Json>? onEdit;
  @override
  ConsumerState<PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends ConsumerState<PlanView> {
  ProductivityResult? edited;
  ProductivityResult get result => edited ?? widget.result;
  bool get execution => result.tool.category == ProductivityCategory.execution;
  bool get decision => result.tool.category == ProductivityCategory.decisions;
  String get owner => widget.owner;
  bool get saved => widget.saved;

  @override
  void didUpdateWidget(PlanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result.id != widget.result.id || oldWidget.owner != owner) {
      edited = null;
    }
  }

  String line(
    PlanSection section,
    int index,
    AppLocalizations l,
  ) => switch (section) {
    MeetingRow() => meetingLine(section, index, l),
    Lines(:final items) =>
      items.isEmpty ? l.planNone : items.map((v) => '• $v').join('\n'),
    Slot(:final start, :final end, :final task) => '$start – $end   $task',
    Day(:final date, :final minutes, :final priorities) =>
      '${date.toIso8601String().substring(0, 10)} · $minutes ${l.planMinutes}\n${priorities.join(' · ')}',
    Effort(
      :final task,
      :final role,
      :final dependencies,
      :final low,
      :final high,
      :final criteria,
    ) =>
      [
        '${index + 1}. $task',
        ?role,
        '$low–$high ${l.planMinutes}',
        if (dependencies.isNotEmpty)
          '${l.planDependsOn} · ${dependencies.join(', ')}',
        if (criteria.isNotEmpty)
          '${l.planAcceptance}\n${criteria.map((s) => "• $s").join("\n")}',
      ].join('\n'),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final savedStar = ref.watch(
      savedPlansProvider(owner).select((value) {
        for (final row in value.asData?.value ?? const <Json>[]) {
          if (row['id'] == result.id) {
            return row['favorite'] == true;
          }
        }
        return null;
      }),
    );
    late final sections = execution
        ? executionText(result, l)
        : decision
        ? decisionText(result, l)
        : {
            for (final e in result.sections.entries)
              l.field(e.key): [
                for (final (i, s) in e.value.indexed) line(s, i, l),
              ],
          };
    late final text = [
      l.toolLabel(result.tool),
      if (result.tool == ProductivityTool.sopGenerator) l.executionPolicy,
      if (result.tool == ProductivityTool.workflowOptimizer) l.labManualOnly,
      if (result.tool == ProductivityTool.habitPlanner) l.labGentle,
      if (decision) l.decisionLabNotice,
      if (result.data['_edited'] == true) l.decisionLabEdited,
      if (result.tool.category == ProductivityCategory.meetings)
        l.meetingLabReviewNote,
      for (final e in sections.entries) '${e.key}\n${e.value.join("\n\n")}',
    ].join('\n\n');
    late final export = PlanExport(result, text);
    Future<void> action(String name) async {
      if (!mounted || owner != ref.read(productivityOwnerProvider)) return;
      try {
        switch (name) {
          case 'favorite':
            await ref.read(planStoreProvider(owner)).toggle(result.id);
          case 'save':
            await ref.read(planStoreProvider(owner)).save({
              'id': result.id,
              'time': DateTime.now().toUtc().toIso8601String(),
              'title': result.tool == ProductivityTool.habitPlanner
                  ? result.data['starting_action']
                  : result.tool == ProductivityTool.workflowOptimizer
                  ? result.data['overview']
                  : decision ||
                        execution ||
                        result.tool.category == ProductivityCategory.meetings
                  ? l.toolLabel(result.tool)
                  : sections.values.first.first.split('\n').first,
              'tool': result.tool.id,
              'data': historySnapshot(result),
              'used': result.used,
              'remaining': result.remaining,
            });

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    execution
                        ? l.executionSaved
                        : decision
                        ? l.decisionLabSavedAnalysis
                        : l.planSaved,
                  ),
                ),
              );
            }
          case 'copy':
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l.labUiCopied)));
            }
          case 'share':
            final box = context.findRenderObject() as RenderBox;
            await SharePlus.instance.share(
              ShareParams(
                text: text,
                sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
              ),
            );
          default:
            final bytes = await export.bytes(name);
            if (!context.mounted ||
                ref.read(productivityOwnerProvider) != owner) {
              return;
            }
            await FilePicker.saveFile(
              fileName: '${result.tool.id}_${result.id}.$name',
              mimeType: export.mime(name),
              bytes: bytes,
            );
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                name == "save" ? l.labStoreStorage : l.productivityError,
              ),
            ),
          );
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result.tool.category == ProductivityCategory.meetings)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(l.meetingLabReviewNote),
          ),
        if (execution) ...[
          Text(l.executionLocal),
          if (result.tool == ProductivityTool.workflowOptimizer)
            Text(l.labManualOnly),
          if (result.tool == ProductivityTool.habitPlanner) Text(l.labGentle),
          if (result.tool == ProductivityTool.sopGenerator)
            Text(l.executionPolicy),
        ],
        if (decision) ...[Text(l.decisionLabNotice)],
        Text(
          result.data['_edited'] == true
              ? l.decisionLabEdited
              : l.labStoreOriginal,
        ),
        Text(l.labStoreLocal),
        if (!saved)
          Text(
            '${l.planUsed} · ${result.used}    ${l.planRemaining} · ${result.remaining}',
          ),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: () => action('save'),
              label: Text(l.save),
            ),
            if (savedStar != null)
              IconButton(
                tooltip: savedStar ? l.labStoreUnstar : l.labStoreStar,
                icon: Icon(savedStar ? Icons.star : Icons.star_border),
                onPressed: () => action('favorite'),
              ),
            TextButton.icon(
              icon: const Icon(Icons.copy),
              onPressed: () => action('copy'),
              label: Text(l.copyAction),
            ),
            TextButton.icon(
              icon: const Icon(Icons.share),
              onPressed: () => action('share'),
              label: Text(l.shareAction),
            ),
            PopupMenuButton<String>(
              tooltip: l.planExport,
              onSelected: action,
              itemBuilder: (_) => [
                for (final format in [
                  'txt',
                  'json',
                  if (export.csv) 'csv',
                  'docx',
                  'pdf',
                ])
                  PopupMenuItem(
                    value: format,
                    enabled: format != 'pdf' || export.pdf,
                    child: Text(
                      format == 'pdf' && !export.pdf
                          ? l.libraryPdf
                          : format == 'csv'
                          ? 'CSV · ${export.table == 'scores' ? l.labUiCompare : l.field(export.table!)}'
                          : format.toUpperCase(),
                    ),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(l.planExport),
              ),
            ),
          ],
        ),
        if (execution)
          ExecutionPanels(result, (data) {
            final next = ProductivityResult(
              result.id,
              result.tool,
              {...data, '_edited': true},
              result.used,
              result.remaining,
            );
            setState(() => edited = next);
          })
        else if (decision)
          DecisionPanels(result, (data) {
            final next = ProductivityResult(
              result.id,
              result.tool,
              {...data, '_edited': true},
              result.used,
              result.remaining,
            );
            setState(() => edited = next);
            widget.onEdit?.call(next.data);
          })
        else ...[
          PlanEditor(
            result,
            (data) => setState(
              () => edited = ProductivityResult(
                result.id,
                result.tool,
                data,
                result.used,
                result.remaining,
              ),
            ),
          ),
          PlanSections(result),
        ],
      ],
    );
  }
}
