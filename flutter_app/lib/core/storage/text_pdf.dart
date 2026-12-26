import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Shared Phase 14 A4 plain-text layout. Uses the PDF package's built-in font.
Future<Uint8List> buildTextPdf(String text, {String? heading}) async {
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      build: (_) => [
        if (heading != null && heading.isNotEmpty)
          pw.Text(
            heading,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
        pw.SizedBox(height: 16),
        pw.Text(text, style: const pw.TextStyle(fontSize: 11, lineSpacing: 3)),
      ],
    ),
  );
  return doc.save();
}
