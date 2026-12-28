import 'dart:convert';
import 'dart:typed_data';
import 'package:techhub_app/features/ai_writing_lab/data/writing_export.dart';
import '../domain/productivity.dart';

/// JSON preserves field names and value types. CSV is for homogeneous rows.
class PlanExport {
  PlanExport(this.result, this.text);
  final ProductivityResult result;
  final String text;
  String mime(String format) => switch (format) {
    'csv' => 'text/csv',
    'json' => 'application/json',
    _ => WritingExport.values.byName(format).mime,
  };
  bool get pdf => WritingExport.supportsPdf(text);
  String? get table => switch (result.tool) {
    ProductivityTool.dailyPlanner => 'schedule',
    ProductivityTool.weeklyPlanner => 'days',
    ProductivityTool.taskBreakdown => 'subtasks',
    ProductivityTool.projectPlanner => 'work',
    ProductivityTool.meetingSummary ||
    ProductivityTool.actionItemExtractor => 'action_items',
    ProductivityTool.meetingAgenda => 'agenda',
    ProductivityTool.meetingFollowupPlanner => 'timeline',
    ProductivityTool.timeBlockPlanner => 'blocks',
    ProductivityTool.focusSessionPlanner => 'intervals',
    ProductivityTool.habitPlanner => 'habit_schedule',
    ProductivityTool.checklistGenerator => 'groups',
    ProductivityTool.decisionMatrix => 'scores',
    _ => null,
  };
  bool get csv =>
      table != null &&
      result.data[table] is List &&
      (result.data[table] as List).isNotEmpty;
  Future<Uint8List> bytes(String format) async {
    if (format == 'json') {
      return utf8.encode(
        const JsonEncoder.withIndent('  ').convert({
          'tool': result.tool.id,
          'edited': result.data['_edited'] == true,
          'result': result.data,
        }),
      );
    }
    if (format == 'csv' && csv) return utf8.encode('\ufeff${_csv()}');
    return WritingExport.values.byName(format).bytes(text);
  }

  String _csv() {
    final data = result.data;
    final entries = data[table] as List;
    final rows = <Json>[];
    if (table == 'scores') {
      for (final (i, row) in entries.indexed) {
        for (final (j, value) in (row as List).indexed) {
          rows.add({
            'alternative': data['alternatives'][i],
            'criterion': data['criteria'][j],
            'weight': data['weights'][j],
            'score': value,
          });
        }
      }
    } else if (table == 'groups') {
      for (final group in entries) {
        for (final item in group['items'] as List) {
          rows.add({
            'category': group['category'],
            ...item as Json,
            'done': item['done'] == true,
          });
        }
      }
    } else {
      rows.addAll(entries.cast<Json>());
    }
    final keys = rows.expand((r) => r.keys).toSet();
    String cell(Object? value) {
      var s = value is List || value is Map
          ? jsonEncode(value)
          : value?.toString() ?? '';
      if (value is String &&
          RegExp(r'^[\s\x00-\x1f\ufeff]*[=+@\-＝＋－＠]|^[\t\r\n]').hasMatch(s)) {
        s = "'$s";
      }
      return '"${s.replaceAll('"', '""')}"';
    }

    return [
      keys.map(cell).join(','),
      for (final row in rows) keys.map((k) => cell(row[k])).join(','),
    ].join('\r\n');
  }
}
