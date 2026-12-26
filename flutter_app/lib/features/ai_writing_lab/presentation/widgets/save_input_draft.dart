import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_generation.dart';
import '../../data/writing_library.dart';

class SaveInputDraft extends ConsumerStatefulWidget {
  const SaveInputDraft({
    super.key,
    required this.buildRequest,
    required this.enabled,
    this.draftId,
  });
  final WritingRequest Function() buildRequest;
  final String? draftId;
  final bool enabled;
  @override
  ConsumerState<SaveInputDraft> createState() => _SaveInputDraftState();
}

class _SaveInputDraftState extends ConsumerState<SaveInputDraft> {
  String? saved;
  bool saving = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final library = ref.watch(writingLibraryProvider);
    if (library == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: l.librarySave,
      icon: const Icon(Icons.save_outlined),
      onPressed: !widget.enabled || saving
          ? null
          : () async {
              final request = widget.buildRequest();
              setState(() => saving = true);
              var message = l.writerSaved;
              try {
                final id = widget.draftId ?? saved;
                await library.save(request, draftId: id);
                saved = id ?? request.requestId;
              } catch (_) {
                message = l.writerError;
              }
              if (!context.mounted) return;
              setState(() => saving = false);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
            },
    );
  }
}
