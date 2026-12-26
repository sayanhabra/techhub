import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:techhub_app/core/storage/text_pdf.dart';

enum WritingExport {
  txt('text/plain'),
  docx(
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  ),
  pdf('application/pdf');

  const WritingExport(this.mime);
  final String mime;

  // The shared built-in font cannot shape Indic scripts. Normalize common
  // typographic punctuation only, never silently discard non-Latin text.
  static String _pdfText(String text) => text
      .replaceAll(RegExp('[‘’]'), "'")
      .replaceAll(RegExp('[“”]'), '"')
      .replaceAll(RegExp('[–—]'), '-')
      .replaceAll('…', '...')
      .replaceAll('→', '->')
      .replaceAll('•', '*')
      .replaceAll('·', '-')
      .replaceAll('\u00a0', ' ')
      .replaceAll('\t', '    ');
  static bool supportsPdf(String text) =>
      !RegExp(r'[^\x20-\x7E\n\r]').hasMatch(_pdfText(text));
  Future<Uint8List> bytes(String text) async {
    switch (this) {
      case WritingExport.txt:
        return utf8.encode(text);
      case WritingExport.docx:
        return _wordDocument(text);
      case WritingExport.pdf:
        if (!supportsPdf(text)) throw const FormatException();
        return buildTextPdf(_pdfText(text));
    }
  }
}

// Minimal WordprocessingML package. Only text nodes contain user data.
Uint8List _wordDocument(String text) {
  final archive = Archive();
  void add(String path, String xml) => archive.addFile(
    ArchiveFile.bytes(
      path,
      utf8.encode(
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>$xml',
      ),
    ),
  );
  add(
    '[Content_Types].xml',
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>',
  );
  add(
    '_rels/.rels',
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>',
  );
  final xml = StringBuffer(
    '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>',
  );
  const escape = HtmlEscape(HtmlEscapeMode.element);
  for (final line in const LineSplitter().convert(text)) {
    final clean = line.replaceAll(
      RegExp(r'[\x00-\x08\x0B-\x1F\uFFFE\uFFFF]'),
      '',
    );
    xml.write(
      '<w:p><w:r><w:t xml:space="preserve">${escape.convert(clean)}</w:t></w:r></w:p>',
    );
  }
  xml.write('<w:sectPr/></w:body></w:document>');
  add('word/document.xml', xml.toString());
  return ZipEncoder().encodeBytes(archive);
}
