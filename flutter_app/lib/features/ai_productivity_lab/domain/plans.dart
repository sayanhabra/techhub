import 'dart:convert';
import 'dart:math';
import 'productivity.dart';
import 'decision_grid.dart';
import 'execution.dart';

const planningFields = <ProductivityTool, List<String>>{
  ...executionInputs,
  ProductivityTool.decisionMatrix: ['objective'],
  ProductivityTool.prosConsAnalyzer: ['situation', 'priorities', 'constraints'],
  ProductivityTool.swotAnalyzer: [
    'subject',
    'strengths',
    'weaknesses',
    'opportunities',
    'threats',
    'market',
  ],
  ProductivityTool.rootCauseAnalyzer: [
    'problem',
    'symptoms',
    'facts',
    'incident',
    'factors',
  ],
  ProductivityTool.meetingAgenda: [
    "objective",
    "participants",
    "duration",
    "topics",
    "outcomes",
  ],
  ProductivityTool.meetingSummary: [
    "notes",
    "meeting_title",
    "meeting_date",
    "detail",
  ],
  ProductivityTool.actionItemExtractor: ["notes"],
  ProductivityTool.meetingFollowupPlanner: [
    "summary",
    "decisions",
    "questions",
    "actions",
    "deadline",
  ],
  ProductivityTool.dailyPlanner: [
    "date",
    "start",
    "end",
    "tasks",
    "preferences",
    "break_minutes",
    "busy",
    "constraints",
  ],
  ProductivityTool.weeklyPlanner: [
    "week",
    "goals",
    "hours",
    "commitments",
    "constraints",
  ],
  ProductivityTool.goalPlanner: [
    "goal",
    "target",
    "progress",
    "resources",
    "constraints",
  ],
  ProductivityTool.projectPlanner: [
    "name",
    "objective",
    "scope",
    "team",
    "deadline",
    "resources",
    "budget",
    "constraints",
  ],
  ProductivityTool.taskBreakdown: [
    "description",
    "granularity",
    "stack",
    "deadline",
  ],
};
const outputFields = <ProductivityTool, List<String>>{
  ...executionOutputs,
  ProductivityTool.decisionMatrix: [
    'advantages',
    'risks',
    'assumptions',
    'next_action',
  ],
  ProductivityTool.prosConsAnalyzer: [
    'pros',
    'cons',
    'short_term',
    'long_term',
    'tradeoffs',
    'missing',
    'next_action',
  ],
  ProductivityTool.swotAnalyzer: [
    'strengths',
    'weaknesses',
    'opportunities',
    'threats',
    'strategy',
    'assumptions',
  ],
  ProductivityTool.rootCauseAnalyzer: [
    'statement',
    'whys',
    'hypotheses',
    'gaps',
    'corrective',
    'preventive',
  ],
  ProductivityTool.meetingAgenda: [
    "meeting_title",
    "agenda",
    "discussion",
    "preparation",
    "expected_decisions",
    "closing",
  ],
  ProductivityTool.meetingSummary: [
    "executive",
    "discussion",
    "decisions",
    "questions",
    "action_items",
    "next_topics",
  ],
  ProductivityTool.actionItemExtractor: ["action_items"],
  ProductivityTool.meetingFollowupPlanner: [
    "timeline",
    "reminders",
    "pending_decisions",
    "checkpoints",
  ],
  ProductivityTool.dailyPlanner: [
    "schedule",
    "priorities",
    "breaks",
    "warnings",
    "checklist",
  ],
  ProductivityTool.weeklyPlanner: ["days", "milestones", "review", "warnings"],
  ProductivityTool.goalPlanner: [
    "statement",
    "milestones",
    "actions",
    "metrics",
    "mitigation",
    "next_action",
  ],
  ProductivityTool.projectPlanner: [
    "phases",
    "work",
    "milestones",
    "roles",
    "risks",
    "deliverables",
  ],
  ProductivityTool.taskBreakdown: ["parent", "subtasks", "done"],
};

String newPlanId() {
  final random = Random.secure();
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replaceAllMapped(
    RegExp('[xy]'),
    (m) => (m[0] == 'x' ? random.nextInt(16) : 8 + random.nextInt(4))
        .toRadixString(16),
  );
}

typedef Json = Map<String, dynamic>;

sealed class PlanSection {}

class MeetingRow extends PlanSection {
  MeetingRow(this.kind, this.data) {
    final valid = switch (kind) {
      'agenda' || 'closing' =>
        data['topic'] is String &&
            data['minutes'] is int &&
            (data['minutes'] as int) > 0,
      'discussion' || 'decisions' => data['point'] is String,
      'timeline' => data['when'] is String && data['task'] is String,
      'action_items' =>
        data['task'] is String &&
            const {
              'high',
              'medium',
              'low',
              'unknown',
            }.contains(data['priority']) &&
            data['dependencies'] is List &&
            (data['dependencies'] as List).every((d) => d is String),
      _ => false,
    };
    if (!valid ||
        [
          'owner',
          'due',
          'evidence',
        ].any((key) => data[key] != null && data[key] is! String)) {
      throw const FormatException();
    }
  }
  final String kind;
  final Json data;
}

// Avoid persisting verbatim transcript excerpts when saving a derived result.
Json historySnapshot(ProductivityResult result) {
  if (result.tool.category != ProductivityCategory.meetings) return result.data;
  return {
    for (final entry in result.data.entries)
      entry.key: entry.value is List
          ? [
              for (final row in entry.value as List)
                if (row is Json) (Json.of(row)..remove('evidence')) else row,
            ]
          : entry.value,
  };
}

class Lines extends PlanSection {
  Lines(this.items);
  final List<String> items;
}

class Slot extends PlanSection {
  Slot(Json row)
    : start = row['start'] as String,
      end = row['end'] as String,
      task = row['task'] as String;
  final String start, end, task;
}

class Day extends PlanSection {
  Day(Json row)
    : date = DateTime.parse(row['date'] as String),
      minutes = row['minutes'] as int,
      priorities = List<String>.from(row['priorities'] as List);
  final DateTime date;
  final int minutes;
  final List<String> priorities;
}

class Effort extends PlanSection {
  Effort(Json row, bool project)
    : task = row['task'] as String,
      low = row['min_minutes'] as int,
      high = row['max_minutes'] as int,
      dependencies = List<int>.from(row['depends_on'] as List),
      role = project ? row['role'] as String : null,
      criteria = project
          ? const []
          : List<String>.from(row['acceptance'] as List);
  final int low, high;
  final String task;
  final String? role;
  final List<int> dependencies;
  final List<String> criteria;
}

Map<String, List<PlanSection>> parsePlan(ProductivityTool tool, Json data) {
  final result = <String, List<PlanSection>>{};
  if (tool.category == ProductivityCategory.execution) {
    ExecutionData(tool, data);
    return result;
  }
  if (tool.category == ProductivityCategory.decisions) {
    checkDecision(tool, data, outputFields[tool]!);
    return result;
  }
  for (final key in outputFields[tool]!) {
    final value = data[key];
    final rows = value is List ? value : [value];
    if (tool.category == ProductivityCategory.meetings) {
      final structured =
          const {
            'agenda',
            'closing',
            'timeline',
            'action_items',
          }.contains(key) ||
          (tool == ProductivityTool.meetingSummary &&
              (key == 'discussion' || key == 'decisions'));
      if (rows.isEmpty &&
          const {
            'agenda',
            'closing',
            'timeline',
            'checkpoints',
          }.contains(key)) {
        throw const FormatException();
      }
      result[key] = structured && rows.isNotEmpty
          ? rows.map((row) => MeetingRow(key, row as Json)).toList()
          : [Lines(List<String>.from(rows))];
      continue;
    }
    if (rows.isEmpty && key != 'warnings' ||
        key == 'days' && rows.length != 7) {
      throw const FormatException();
    }
    result[key] = switch (key) {
      'schedule' => rows.map((r) => Slot(r as Json)).toList(),
      'days' => rows.map((r) => Day(r as Json)).toList(),
      'work' ||
      'subtasks' => rows.map((r) => Effort(r as Json, key == 'work')).toList(),
      _ => [Lines(List<String>.from(rows))],
    };
  }
  return result;
}

class ProductivityRequest {
  const ProductivityRequest({
    required this.requestId,
    required this.tool,
    required this.language,
    required this.inputs,
    required this.expectedCredits,
  });
  final String requestId, language;
  final ProductivityTool tool;
  final Json inputs;
  final int expectedCredits;
  int get length => jsonEncode(inputs).runes.length;
  Json toJson() => {
    'request_id': requestId,
    'tool_id': tool.id,
    'language': language,
    'inputs': inputs,
    'expected_credits': expectedCredits,
  };
}

class ProductivityResult {
  ProductivityResult(this.id, this.tool, this.data, this.used, this.remaining)
    : sections = parsePlan(tool, data);
  final String id;
  final ProductivityTool tool;
  final Json data;
  final Map<String, List<PlanSection>> sections;
  final int used, remaining;
  factory ProductivityResult.parse(ProductivityRequest request, Json json) {
    if (json['tool_id'] != request.tool.id ||
        json['credits_used'] != request.expectedCredits ||
        (json['remaining_credits'] as int) < 0) {
      throw const FormatException();
    }
    if (request.tool == ProductivityTool.meetingAgenda) {
      final data = json['data'] as Json;
      final total = [
        ...data['agenda'] as List,
        ...data['closing'] as List,
      ].fold<int>(0, (sum, item) => sum + (item['minutes'] as int));
      if (total > (request.inputs['duration'] as int)) {
        throw const FormatException();
      }
    }
    return ProductivityResult(
      request.requestId,
      request.tool,
      json['data'] as Json,
      request.expectedCredits,
      json['remaining_credits'] as int,
    );
  }
}
