part of 'planning_form.dart';

extension _DraftControls on _PlanningState {
  String? get targetField => switch (widget.tool) {
    ProductivityTool.meetingSummary ||
    ProductivityTool.actionItemExtractor => 'notes',
    ProductivityTool.goalPlanner => 'goal',
    ProductivityTool.weeklyPlanner => 'goals',
    ProductivityTool.dailyPlanner => 'tasks',
    ProductivityTool.taskBreakdown => 'description',
    ProductivityTool.projectPlanner => 'objective',
    _ => null,
  };
  void notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  bool get signedIn =>
      mounted &&
      widget.owner != guestOwnerUserId &&
      ref.read(productivityOwnerProvider) == widget.owner;
  Future<void> pasteInput(AppLocalizations l) async {
    final field = targetField!;
    try {
      final text =
          (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
      if (!mounted || !signedIn) return;
      if (text.isEmpty ||
          text.runes.length > (field == 'notes' ? 5600 : 2500)) {
        notice(l.labStorePasteError);
        return;
      }
      if (read(field).isNotEmpty &&
          !await confirmPlanChange(context, l.labStoreReplace, l.planEdit)) {
        return;
      }
      if (signedIn) values[field]!.text = text;
    } catch (_) {
      if (signedIn) notice(l.labStorePasteError);
    }
  }

  Json snapshotDraft() => {
    'fields': {for (final e in values.entries) e.key: e.value.text},
    'hours': List.of(hours),
    'busy': [for (final item in busy) Map.of(item)],
    'level': level,
    'language': preferredLanguage,
  };
  Future<void> saveDraft(AppLocalizations l, {bool remove = false}) async {
    if (!await confirmPlanChange(
          context,
          remove ? l.labStoreRemove : l.labStoreDraftHint,
          remove ? l.deleteAction : l.save,
        ) ||
        !signedIn) {
      return;
    }
    try {
      await ref
          .read(planStoreProvider(widget.owner))
          .draft(widget.tool, remove ? null : snapshotDraft());
      if (signedIn && !remove) notice(l.labStoreDraftSaved);
    } catch (_) {
      if (signedIn) notice(l.labStoreStorage);
    }
  }

  Future<void> restoreDraft(Json data, AppLocalizations l) async {
    if (!await confirmPlanChange(
          context,
          l.labStoreReplace,
          l.labStoreRestore,
        ) ||
        !signedIn) {
      return;
    }
    try {
      final restored = Map<String, String>.from(data['fields'] as Map);
      final h = List<int>.from(data['hours'] as List);
      final slots = [
        for (final b in data['busy'] as List)
          Map<String, String>.from(b as Map),
      ];
      final granularity = data['level'] as String;
      final language = data['language'] as String?;
      if (h.length != 7 ||
          h.any((v) => v < 0 || v > 24) ||
          !{'fine', 'standard', 'coarse'}.contains(granularity) ||
          !{null, 'en', 'bn', 'hi'}.contains(language) ||
          !restored.keys.toSet().containsAll(fields) ||
          slots.length > 12 ||
          slots.any((b) => b['start'] == null || b['end'] == null)) {
        throw const FormatException();
      }
      for (final key in fields) {
        if ({'week', 'date'}.contains(key) &&
            DateTime.tryParse(restored[key]!) == null) {
          throw const FormatException();
        }
        if ({'start', 'end'}.contains(key) &&
            !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(restored[key]!)) {
          throw const FormatException();
        }
      }
      applyDraft(() {
        for (final entry in values.entries) {
          entry.value.text = restored[entry.key]!;
        }
        hours.setAll(0, h);
        busy
          ..clear()
          ..addAll(slots);
        level = granularity;
        preferredLanguage = language;
        problem = null;
      });
    } catch (_) {
      notice(l.labStoreStorage);
    }
  }

  Widget draftControls(AppLocalizations l) {
    final planning = widget.tool.category == ProductivityCategory.planning;
    final drafts = planning
        ? ref.watch(planningDraftsProvider(widget.owner))
        : null;
    final draft = drafts?.asData?.value[widget.tool.id] as Json?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (targetField != null) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.content_paste),
            onPressed: () => pasteInput(l),
            label: Text(
              planning
                  ? l.labStoreWriting
                  : widget.tool == ProductivityTool.meetingSummary
                  ? l.labStoreDocs
                  : l.labStoreVision,
            ),
          ),
          Text(l.labStoreReview),
          const SizedBox(height: 12),
        ],
        if (planning)
          Wrap(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.save_outlined),
                label: Text(l.labStoreSaveDraft),
                onPressed: () => saveDraft(l),
              ),
              if (drafts!.hasError) ...[
                Text(l.labStoreStorage),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(planningDraftsProvider(widget.owner)),
                  child: Text(l.retry),
                ),
              ],
              if (draft != null) ...[
                TextButton(
                  onPressed: () => restoreDraft(draft, l),
                  child: Text(l.labStoreRestore),
                ),
                IconButton(
                  tooltip: l.labStoreRemove,
                  onPressed: () => saveDraft(l, remove: true),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ],
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}
