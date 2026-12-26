import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';
import 'package:techhub_app/features/ai_writing_lab/data/writing_export.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Supported export formats for AI Vision Studio.
///
/// Intentionally excludes multilingual PDF export until the PDF renderer
/// supports Indic shaping (Bengali / Devanagari).
enum VisionExportFormat {
  txt('text/plain'),
  json('application/json'),
  docx(
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  ),
  png('image/png'),
  jpeg('image/jpeg');

  const VisionExportFormat(this.mime);
  final String mime;
}

/// Builds Unicode-safe export bytes reusing [WritingExport] for TXT/DOCX.
Future<Uint8List> buildVisionExportBytes(
  VisionHistoryItem item,
  VisionExportFormat format,
) async {
  final text = item.textPreview?.trim().isNotEmpty == true
      ? item.textPreview!
      : item.title;

  switch (format) {
    case VisionExportFormat.txt:
      return WritingExport.txt.bytes(text);
    case VisionExportFormat.docx:
      return WritingExport.docx.bytes(text);
    case VisionExportFormat.json:
      return utf8.encode(
        const JsonEncoder.withIndent('  ').convert(item.toJson()),
      );
    case VisionExportFormat.png:
    case VisionExportFormat.jpeg:
      final refPath = item.resultRef;
      if (refPath == null || refPath.isEmpty) {
        throw const FileSystemException('No image output available to export');
      }
      return File(refPath).readAsBytes();
  }
}

/// Displays an export & share bottom sheet matching TechHub+'s existing pattern.
Future<void> showVisionExportSheet(
  BuildContext context,
  VisionHistoryItem item,
) async {
  final l10n = AppLocalizations.of(context);
  final hasText = item.textPreview != null && item.textPreview!.trim().isNotEmpty;
  final hasImage = item.hasImageOutput;

  final options = <(String, String, IconData)>[
    if (hasText) ('copy', l10n.copyAction, Icons.copy_rounded),
    if (hasText || hasImage) ('share', l10n.shareAction, Icons.share_outlined),
    if (hasText) ...[
      (VisionExportFormat.txt.name, 'TXT (UTF-8)', Icons.description_outlined),
      (VisionExportFormat.docx.name, 'DOCX', Icons.article_outlined),
    ],
    (VisionExportFormat.json.name, 'JSON', Icons.data_object_rounded),
    if (hasImage) ...[
      (VisionExportFormat.png.name, 'PNG', Icons.image_outlined),
      (VisionExportFormat.jpeg.name, 'JPEG', Icons.photo_outlined),
    ],
  ];

  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.visionExportTitle,
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            for (final (id, label, icon) in options)
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.pop(sheet, id),
              ),
          ],
        ),
      ),
    ),
  );

  if (!context.mounted || action == null) return;

  String message = l10n.librarySaved;
  try {
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: item.textPreview ?? item.title));
      message = l10n.copiedToClipboard;
    } else if (action == 'share') {
      final box = context.findRenderObject() as RenderBox?;
      final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
      if (hasImage && item.resultRef != null && await File(item.resultRef!).exists()) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(item.resultRef!)],
            text: item.textPreview,
            sharePositionOrigin: origin,
          ),
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(
            text: item.textPreview ?? item.title,
            sharePositionOrigin: origin,
          ),
        );
      }
      return;
    } else {
      final format = VisionExportFormat.values.byName(action);
      final bytes = await buildVisionExportBytes(item, format);
      final uri = await FilePicker.saveFile(
        fileName:
            'vision_${item.toolId}_${DateTime.now().millisecondsSinceEpoch}.${format.name}',
        mimeType: format.mime,
        bytes: bytes,
      );
      if (uri == null) return;
    }
  } catch (_) {
    message = l10n.libraryError;
  }

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
