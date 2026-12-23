import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';

/// Parsed low-level PDF binary header & trailer metadata read via bounded byte ranges.
class PdfBinaryProbe {
  const PdfBinaryProbe({
    required this.hasValidHeader,
    required this.hasEofMarker,
    this.pdfVersion,
    this.isEncrypted = false,
    this.title,
    this.author,
    this.subject,
    this.creator,
    this.producer,
    this.creationDate,
    this.modificationDate,
  });

  final bool hasValidHeader;
  final bool hasEofMarker;
  final String? pdfVersion;
  final bool isEncrypted;
  final String? title;
  final String? author;
  final String? subject;
  final String? creator;
  final String? producer;
  final DateTime? creationDate;
  final DateTime? modificationDate;
}

/// Pure-Dart path, filename, and bounded binary PDF signature/trailer helpers.
abstract final class PdfFileUtils {
  static String extractExtension(String pathOrName) {
    final name = extractFileName(pathOrName);
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).trim().toLowerCase();
  }

  static String extractFileName(String path) {
    if (path.trim().isEmpty) return '';
    final normalized = path.replaceAll('\\', '/');
    final slash = normalized.lastIndexOf('/');
    return slash >= 0 ? normalized.substring(slash + 1) : normalized;
  }

  static String sanitizeBaseName(String fileName) {
    final base = extractFileName(fileName);
    final dot = base.lastIndexOf('.');
    final raw = dot > 0 ? base.substring(0, dot) : base;
    final clean = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_').trim();
    return clean.isEmpty ? 'document' : clean;
  }

  static String buildUniqueOutputFileName({
    required String sourceName,
    required PdfOperationType operation,
    String extension = 'pdf',
    DateTime? timestamp,
  }) {
    final base = sanitizeBaseName(sourceName);
    final cleanExt = extension.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final ext = cleanExt.isEmpty ? 'pdf' : cleanExt.toLowerCase();
    final opTag = operation.name
        .replaceAll(RegExp(r'([a-z])([A-Z])'), r'$1_$2')
        .toLowerCase();
    final ts = (timestamp ?? DateTime.now()).microsecondsSinceEpoch;
    return '${base}_${opTag}_$ts.$ext';
  }

  /// Checks whether the first 1024 bytes contain the `%PDF-` signature.
  static bool hasPdfHeader(Uint8List headBytes) {
    if (headBytes.length < 8) return false;
    final limit = headBytes.length > 1024 ? 1024 : headBytes.length;
    final snippet = latin1.decode(headBytes.sublist(0, limit));
    return snippet.contains('%PDF-');
  }

  /// Inspects header (`<= 64 KB`) and trailer (`<= 128 KB`) via [RandomAccessFile]
  /// so multi-hundred-MB PDFs are never loaded into Dart memory for probing.
  static Future<PdfBinaryProbe> probeFile(File file) async {
    final length = await file.length();
    final raf = await file.open(mode: FileMode.read);
    try {
      const maxHead = 65536;
      const maxTail = 131072;

      final headLen = length < maxHead ? length : maxHead;
      final headBytes = Uint8List(headLen);
      await raf.setPosition(0);
      await raf.readInto(headBytes);

      final headText = latin1.decode(headBytes);
      final headerMatch = RegExp(r'%PDF-(\d\.\d)').firstMatch(headText);
      final hasHeader = headerMatch != null || hasPdfHeader(headBytes);
      final pdfVersion = headerMatch?.group(1);

      String tailText = '';
      if (length > headLen) {
        final tailStart = length > maxTail ? length - maxTail : 0;
        final tailLen = length - tailStart;
        final tailBytes = Uint8List(tailLen);
        await raf.setPosition(tailStart);
        await raf.readInto(tailBytes);
        tailText = latin1.decode(tailBytes);
      } else {
        tailText = headText;
      }

      // Inspect last 4 KB for `%%EOF` marker (or allow incremental EOF near end).
      final eofWindowStart = tailText.length > 4096
          ? tailText.length - 4096
          : 0;
      final hasEof = tailText.substring(eofWindowStart).contains('%%EOF');
      final combinedSample = headText == tailText
          ? headText
          : '$headText\n$tailText';
      final isEncrypted = combinedSample.contains('/Encrypt');

      return PdfBinaryProbe(
        hasValidHeader: hasHeader,
        hasEofMarker: hasEof,
        pdfVersion: pdfVersion,
        isEncrypted: isEncrypted,
        title: _extractInfoString(combinedSample, 'Title'),
        author: _extractInfoString(combinedSample, 'Author'),
        subject: _extractInfoString(combinedSample, 'Subject'),
        creator: _extractInfoString(combinedSample, 'Creator'),
        producer: _extractInfoString(combinedSample, 'Producer'),
        creationDate: decodePdfDate(
          _extractInfoString(combinedSample, 'CreationDate'),
        ),
        modificationDate: decodePdfDate(
          _extractInfoString(combinedSample, 'ModDate'),
        ),
      );
    } finally {
      await raf.close();
    }
  }

  /// Parses PDF date format `D:YYYYMMDDHHmmSSOHH'mm'` cleanly.
  static DateTime? decodePdfDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim().replaceFirst(RegExp(r'^D:'), '');
    final m = RegExp(
      r"^(\d{4})(\d{2})?(\d{2})?(\d{2})?(\d{2})?(\d{2})?([Zz+-])?(?:(\d{2})'?(\d{2})?)?",
    ).firstMatch(clean);
    if (m == null) return null;

    final year = int.tryParse(m.group(1) ?? '');
    if (year == null) return null;
    final month = int.tryParse(m.group(2) ?? '1') ?? 1;
    final day = int.tryParse(m.group(3) ?? '1') ?? 1;
    final hour = int.tryParse(m.group(4) ?? '0') ?? 0;
    final minute = int.tryParse(m.group(5) ?? '0') ?? 0;
    final second = int.tryParse(m.group(6) ?? '0') ?? 0;

    try {
      var dt = DateTime.utc(year, month, day, hour, minute, second);
      final sign = m.group(7);
      final tzH = int.tryParse(m.group(8) ?? '0') ?? 0;
      final tzM = int.tryParse(m.group(9) ?? '0') ?? 0;
      final offset = Duration(hours: tzH, minutes: tzM);
      if (sign == '+') {
        dt = dt.subtract(offset);
      } else if (sign == '-') {
        dt = dt.add(offset);
      }
      return dt;
    } catch (_) {
      return null;
    }
  }

  static String? _extractInfoString(String source, String key) {
    final keyToken = '/$key';
    final idx = source.lastIndexOf(keyToken);
    if (idx < 0) return null;

    var pos = idx + keyToken.length;
    while (pos < source.length &&
        (source[pos] == ' ' ||
            source[pos] == '\t' ||
            source[pos] == '\r' ||
            source[pos] == '\n')) {
      pos++;
    }
    if (pos >= source.length) return null;

    // Classic literal string: ( ... )
    if (source[pos] == '(') {
      return _readLiteralPdfString(source, pos + 1);
    }

    // Hex string: <...>
    if (source[pos] == '<' &&
        (pos + 1 >= source.length || source[pos + 1] != '<')) {
      final close = source.indexOf('>', pos + 1);
      if (close > pos + 1) {
        return _decodeHexPdfString(source.substring(pos + 1, close));
      }
    }
    return null;
  }

  static String? _readLiteralPdfString(String source, int start) {
    final bytes = <int>[];
    var depth = 1;
    var i = start;
    while (i < source.length && depth > 0) {
      final ch = source.codeUnitAt(i);
      if (ch == 0x5C /* \ */ && i + 1 < source.length) {
        i++;
        final esc = source.codeUnitAt(i);
        switch (esc) {
          case 0x6E: // n
            bytes.add(0x0A);
          case 0x72: // r
            bytes.add(0x0D);
          case 0x74: // t
            bytes.add(0x09);
          case 0x62: // b
            bytes.add(0x08);
          case 0x66: // f
            bytes.add(0x0C);
          case 0x28: // (
          case 0x29: // )
          case 0x5C: // \
            bytes.add(esc);
          default:
            bytes.add(esc);
        }
        i++;
        continue;
      }
      if (ch == 0x28 /* ( */ ) {
        depth++;
        bytes.add(ch);
      } else if (ch == 0x29 /* ) */ ) {
        depth--;
        if (depth > 0) bytes.add(ch);
      } else {
        bytes.add(ch);
      }
      i++;
    }
    return _decodePdfBytes(Uint8List.fromList(bytes));
  }

  static String? _decodeHexPdfString(String hex) {
    final clean = hex.replaceAll(RegExp(r'\s+'), '');
    if (clean.isEmpty) return null;
    final even = clean.length.isOdd ? '${clean}0' : clean;
    final bytes = <int>[];
    for (var i = 0; i < even.length; i += 2) {
      final b = int.tryParse(even.substring(i, i + 2), radix: 16);
      if (b == null) return null;
      bytes.add(b);
    }
    return _decodePdfBytes(Uint8List.fromList(bytes));
  }

  static String? _decodePdfBytes(Uint8List bytes) {
    if (bytes.isEmpty) return null;
    String decoded;
    if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
      // UTF-16BE BOM
      final units = <int>[];
      for (var i = 2; i + 1 < bytes.length; i += 2) {
        units.add((bytes[i] << 8) | bytes[i + 1]);
      }
      decoded = String.fromCharCodes(units);
    } else {
      decoded = utf8.decode(bytes, allowMalformed: true);
    }
    final trimmed = decoded.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
