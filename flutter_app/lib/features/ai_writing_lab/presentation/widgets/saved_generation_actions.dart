import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../data/writing_library.dart';
import 'writing_export_sheet.dart';

/// These actions apply to the immutable generation, not later local edits.
class SavedGenerationActions extends ConsumerWidget {
  const SavedGenerationActions({super.key, required this.generationId});
  final String generationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(writingLibraryProvider);
    if (library == null) return const SizedBox.shrink();
    final row = ref
        .watch(writingRecordsProvider(library.owner))
        .value
        ?.where(
          (e) =>
              e.ownerUserId == library.owner &&
              e.id == generationId &&
              !e.isDraft,
        )
        .firstOrNull;
    if (row == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            l.libraryOutput,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: row.favorite ? l.removeFavorite : l.addFavoriteTooltip,
          icon: Icon(row.favorite ? Icons.favorite : Icons.favorite_border),
          onPressed: () async {
            try {
              await library.favorite(row.id, !row.favorite);
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l.libraryError)));
              }
            }
          },
        ),
        IconButton(
          tooltip: l.libraryExport,
          icon: const Icon(Icons.ios_share),
          onPressed: () =>
              showWritingExport(context, ref, library.owner, row.outputText!),
        ),
      ],
    );
  }
}
