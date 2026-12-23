import 'package:flutter/material.dart';

/// Snapshot entry for bounded note undo/redo history.
@immutable
class NoteEditSnapshot {
  const NoteEditSnapshot({required this.title, required this.content});

  final String title;
  final String content;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteEditSnapshot &&
          title == other.title &&
          content == other.content;

  @override
  int get hashCode => Object.hash(title, content);
}

/// Bounded undo/redo history stack supporting both typed edits and toolbar formatting.
class NoteEditHistory {
  NoteEditHistory({this.maxEntries = 60});

  final int maxEntries;
  final List<NoteEditSnapshot> _stack = [];
  int _index = -1;

  bool get canUndo => _index > 0;
  bool get canRedo => _index >= 0 && _index < _stack.length - 1;

  void reset(NoteEditSnapshot initial) {
    _stack
      ..clear()
      ..add(initial);
    _index = 0;
  }

  void record(NoteEditSnapshot snapshot) {
    if (_index >= 0 && _index < _stack.length && _stack[_index] == snapshot) {
      return;
    }
    if (_index < _stack.length - 1) {
      _stack.removeRange(_index + 1, _stack.length);
    }
    _stack.add(snapshot);
    if (_stack.length > maxEntries) {
      _stack.removeAt(0);
    }
    _index = _stack.length - 1;
  }

  NoteEditSnapshot? undo() {
    if (!canUndo) return null;
    _index -= 1;
    return _stack[_index];
  }

  NoteEditSnapshot? redo() {
    if (!canRedo) return null;
    _index += 1;
    return _stack[_index];
  }
}

/// Markdown-compatible formatting helpers preserving clean persistence and sync compatibility.
abstract final class NoteFormattingHelper {
  /// Toggles wrapping markers like `**` (bold), `*` (italic), or `<u>`/`</u>` (underline).
  static TextEditingValue toggleInlineMarker(
    TextEditingValue value, {
    required String prefix,
    required String suffix,
    String placeholder = 'text',
  }) {
    final text = value.text;
    var start = value.selection.start;
    var end = value.selection.end;
    if (start < 0 || end < 0 || start > text.length || end > text.length) {
      start = text.length;
      end = text.length;
    }
    if (start > end) {
      final tmp = start;
      start = end;
      end = tmp;
    }

    if (start == end) {
      final inserted = '$prefix$placeholder$suffix';
      final nextText = text.replaceRange(start, end, inserted);
      return TextEditingValue(
        text: nextText,
        selection: TextSelection(
          baseOffset: start + prefix.length,
          extentOffset: start + prefix.length + placeholder.length,
        ),
      );
    }

    final selected = text.substring(start, end);
    // Unwrap if already wrapped inside selection
    if (selected.startsWith(prefix) &&
        selected.endsWith(suffix) &&
        selected.length >= prefix.length + suffix.length) {
      final unwrapped = selected.substring(
        prefix.length,
        selected.length - suffix.length,
      );
      final nextText = text.replaceRange(start, end, unwrapped);
      return TextEditingValue(
        text: nextText,
        selection: TextSelection(
          baseOffset: start,
          extentOffset: start + unwrapped.length,
        ),
      );
    }

    // Unwrap if markers immediately surround selection
    if (start >= prefix.length &&
        end + suffix.length <= text.length &&
        text.substring(start - prefix.length, start) == prefix &&
        text.substring(end, end + suffix.length) == suffix) {
      final before = text.substring(0, start - prefix.length);
      final after = text.substring(end + suffix.length);
      final nextText = '$before$selected$after';
      final newStart = start - prefix.length;
      return TextEditingValue(
        text: nextText,
        selection: TextSelection(
          baseOffset: newStart,
          extentOffset: newStart + selected.length,
        ),
      );
    }

    final wrapped = '$prefix$selected$suffix';
    final nextText = text.replaceRange(start, end, wrapped);
    return TextEditingValue(
      text: nextText,
      selection: TextSelection(
        baseOffset: start + prefix.length,
        extentOffset: start + prefix.length + selected.length,
      ),
    );
  }

  /// Cycles heading level on the current line (`normal -> # H1 -> ## H2 -> normal`).
  static TextEditingValue cycleHeading(TextEditingValue value) {
    return _transformSelectedLines(value, (lines) {
      return lines
          .map((line) {
            final clean = _stripLinePrefix(line);
            if (line.startsWith('## ')) {
              return clean;
            }
            if (line.startsWith('# ')) {
              return '## $clean';
            }
            return '# $clean';
          })
          .toList(growable: false);
    });
  }

  /// Toggles `- ` bullet list prefixes on all currently selected lines.
  static TextEditingValue toggleBulletList(TextEditingValue value) {
    return _transformSelectedLines(value, (lines) {
      final allBulleted = lines.every((l) => l.startsWith('- '));
      return lines
          .map((line) {
            final clean = _stripLinePrefix(line);
            if (allBulleted) return clean;
            return '- $clean';
          })
          .toList(growable: false);
    });
  }

  /// Toggles `1. `, `2. `, ... numbered list prefixes on selected lines.
  static TextEditingValue toggleNumberedList(TextEditingValue value) {
    final numberedPattern = RegExp(r'^\d+\.\s+');
    return _transformSelectedLines(value, (lines) {
      final allNumbered = lines.every((l) => numberedPattern.hasMatch(l));
      if (allNumbered) {
        return lines.map(_stripLinePrefix).toList(growable: false);
      }
      return [
        for (var i = 0; i < lines.length; i++)
          '${i + 1}. ${_stripLinePrefix(lines[i])}',
      ];
    });
  }

  static String _stripLinePrefix(String line) {
    return line.replaceFirst(RegExp(r'^(#{1,3}\s+|-\s+|\d+\.\s+)'), '');
  }

  static TextEditingValue _transformSelectedLines(
    TextEditingValue value,
    List<String> Function(List<String> lines) transform,
  ) {
    final text = value.text;
    var start = value.selection.start;
    var end = value.selection.end;
    if (start < 0 || end < 0 || start > text.length || end > text.length) {
      start = text.length;
      end = text.length;
    }
    if (start > end) {
      final tmp = start;
      start = end;
      end = tmp;
    }

    final lineStart = text.lastIndexOf('\n', start > 0 ? start - 1 : 0);
    final blockStart = lineStart < 0 ? 0 : lineStart + 1;
    final nextNewline = text.indexOf('\n', end);
    final blockEnd = nextNewline < 0 ? text.length : nextNewline;

    final block = text.substring(blockStart, blockEnd);
    final lines = block.split('\n');
    final transformed = transform(lines).join('\n');
    final nextText = text.replaceRange(blockStart, blockEnd, transformed);

    return TextEditingValue(
      text: nextText,
      selection: start == end
          ? TextSelection.collapsed(offset: blockStart + transformed.length)
          : TextSelection(
              baseOffset: blockStart,
              extentOffset: blockStart + transformed.length,
            ),
    );
  }
}

enum NoteBlockKind { heading1, heading2, bullet, numbered, paragraph }

@immutable
class NoteBlock {
  const NoteBlock({required this.kind, required this.text, this.listIndex});

  final NoteBlockKind kind;
  final String text;
  final int? listIndex;
}

@immutable
class NoteInlineSegment {
  const NoteInlineSegment({
    required this.text,
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });

  final String text;
  final bool bold;
  final bool italic;
  final bool underline;
}

/// Parses structured blocks (`# `, `## `, `- `, `1. `) from note Markdown content.
List<NoteBlock> parseFormattedNoteBlocks(String raw) {
  if (raw.isEmpty) return const [];
  final lines = raw.split('\n');
  final numbered = RegExp(r'^(\d+)\.\s+(.*)$');
  final blocks = <NoteBlock>[];
  for (final line in lines) {
    if (line.startsWith('## ')) {
      blocks.add(
        NoteBlock(kind: NoteBlockKind.heading2, text: line.substring(3)),
      );
    } else if (line.startsWith('# ')) {
      blocks.add(
        NoteBlock(kind: NoteBlockKind.heading1, text: line.substring(2)),
      );
    } else if (line.startsWith('- ')) {
      blocks.add(
        NoteBlock(kind: NoteBlockKind.bullet, text: line.substring(2)),
      );
    } else {
      final m = numbered.firstMatch(line);
      if (m != null) {
        blocks.add(
          NoteBlock(
            kind: NoteBlockKind.numbered,
            listIndex: int.tryParse(m.group(1) ?? '1') ?? 1,
            text: m.group(2) ?? '',
          ),
        );
      } else {
        blocks.add(NoteBlock(kind: NoteBlockKind.paragraph, text: line));
      }
    }
  }
  return blocks;
}

/// Parses inline `**bold**`, `*italic*`, and `<u>underline</u>` spans safely.
List<NoteInlineSegment> parseNoteInlineSegments(String line) {
  if (line.isEmpty) return const [NoteInlineSegment(text: '')];
  final tokenRegex = RegExp(
    r'(\*\*[^*]+\*\*|<u>.*?</u>|\*[^*\n]+\*)',
    dotAll: false,
  );
  final segments = <NoteInlineSegment>[];
  var cursor = 0;

  for (final match in tokenRegex.allMatches(line)) {
    if (match.start > cursor) {
      segments.add(
        NoteInlineSegment(text: line.substring(cursor, match.start)),
      );
    }
    final token = match.group(0)!;
    if (token.startsWith('**') && token.endsWith('**') && token.length > 4) {
      segments.add(
        NoteInlineSegment(
          text: token.substring(2, token.length - 2),
          bold: true,
        ),
      );
    } else if (token.startsWith('<u>') &&
        token.endsWith('</u>') &&
        token.length > 7) {
      segments.add(
        NoteInlineSegment(
          text: token.substring(3, token.length - 4),
          underline: true,
        ),
      );
    } else if (token.startsWith('*') &&
        token.endsWith('*') &&
        token.length > 2) {
      segments.add(
        NoteInlineSegment(
          text: token.substring(1, token.length - 1),
          italic: true,
        ),
      );
    } else {
      segments.add(NoteInlineSegment(text: token));
    }
    cursor = match.end;
  }

  if (cursor < line.length) {
    segments.add(NoteInlineSegment(text: line.substring(cursor)));
  }
  return segments;
}

/// Renders saved Markdown + underline formatting cleanly inside cards and editor preview.
class FormattedNotePreview extends StatelessWidget {
  const FormattedNotePreview({
    super.key,
    required this.content,
    this.maxBlocks,
  });

  final String content;
  final int? maxBlocks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allBlocks = parseFormattedNoteBlocks(content);
    final blocks = maxBlocks != null && allBlocks.length > maxBlocks!
        ? allBlocks.take(maxBlocks!).toList(growable: false)
        : allBlocks;
    final truncated = maxBlocks != null && allBlocks.length > maxBlocks!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in blocks)
          if (block.kind == NoteBlockKind.paragraph && block.text.isEmpty)
            const SizedBox(height: 4)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: _buildBlock(context, theme, block),
            ),
        if (truncated) Text('...', style: theme.textTheme.bodySmall),
      ],
    );
  }

  Widget _buildBlock(BuildContext context, ThemeData theme, NoteBlock block) {
    final baseStyle = switch (block.kind) {
      NoteBlockKind.heading1 => theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      NoteBlockKind.heading2 => theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      NoteBlockKind.bullet ||
      NoteBlockKind.numbered ||
      NoteBlockKind.paragraph => theme.textTheme.bodyMedium,
    };

    final inlineSpans = parseNoteInlineSegments(block.text)
        .map(
          (seg) => TextSpan(
            text: seg.text,
            style: baseStyle?.copyWith(
              fontWeight: seg.bold ? FontWeight.w700 : baseStyle.fontWeight,
              fontStyle: seg.italic ? FontStyle.italic : FontStyle.normal,
              decoration: seg.underline
                  ? TextDecoration.underline
                  : TextDecoration.none,
            ),
          ),
        )
        .toList(growable: false);

    if (block.kind == NoteBlockKind.bullet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text('•', style: baseStyle),
          ),
          Expanded(child: Text.rich(TextSpan(children: inlineSpans))),
        ],
      );
    }

    if (block.kind == NoteBlockKind.numbered) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text('${block.listIndex ?? 1}.', style: baseStyle),
          ),
          Expanded(child: Text.rich(TextSpan(children: inlineSpans))),
        ],
      );
    }

    return Text.rich(TextSpan(children: inlineSpans));
  }
}
