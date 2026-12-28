import 'package:flutter/services.dart';
import 'plan_store.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show guestOwnerUserId;
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';
import 'meeting_fields.dart';
import 'plan_labels.dart';
import 'decision_fields.dart';
import 'execution_fields.dart';
import '../domain/decision_grid.dart';
import 'providers.dart';
import 'plan_view.dart';

part 'planning_drafts.dart';

class PlanningForm extends ConsumerStatefulWidget {
  const PlanningForm({required this.tool, required this.owner, super.key});
  final ProductivityTool tool;
  final String owner;
  @override
  ConsumerState<PlanningForm> createState() => _PlanningState();
}

class _PlanningState extends ConsumerState<PlanningForm> {
  ProductivityResult? previous;
  // Keep the submitted inputs in memory only. An unfinished edit must never
  // become the payload of a regeneration from the previous result.
  ProductivityRequest? lastSuccess;
  bool editing = false;
  final advanced = ExpansibleController();
  bool isExtra(String key) =>
      optional.contains(key) ||
      (key == 'deadline' && widget.tool == ProductivityTool.taskBreakdown);
  final grid = DecisionGrid();
  final priorityTasks = <Json>[
    {'importance': 'medium'},
  ];
  final form = GlobalKey<FormState>();
  int draftRevision = 0;
  void applyDraft(VoidCallback update) => setState(() {
    update();
    draftRevision++;
  });
  final values = <String, TextEditingController>{};
  final hours = List<int>.filled(7, 0);
  final busy = <Map<String, String>>[];
  static const dates = {'date', 'week', 'target', 'deadline'};
  static const optional = {
    'budget',
    'commitments',
    'constraints',
    'stack',
    'break_minutes',
    'busy',
  };
  String level = 'standard';
  String? problem;
  String? pendingId;
  String? preferredLanguage;
  late final fields = planningFields[widget.tool]!;
  String iso(DateTime d) => d.toIso8601String().substring(0, 10);
  @override
  void initState() {
    super.initState();
    for (final key in fields) {
      values[key] = TextEditingController(
        text: switch (key) {
          'date' || 'week' => iso(DateTime.now()),
          'team' => '1',
          'duration' => '30',
          'available_minutes' => '10',
          'focus_minutes' => '25',
          'rest_minutes' => '5',
          'detail' => 'standard',
          'start' => '09:00',
          'end' => '17:00',
          _ => '',
        },
      );
    }
  }

  @override
  void dispose() {
    for (final value in values.values) {
      value.dispose();
    }
    advanced.dispose();
    super.dispose();
  }

  String read(String key) => values[key]!.text.trim();
  Future<String?> clock(String value) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(value.substring(0, 2)),
        minute: int.parse(value.substring(3)),
      ),
    );
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> pick(String key) async {
    String? result;
    if (dates.contains(key)) {
      final day = await showDatePicker(
        context: context,
        initialDate: DateTime.tryParse(read(key)) ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100, 12, 31),
      );
      if (day != null) result = iso(day);
    } else {
      result = await clock(read(key));
    }
    if (mounted && result != null) setState(() => values[key]!.text = result!);
  }

  Widget input(String key, AppLocalizations l) {
    final opt =
        optional.contains(key) ||
        key == 'deadline' && widget.tool == ProductivityTool.taskBreakdown;
    final label =
        (widget.tool == ProductivityTool.timeBlockPlanner
            ? switch (key) {
                'busy' => l.executionBlocked,
                'break_minutes' => l.executionBreakTotal,
                _ => l.field(key),
              }
            : l.field(key)) +
        (opt ? ' · ${l.planOptional}' : '');
    if (key == 'granularity') {
      return DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: level,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final choice in ['coarse', 'standard', 'fine'])
            DropdownMenuItem(value: choice, child: Text(l.field(choice))),
        ],
        onChanged: (value) => setState(() => level = value!),
      );
    }
    if (key == 'hours') {
      final start = DateTime.parse(read('week'));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          for (int i = 0; i < 7; i++)
            Row(
              children: [
                Expanded(
                  child: Text(
                    MaterialLocalizations.of(context).formatMediumDate(
                      DateTime(start.year, start.month, start.day + i),
                    ),
                  ),
                ),
                DropdownButton<int>(
                  value: hours[i],
                  items: [
                    for (var h = 0; h <= 24; h++)
                      DropdownMenuItem(value: h, child: Text('$h')),
                  ],
                  onChanged: (h) => setState(() => hours[i] = h!),
                ),
              ],
            ),
        ],
      );
    }
    if (key == 'busy') {
      return Column(
        children: [
          for (final b in busy)
            ListTile(
              title: Text("${b['start']} – ${b['end']}"),
              trailing: IconButton(
                tooltip: l.deleteAction,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => busy.remove(b)),
              ),
            ),
          OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: Text(label),
            onPressed: busy.length >= 12
                ? null
                : () async {
                    final a = await clock(read('start'));
                    if (!mounted || a == null) return;
                    final b = await clock(read('end'));
                    if (mounted && b != null) {
                      setState(() => busy.add({'start': a, 'end': b}));
                    }
                  },
          ),
        ],
      );
    }
    final picker = dates.contains(key) || key == 'start' || key == 'end';
    final number = key == 'team' || key == 'break_minutes';
    return TextFormField(
      controller: values[key],
      readOnly: picker,
      onTap: picker ? () => pick(key) : null,
      keyboardType: number ? TextInputType.number : TextInputType.multiline,
      minLines: picker || number || key == 'name' ? 1 : 2,
      maxLines: picker || number ? 1 : 6,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      maxLength: picker
          ? null
          : number
          ? 3
          : key == 'name'
          ? 240
          : opt
          ? 800
          : 2500,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
        suffixIcon: picker
            ? (opt && read(key).isNotEmpty
                  ? IconButton(
                      tooltip: l.deleteAction,
                      onPressed: () => setState(() => values[key]!.clear()),
                      icon: const Icon(Icons.close),
                    )
                  : Icon(
                      dates.contains(key)
                          ? Icons.calendar_month
                          : Icons.schedule,
                    ))
            : null,
      ),
      validator: (_) {
        final v = read(key);
        final maxChars = number
            ? 3
            : key == 'name'
            ? 240
            : opt
            ? 800
            : 2500;
        if (v.runes.length > maxChars) {
          return l.labFieldSize(maxChars);
        }
        if (v.isEmpty) return opt ? null : l.planInvalid;
        if (number) {
          final n = int.tryParse(v);
          if (n == null ||
              (key == 'team' ? (n < 1 || n > 50) : (n < 0 || n > 720))) {
            return l.planInvalid;
          }
        }
        if ((key == 'target' || key == 'deadline') &&
            v.compareTo(iso(DateTime.now().toUtc())) < 0) {
          return l.planInvalid;
        }
        return null;
      },
    );
  }

  bool possible() {
    if (fields.contains('hours')) return hours.any((h) => h > 0);
    if (!fields.contains('busy')) return true;
    int minute(String t) =>
        int.parse(t.substring(0, 2)) * 60 + int.parse(t.substring(3));
    var cursor = minute(read('start'));
    final end = minute(read('end'));
    var free = end - cursor;
    for (final b in [
      ...busy,
    ]..sort((a, b) => a['start']!.compareTo(b['start']!))) {
      final a = minute(b['start']!), z = minute(b['end']!);
      if (a < cursor || z <= a || z > end) return false;
      cursor = z;
      free -= z - a;
    }
    return free > (int.tryParse(read('break_minutes')) ?? 0);
  }

  Future<void> submit(
    ProductivityCatalog catalog,
    int cost, {
    bool regenerate = false,
  }) async {
    final provider = productivityRunProvider(widget.tool);
    if (ref.read(provider).isLoading) return;
    if (regenerate || previous != null) {
      final l = AppLocalizations.of(context);
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.planAgain),
          scrollable: true,
          content: Text(
            '${l.labUiSaveBefore}\n${l.planInfo}\n${l.visionEstimateLabel} · $cost',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.planAgain),
            ),
          ],
        ),
      );
      if (!mounted || proceed != true || ref.read(provider).isLoading) return;
    }
    if (!regenerate && !form.currentState!.validate()) {
      advanced.expand();
      setState(() {
        editing = true;
        problem = 'fields';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    if (!regenerate && !possible()) {
      setState(() => problem = 'overlap');
      return;
    }
    final snapshot = regenerate ? lastSuccess : null;
    if (regenerate && snapshot == null) {
      setState(() => editing = true);
      return;
    }
    final inputs =
        snapshot?.inputs ??
        <String, dynamic>{
          if (widget.tool == ProductivityTool.priorityMatrix)
            'tasks': [for (final row in priorityTasks) Json.of(row)],
          if (widget.tool == ProductivityTool.decisionMatrix ||
              widget.tool == ProductivityTool.prosConsAnalyzer)
            ...grid.inputs(widget.tool == ProductivityTool.decisionMatrix),
          for (final key in fields)
            if (read(key).isNotEmpty ||
                {'hours', 'busy', 'granularity'}.contains(key))
              key: switch (key) {
                'days' => read(key).split(',').map(int.parse).toList(),
                'available_minutes' ||
                'focus_minutes' ||
                'rest_minutes' ||
                'duration' ||
                'team' ||
                'break_minutes' => int.parse(read(key)),
                'hours' => List.of(hours),
                'busy' => List.of(busy),
                'granularity' => level,
                _ => read(key),
              },
        };
    final language =
        snapshot?.language ??
        preferredLanguage ??
        Localizations.localeOf(context).languageCode;
    final request = ProductivityRequest(
      requestId: pendingId ?? newPlanId(),
      tool: widget.tool,
      language: language,
      inputs: jsonDecode(jsonEncode(inputs)) as Json,
      expectedCredits: cost,
    );
    final config = catalog.tools.singleWhere((t) => t.tool == widget.tool);
    final tasks = inputs['tasks'];
    if (config.taskLines != null &&
        tasks is String &&
        tasks
                .split(RegExp(r'[\n\r\v\f\x1c-\x1e\x85\u2028\u2029]'))
                .where((line) => line.trim().isNotEmpty)
                .length >
            config.taskLines!) {
      setState(() => problem = 'task_lines');
      return;
    }
    final anchor =
        inputs['date'] ??
        inputs['week'] ??
        inputs['target'] ??
        inputs['deadline'];
    if (anchor is String && config.horizonDays != null) {
      final now = DateTime.now().toUtc();
      final today = DateTime.utc(now.year, now.month, now.day);
      final chosen = DateTime.parse('${anchor}T00:00:00Z');
      if (chosen.difference(today).inDays.abs() > config.horizonDays!) {
        setState(() => problem = 'horizon');
        return;
      }
    }
    if (request.length > config.effectiveLimit(catalog.inputLimit)) {
      setState(() => problem = 'too_long');
      return;
    }
    setState(() {
      problem = null;
      pendingId = request.requestId;
    });
    try {
      await ref.read(provider.notifier).submit(request);
      if (!mounted) return;
      final state = ref.read(provider);
      if (state.asData?.value != null) {
        setState(() {
          pendingId = null;
          previous = state.asData!.value;
          lastSuccess = request;
          editing = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Scrollable.ensureVisible(context, alignment: 0);
        });
      }
      if (state.error == 409) ref.invalidate(productivityCatalogProvider);
    } catch (_) {
      if (mounted) setState(() => problem = 'unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final catalogState = ref.watch(productivityCatalogProvider);
    final catalog = catalogState.asData?.value;
    final config = catalog?.tools.singleWhere((t) => t.tool == widget.tool);
    final run = ref.watch(productivityRunProvider(widget.tool));
    final result = editing ? null : run.asData?.value ?? previous;
    final showForm = result == null;
    final guest = widget.owner == guestOwnerUserId;
    final balanceAsync = guest
        ? null
        : ref.watch(productivityBalanceProvider(widget.owner));
    final availableBalance = balanceAsync?.asData?.value;
    final cost = config?.credits;
    final insufficientCredits =
        !guest &&
        availableBalance != null &&
        cost != null &&
        availableBalance < cost;
    final message = problem != null
        ? problem == 'fields'
              ? l.labUiCheck
              : switch (problem) {
                  'task_lines' =>
                    config?.taskLines == null
                        ? l.planInvalid
                        : l.labTaskLines(config!.taskLines!),
                  'horizon' =>
                    config?.horizonDays == null
                        ? l.planInvalid
                        : l.labDateRange(config!.horizonDays!),
                  'too_long' =>
                    catalog == null || config == null
                        ? l.planTooLong
                        : l.labInputSize(
                            config.effectiveLimit(catalog.inputLimit),
                          ),
                  _ => l.field(problem!),
                }
        : run.hasError
        ? switch (run.error) {
            400 || 422 => l.planInvalid,
            401 => l.visionCreditsSignIn,
            402 => l.planLimit,
            403 => l.planUnavailable,
            409 => l.planDuplicate,
            429 => l.planLimit,
            501 => l.planUnavailable,
            502 => l.planFailed,
            _ => l.planFailed,
          }
        : insufficientCredits
        ? l.planLimit
        : null;
    return PopScope(
      canPop: !run.isLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!guest) PlanHistory(widget.owner, widget.tool),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              showForm ? l.labUiInputs : l.labUiResult,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 16),
          Offstage(
            offstage: !showForm,
            child: ExcludeFocus(
              excluding: !showForm || run.isLoading,
              child: IgnorePointer(
                ignoring: run.isLoading,
                child: Form(
                  key: form,
                  child: Column(
                    key: ValueKey(draftRevision),
                    children: [
                      if (!guest && targetField != null) draftControls(l),
                      if (widget.tool.category ==
                          ProductivityCategory.execution)
                        ExecutionFields(
                          tool: widget.tool,
                          values: values,
                          tasks: priorityTasks,
                          sharedInput: input,
                        )
                      else if (widget.tool.category ==
                          ProductivityCategory.decisions)
                        DecisionFields(
                          tool: widget.tool,
                          values: values,
                          grid: grid,
                        )
                      else if (widget.tool.category ==
                          ProductivityCategory.meetings)
                        MeetingFields(tool: widget.tool, values: values)
                      else
                        for (final key in fields.where((k) => !isExtra(k)))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: input(key, l),
                          ),
                      ExpansionTile(
                        controller: advanced,
                        maintainState: true,
                        tilePadding: EdgeInsets.zero,
                        title: Text(l.labUiAdvanced),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue:
                                  preferredLanguage ??
                                  Localizations.localeOf(context).languageCode,
                              decoration: InputDecoration(
                                labelText: l.meetingLabLanguage,
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'en',
                                  child: Text(l.labUiEn),
                                ),
                                DropdownMenuItem(
                                  value: 'bn',
                                  child: Text(l.labUiBn),
                                ),
                                DropdownMenuItem(
                                  value: 'hi',
                                  child: Text(l.labUiHi),
                                ),
                              ],
                              onChanged: (v) => preferredLanguage = v,
                            ),
                          ),
                          if (widget.tool.category ==
                              ProductivityCategory.planning)
                            for (final key in fields.where(isExtra))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: input(key, l),
                              ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Offstage(
            offstage: !editing || previous == null,
            child: TextButton(
              onPressed: run.isLoading
                  ? null
                  : () => setState(() {
                      editing = false;
                      problem = null;
                    }),
              child: Text(l.labUiBack),
            ),
          ),
          if ((run.asData?.value ?? previous) != null) ...[
            Offstage(
              offstage: showForm,
              child: IgnorePointer(
                ignoring: run.isLoading,
                child: PlanView(
                  run.asData?.value ?? previous!,
                  widget.owner,
                  key: ValueKey((run.asData?.value ?? previous!).id),
                  onEdit: (updated) {
                    if (widget.tool == ProductivityTool.decisionMatrix) {
                      final revised = DecisionGrid.fromJson(updated);
                      lastSuccess?.inputs['scores'] = revised.scores;
                      if (listEquals(grid.names, revised.names) &&
                          listEquals(grid.criteria, revised.criteria)) {
                        grid.scores.replaceRange(
                          0,
                          grid.scores.length,
                          DecisionGrid.fromJson(updated).scores,
                        );
                      }
                    }
                  },
                ),
              ),
            ),
            if (!showForm)
              TextButton.icon(
                icon: const Icon(Icons.edit),
                label: Text(l.planEdit),
                onPressed: run.isLoading
                    ? null
                    : () => setState(() {
                        previous = result;
                        editing = true;
                        problem = null;
                      }),
              ),
          ],
          if (message != null)
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (run.isLoading)
            Semantics(liveRegion: true, child: Text(l.labUiLoading)),
          if (run.isLoading || catalogState.isLoading)
            ClipRRect(
              borderRadius: AppRadii.chip,
              child: LinearProgressIndicator(
                minHeight: 5,
                color: AppModuleColors.of(AppModule.productivityLab).primary,
                backgroundColor: context.techHubColors.surfaceVariant,
                semanticsLabel: run.isLoading ? l.labUiLoading : l.loading,
              ),
            )
          else if (guest)
            FilledButton(
              onPressed: () => context.push(AppRoutes.login),
              child: Text(l.signIn),
            )
          else if (config?.available != true ||
              cost == null ||
              catalog == null) ...[
            Text(l.planUnavailable),
            TextButton(
              onPressed: () => ref.invalidate(productivityCatalogProvider),
              child: Text(l.retry),
            ),
          ] else ...[
            const SizedBox(height: 16),
            Text(l.planInfo),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TechHubBadge(
                  label: '${l.visionEstimateLabel} · $cost',
                  variant: TechHubBadgeVariant.module,
                  module: AppModule.productivityLab,
                  icon: Icons.bolt_rounded,
                ),
                if (availableBalance != null)
                  Text(
                    '${l.visionCreditsLabel} · $availableBalance',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: insufficientCredits
                          ? Theme.of(context).colorScheme.error
                          : context.techHubColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
              icon: Icon(
                run.hasError || !showForm
                    ? Icons.refresh
                    : Icons.auto_awesome_outlined,
              ),
              onPressed: insufficientCredits
                  ? null
                  : () => submit(catalog, cost, regenerate: !showForm),
              label: Text(
                run.hasError
                    ? l.retry
                    : showForm
                    ? l.labUiSubmit
                    : l.planAgain,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
