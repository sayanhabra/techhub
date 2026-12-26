import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../data/writing_catalog.dart';
import '../../data/writing_library.dart';
import '../../domain/entities/writing_generation.dart';
import '../../domain/entities/writing_tool.dart';

import '../widgets/content_preview.dart';
import '../widgets/improvement_workspace.dart';
import '../widgets/marketing_preview.dart';
import '../widgets/writing_export_sheet.dart';
import '../widgets/writing_workspace.dart';

class WritingHistoryScreen extends ConsumerWidget {
  const WritingHistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(writingOwnerProvider);
    final l = AppLocalizations.of(context);
    if (owner == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.libraryTitle)),
        body: Center(child: Text(l.libraryLogin)),
      );
    }
    return _OwnerLibrary(key: ValueKey(owner), owner: owner);
  }
}

typedef _OutputDraft = ({String slot, String toolId, String text});
bool _structured(String id) =>
    marketingTools.contains(id) || creativeTools.contains(id);

class _OwnerLibrary extends ConsumerStatefulWidget {
  const _OwnerLibrary({super.key, required this.owner});
  final String owner;
  @override
  ConsumerState<_OwnerLibrary> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<_OwnerLibrary> {
  String query = '', filter = '';
  bool newestFirst = true;
  final search = TextEditingController();
  List<_OutputDraft> outputs = [];
  bool failed = false;
  String get owner => widget.owner;
  bool get active => mounted && ref.read(writingOwnerProvider) == owner;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (active) loadOutputs();
    });
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> loadOutputs() async {
    final tools = writingCatalog(AppLocalizations.of(context), const {});
    final entries = <_OutputDraft>[];
    bool error = false;
    for (final tool in tools) {
      if (!active) return;
      final slot = tool.id == 'content_writer' ? owner : '${tool.id}_$owner';
      if (!ContentDraft.owns(owner, slot)) continue;
      try {
        final data = await ContentDraft.read(slot);
        if (data == null) continue;
        final text = _structured(tool.id)
            ? Map<String, String>.from(jsonDecode(data.body) as Map).entries
                  .where((e) => e.key != 'source_language')
                  .map((e) => e.value)
                  .join('\n\n')
            : [
                if (!{
                  'reply_generator',
                  'professional_message',
                }.contains(tool.id))
                  data.title,
                data.body,
                if (data.alternativeSubject != null) data.alternativeSubject!,
              ].join('\n\n');
        entries.add((slot: slot, toolId: tool.id, text: text));
      } catch (_) {
        error = true;
      }
    }
    if (active) {
      setState(() {
        outputs = entries;
        failed = error;
      });
    }
  }

  Future<void> run(Future<void> Function() action) async {
    if (!active) return;
    try {
      await action();
    } catch (_) {
      if (mounted && active) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).libraryError)),
        );
      }
    }
  }

  Future<void> remove(Future<void> Function() action) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.libraryDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true && active) await run(action);
  }

  Future<void> open(WritingRecord record, WritingTool tool) async {
    if (!active || record.ownerUserId != owner) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          if (ref.watch(writingOwnerProvider) != record.ownerUserId) {
            return Dialog.fullscreen(child: Scaffold(appBar: AppBar()));
          }
          return Dialog.fullscreen(
            child: improvementIds.contains(tool.id)
                ? ImprovementWorkspace(tool: tool, saved: record)
                : WritingWorkspace(tool: tool, saved: record),
          );
        },
      ),
    );
    if (active) await loadOutputs();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final library = ref.watch(writingLibraryProvider);
    if (library == null || library.owner != owner) {
      return const SizedBox.shrink();
    }
    final records = ref.watch(writingRecordsProvider(owner));
    final tools = {for (final t in writingCatalog(l, const {})) t.id: t};
    final locale = MaterialLocalizations.of(context);
    bool matches(String id, String text) =>
        (filter.isEmpty || filter == id) &&
        '${tools[id]?.title} $text'.toLowerCase().contains(query);
    final filtered = (records.value ?? const <WritingRecord>[])
        .where(
          (r) =>
              r.ownerUserId == owner &&
              matches(
                r.toolId,
                '${r.title} ${r.inputText} ${r.outputText ?? ''} ${r.options.values.join(' ')}',
              ),
        )
        .toList()
      ..sort(
        (a, b) => newestFirst
            ? b.updatedAt.compareTo(a.updatedAt)
            : a.updatedAt.compareTo(b.updatedAt),
      );
    final drafts = outputs.where((e) => matches(e.toolId, e.text)).toList();
    Widget export(String text) => IconButton(
      tooltip: l.libraryExport,
      icon: const Icon(Icons.ios_share),
      onPressed: () => showWritingExport(context, ref, owner, text),
    );
    Widget trash(Future<void> Function() action) => IconButton(
      tooltip: l.deleteAction,
      icon: const Icon(Icons.delete_outline),
      onPressed: () => remove(action),
    );
    Widget item(WritingRecord record) {
      final tool = tools[record.toolId];
      final date = record.updatedAt.toLocal();
      final input = [
        record.inputText,
        ...record.options.entries.map((e) => '${e.key} · ${e.value}'),
      ].join('\n');
      return Card(
        child: ExpansionTile(
          key: ValueKey(record.id),
          title: Text(
            record.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${tool?.title ?? record.toolId} · ${record.language.toUpperCase()}\n${locale.formatMediumDate(date)} · ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(date))}',
          ),
          leading: IconButton(
            tooltip: record.favorite ? l.removeFavorite : l.addFavoriteTooltip,
            icon: Icon(
              record.favorite ? Icons.favorite : Icons.favorite_border,
              color: record.favorite
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            onPressed: () =>
                run(() => library.favorite(record.id, !record.favorite)),
          ),
          childrenPadding: const EdgeInsets.all(AppSpacing.md),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.libraryInput, style: Theme.of(context).textTheme.titleSmall),
            SelectableText(input),
            if (record.outputText case final String output) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l.libraryOutput,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              SelectableText(output),
            ],
            const Divider(),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (tool != null)
                  TextButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(record.isDraft ? l.writerEdit : l.libraryOpen),
                    onPressed: () => open(record, tool),
                  ),
                export(record.outputText ?? input),
                trash(() => library.delete(record.id)),
              ],
            ),
          ],
        ),
      );
    }

    Widget saved(_OutputDraft draft) {
      final tool = tools[draft.toolId]!;
      return Card(
        child: ListTile(
          title: Text(tool.title),
          subtitle: Text(
            '${l.libraryOutputDraft} · ${draft.text}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => run(() async {
            if (_structured(tool.id)) {
              await openStructuredDraft(context, draft.slot, tool.id);
            } else {
              await openContentDraft(
                context,
                draft.slot,
                communicationTool:
                    tool.category == WritingCategory.communication
                    ? tool.id
                    : null,
              );
            }
            if (active) await loadOutputs();
          }),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              export(draft.text),
              trash(() async {
                await ContentDraft.delete(draft.slot);
                if (active) await loadOutputs();
              }),
            ],
          ),
        ),
      );
    }

    Widget tab(int index) {
      final rows = filtered
          .where(
            (r) => switch (index) {
              0 => !r.isDraft,
              1 => r.isDraft,
              _ => r.favorite,
            },
          )
          .toList();
      final n = rows.length + (index == 1 ? drafts.length : 0);
      if (records.isLoading && n == 0) {
        return const Center(child: CircularProgressIndicator());
      }
      if (n == 0) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              query.isEmpty && filter.isEmpty ? l.libraryEmpty : l.libraryNone,
            ),
          ),
        );
      }
      return ListView.builder(
        key: PageStorageKey('$owner-$index'),
        itemCount: n,
        itemBuilder: (_, i) =>
            i < rows.length ? item(rows[i]) : saved(drafts[i - rows.length]),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.libraryTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l.libraryHistory),
              Tab(text: l.libraryDrafts),
              Tab(text: l.favorites),
            ],
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: search,
                            decoration: InputDecoration(
                              hintText: l.librarySearch,
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () => setState(() {
                                        search.clear();
                                        query = '';
                                      }),
                                    ),
                            ),
                            onChanged: (v) =>
                                setState(() => query = v.trim().toLowerCase()),
                          ),
                        ),
                        IconButton(
                          tooltip: newestFirst ? 'Newest first' : 'Oldest first',
                          icon: Icon(
                            newestFirst
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                          ),
                          onPressed: () =>
                              setState(() => newestFirst = !newestFirst),
                        ),
                        PopupMenuButton<String>(
                          tooltip: l.libraryFilter,
                          icon: Icon(
                            filter.isEmpty
                                ? Icons.filter_list
                                : Icons.filter_list_alt,
                          ),
                          initialValue: filter,
                          onSelected: (v) => setState(() => filter = v),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: '', child: Text(l.writingAll)),
                            for (final t in tools.values)
                              PopupMenuItem(value: t.id, child: Text(t.title)),
                          ],
                        ),
                      ],
                    ),
                    if (filter.isNotEmpty)
                      InputChip(
                        label: Text(tools[filter]!.title),
                        onDeleted: () => setState(() => filter = ''),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        records.hasError || failed
                            ? l.libraryError
                            : l.libraryLocal,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: TabBarView(children: [tab(0), tab(1), tab(2)]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
