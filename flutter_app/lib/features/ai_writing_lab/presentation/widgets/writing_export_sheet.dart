import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../data/writing_export.dart';
import '../../data/writing_library.dart';

Future<void> showWritingExport(
  BuildContext context,
  WidgetRef ref,
  String owner,
  String text,
) async {
  final l = AppLocalizations.of(context);
  if (text.trim().isEmpty || ref.read(writingOwnerProvider) != owner) return;
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.libraryExport, style: Theme.of(sheet).textTheme.titleLarge),
            for (final (id, label, icon) in [
              ('copy', l.copyAction, Icons.copy),
              ('share', l.shareAction, Icons.share_outlined),
              for (final f in WritingExport.values)
                (
                  f.name,
                  f.name.toUpperCase(),
                  f == WritingExport.pdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.description_outlined,
                ),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                subtitle: id == 'pdf' && !WritingExport.supportsPdf(text)
                    ? Text(l.libraryPdf)
                    : null,
                enabled: id != 'pdf' || WritingExport.supportsPdf(text),
                onTap: () => Navigator.pop(sheet, id),
              ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted ||
      action == null ||
      ref.read(writingOwnerProvider) != owner) {
    return;
  }
  String message = l.librarySaved;
  try {
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: text));
      message = l.copiedToClipboard;
    } else if (action == 'share') {
      final box = context.findRenderObject() as RenderBox;
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
      return;
    } else {
      final format = WritingExport.values.byName(action);
      final bytes = await format.bytes(text);
      if (!context.mounted || ref.read(writingOwnerProvider) != owner) return;
      final uri = await FilePicker.saveFile(
        fileName: 'writing_${DateTime.now().millisecondsSinceEpoch}.$action',
        mimeType: format.mime,
        bytes: bytes,
      );
      if (uri == null) return;
    }
  } catch (_) {
    message = l.libraryError;
  }
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
