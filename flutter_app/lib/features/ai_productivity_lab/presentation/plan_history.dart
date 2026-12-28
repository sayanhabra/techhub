part of 'plan_view.dart';

Future<bool> confirmPlanChange(
  BuildContext context,
  String message,
  String action,
) async {
  final l = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

class RecentSavedPlans extends StatelessWidget {
  const RecentSavedPlans(this.owner, {super.key});
  final String owner;
  @override
  Widget build(BuildContext context) => _PlanList(owner, preview: true);
}

class PlanHistory extends StatelessWidget {
  const PlanHistory(this.owner, this.tool, {super.key});
  final String owner;
  final ProductivityTool tool;
  @override
  Widget build(BuildContext context) => _HistoryButton(owner, tool: tool);
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton(this.owner, {this.tool});
  final String owner;
  final ProductivityTool? tool;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: const Icon(Icons.history),
    label: Text(AppLocalizations.of(context).planHistory),
    onPressed: () => Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => _PlanList(owner, initial: tool)),
    ),
  );
}

class _PlanList extends ConsumerStatefulWidget {
  const _PlanList(this.owner, {this.initial, this.preview = false});
  final String owner;
  final bool preview;
  final ProductivityTool? initial;
  @override
  ConsumerState<_PlanList> createState() => _PlanListState();
}

class _PlanListState extends ConsumerState<_PlanList> {
  String query = '';
  late ProductivityTool? filter = widget.initial;
  bool starred = false, oldest = false;
  String get owner => widget.owner;
  bool get preview => widget.preview;
  Future<void> mutate(Future<void> Function(PlanStore) update) async {
    if (!mounted || ref.read(productivityOwnerProvider) != owner) return;

    try {
      await update(ref.read(planStoreProvider(owner)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).labStoreStorage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (ref.watch(productivityOwnerProvider) != owner) {
      return preview
          ? const SizedBox.shrink()
          : Scaffold(
              appBar: AppBar(),
              body: Center(child: Text(l.visionCreditsSignIn)),
            );
    }
    final provider = savedPlansProvider(owner);
    final asyncRows = ref.watch(provider);
    final rows = asyncRows.asData?.value ?? const <Json>[];
    final shown =
        rows.where((row) {
          final tool = ProductivityTool.byId[row['tool']]!;
          return (filter == null || filter == tool) &&
              (!starred || row['favorite'] == true) &&
              (query.isEmpty ||
                  [
                    l.toolLabel(tool),
                    row['title'],
                    ..._content(row['data']),
                  ].join(' ').toLowerCase().contains(query));
        }).toList()..sort(
          (a, b) =>
              DateTime.parse(a['time']).compareTo(DateTime.parse(b['time'])) *
              (oldest ? 1 : -1),
        );
    Widget tile(Json row) {
      final tool = ProductivityTool.byId[row['tool']]!;
      final favorite = row['favorite'] == true;
      final when = DateTime.parse(row['time']).toLocal();
      final material = MaterialLocalizations.of(context);
      final title = row['title'] as String;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.toolLabel(tool)),
            subtitle: Text(
              [
                if (title != l.toolLabel(tool)) title.replaceAll('\n', ' '),
                material.formatMediumDate(when),
                material.formatTimeOfDay(TimeOfDay.fromDateTime(when)),
                if (row['data']['_edited'] == true) l.decisionLabEdited,
              ].join(' · '),
              maxLines: preview ? 3 : null,
              overflow: preview ? TextOverflow.ellipsis : null,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openSavedPlan(context, owner, tool, row),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              IconButton(
                tooltip: favorite ? l.labStoreUnstar : l.labStoreStar,
                icon: Icon(favorite ? Icons.star : Icons.star_border),
                onPressed: () =>
                    mutate((store) => store.toggle(row['id'] as String)),
              ),
              if (!preview)
                IconButton(
                  tooltip: l.deleteAction,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (await confirmPlanChange(
                      context,
                      l.labStoreDelete,
                      l.deleteAction,
                    )) {
                      await mutate(
                        (store) => store.change(
                          (list) =>
                              list.removeWhere((r) => r['id'] == row['id']),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
          const Divider(),
        ],
      );
    }

    final children = <Widget>[
      if (preview)
        Semantics(
          header: true,
          child: Text(
            l.labUiSaved,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        )
      else ...[
        TextField(
          decoration: InputDecoration(
            labelText: l.labStoreFind,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => query = v.toLowerCase().trim()),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: filter?.id ?? '',
          items: [
            DropdownMenuItem(value: '', child: Text(l.labStoreTools)),
            for (final t in ProductivityTool.values)
              DropdownMenuItem(value: t.id, child: Text(l.toolLabel(t))),
          ],
          onChanged: (id) => setState(() => filter = ProductivityTool.byId[id]),
        ),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: Text(l.favorites),
              selected: starred,
              onSelected: (v) => setState(() => starred = v),
            ),
            ActionChip(
              avatar: const Icon(Icons.sort),
              label: Text(oldest ? l.labStoreOld : l.labStoreNew),
              onPressed: () => setState(() => oldest = !oldest),
            ),
            if (rows.isNotEmpty || asyncRows.hasError)
              TextButton(
                onPressed: () async {
                  if (await confirmPlanChange(
                    context,
                    l.labStoreClear,
                    l.clearHistoryAction,
                  )) {
                    await mutate((store) => store.clear());
                  }
                },
                child: Text(l.clearHistoryAction),
              ),
          ],
        ),
        Text(l.labStoreLocal),
      ],
      if (asyncRows.isLoading)
        const LinearProgressIndicator()
      else if (asyncRows.hasError) ...[
        Text(l.labStoreStorage),
        TextButton(
          onPressed: () => ref.invalidate(provider),
          child: Text(l.retry),
        ),
      ] else if (shown.isEmpty)
        Text(rows.isEmpty ? l.labUiEmpty : l.noResultsTitle)
      else
        for (final row in shown.take(preview ? 3 : 20)) tile(row),
      if (preview) _HistoryButton(owner),
    ];
    if (preview) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.planHistory)),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: children),
      ),
    );
  }

  Iterable<String> _content(dynamic value) sync* {
    if (value is String) {
      yield value;
    } else if (value is List) {
      for (final child in value) {
        yield* _content(child);
      }
    } else if (value is Map) {
      for (final child in value.values) {
        yield* _content(child);
      }
    }
  }
}
