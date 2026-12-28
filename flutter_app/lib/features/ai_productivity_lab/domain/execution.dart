import 'productivity.dart';

const quadrantKeys = ['do_now', 'schedule', 'delegate', 'defer'];
const executionInputs = <ProductivityTool, List<String>>{
  ProductivityTool.workflowOptimizer: [
    'workflow',
    'dependencies',
    'resources',
    'bottlenecks',
    'outcome',
    'limits',
  ],
  ProductivityTool.habitPlanner: [
    'objective',
    'days',
    'available_minutes',
    'preferred',
    'routine',
    'constraints',
  ],
  ProductivityTool.priorityMatrix: [],
  ProductivityTool.timeBlockPlanner: [
    'start',
    'end',
    'tasks',
    'break_minutes',
    'busy',
    'energy',
  ],
  ProductivityTool.focusSessionPlanner: [
    'task',
    'duration',
    'focus_minutes',
    'rest_minutes',
  ],
  ProductivityTool.sopGenerator: [
    'process',
    'objective',
    'role',
    'resources',
    'notes',
  ],
  ProductivityTool.checklistGenerator: [
    'objective',
    'checklist_type',
    'detail',
    'context',
  ],
};
const executionOutputs = <ProductivityTool, List<String>>{
  ProductivityTool.workflowOptimizer: [
    'overview',
    'obstacles',
    'redundant',
    'optimized',
    'implementation',
    'estimates',
    'risks',
    'assumptions',
    'manual_actions',
  ],
  ProductivityTool.habitPlanner: [
    'starting_action',
    'habit_schedule',
    'progression',
    'reminders',
    'habit_checks',
    'checkpoints',
    'recovery',
  ],
  ProductivityTool.priorityMatrix: [...quadrantKeys, 'ranked'],
  ProductivityTool.timeBlockPlanner: ['blocks', 'overflow'],
  ProductivityTool.focusSessionPlanner: [
    'preparation',
    'intervals',
    'distractions',
    'completion',
  ],
  ProductivityTool.sopGenerator: [
    'purpose',
    'scope',
    'prerequisites',
    'procedure',
    'quality',
    'exceptions',
    'completion',
  ],
  ProductivityTool.checklistGenerator: ['groups', 'completion'],
};

class RankedTask {
  RankedTask(Json data)
    : task = data['task'] as String,
      importance = data['importance'] as String,
      deadline = data['deadline'] as String?,
      effort = data['effort'] as int? {
    if (!const {'low', 'medium', 'high'}.contains(importance)) {
      throw const FormatException();
    }
  }
  final String task, importance;
  final String? deadline;
  final int? effort;
}

class ExecutionBlock {
  ExecutionBlock(Json row)
    : label = row['label'] as String,
      start = row['start'] as String,
      end = row['end'] as String,
      kind = row['kind'] as String {
    if (!const {'work_block', 'focus_block', 'pause'}.contains(kind) ||
        start.compareTo(end) >= 0) {
      throw const FormatException();
    }
  }
  final String start, end, kind, label;
}

class SessionInterval {
  SessionInterval(Json row)
    : minutes = row['minutes'] as int,
      kind = row['kind'] as String {
    if (minutes <= 0 || !const {'focus_block', 'pause'}.contains(kind)) {
      throw const FormatException();
    }
  }
  final int minutes;
  final String kind;
}

class CheckEntry {
  CheckEntry(Json row)
    : label = row['label'] as String,
      requiredItem = row['required'] as bool,
      done = row['done'] as bool? ?? false;
  final String label;
  final bool requiredItem, done;
}

class CheckGroup {
  CheckGroup(Json row)
    : category = row['category'] as String,
      items = (row['items'] as List).cast<Json>().map(CheckEntry.new).toList() {
    if (items.isEmpty || items.length > 10) throw const FormatException();
  }
  final String category;
  final List<CheckEntry> items;
}

class HabitSlot {
  HabitSlot(Json row)
    : day = row['day'] as int,
      minutes = row['minutes'] as int,
      cue = row['cue'] as String {
    if (day < 1 ||
        day > 7 ||
        minutes < 1 ||
        minutes > 720 ||
        cue.trim().isEmpty) {
      throw const FormatException();
    }
  }
  final int day, minutes;
  final String cue;
}

class ExecutionData {
  List<HabitSlot> slots = [];
  final log = <String, Set<int>>{};
  ExecutionData(ProductivityTool tool, Json data) {
    for (final key in executionOutputs[tool]!) {
      final value = data[key];
      if (key == 'habit_schedule') {
        slots = (value as List).cast<Json>().map(HabitSlot.new).toList();
        if (slots.isEmpty ||
            slots.map((s) => s.day).toSet().length != slots.length) {
          throw const FormatException();
        }
      } else if (quadrantKeys.contains(key) || key == 'ranked') {
        ids[key] = List<int>.from(value as List);
      } else if (key == 'blocks') {
        blocks = (value as List).cast<Json>().map(ExecutionBlock.new).toList();
        if (blocks.isEmpty) throw const FormatException();
        for (var i = 1; i < blocks.length; i++) {
          if (blocks[i - 1].end.compareTo(blocks[i].start) > 0) {
            throw const FormatException();
          }
        }
      } else if (key == 'intervals') {
        intervals = (value as List)
            .cast<Json>()
            .map(SessionInterval.new)
            .toList();
        if (intervals.isEmpty ||
            intervals.fold<int>(0, (s, x) => s + x.minutes) !=
                data['duration']) {
          throw const FormatException();
        }
      } else if (key == 'groups') {
        groups = (value as List).cast<Json>().map(CheckGroup.new).toList();
        if (groups.isEmpty || groups.length > 6) throw const FormatException();
      } else {
        lines[key] = value is List
            ? List<String>.from(value)
            : [value as String];
      }
    }
    if (slots.isNotEmpty) {
      final size = lines['habit_checks']!.length;
      if (size < 1 || size > 8) throw const FormatException();
      for (final e
          in ((data['_log'] as Json?) ?? <String, dynamic>{}).entries) {
        final ids = Set<int>.from(e.value as List);
        if (DateTime.tryParse(e.key) == null ||
            ids.any((id) => id < 0 || id >= size)) {
          throw const FormatException();
        }
        log[e.key] = ids;
      }
    }
    if (ids.isNotEmpty) {
      tasks = (data['tasks'] as List).cast<Json>().map(RankedTask.new).toList();
      final all = quadrantKeys.expand((k) => ids[k]!).toList();
      for (final order in [all, ids['ranked']!]) {
        if (tasks.isEmpty ||
            order.length != tasks.length ||
            order.toSet().length != tasks.length ||
            order.any((i) => i < 1 || i > tasks.length)) {
          throw const FormatException();
        }
      }
    }
  }
  final ids = <String, List<int>>{};
  final lines = <String, List<String>>{};
  List<RankedTask> tasks = [];
  List<ExecutionBlock> blocks = [];
  List<SessionInterval> intervals = [];
  List<CheckGroup> groups = [];
}
