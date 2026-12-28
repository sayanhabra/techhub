export 'plans.dart';
import 'plans.dart';

enum ProductivityCategory { planning, meetings, decisions, execution }

enum ProductivityTool {
  dailyPlanner('daily_planner', ProductivityCategory.planning),
  weeklyPlanner('weekly_planner', ProductivityCategory.planning),
  goalPlanner('goal_planner', ProductivityCategory.planning),
  projectPlanner('project_planner', ProductivityCategory.planning),
  taskBreakdown('task_breakdown', ProductivityCategory.planning),
  meetingAgenda('meeting_agenda', ProductivityCategory.meetings),
  meetingSummary('meeting_summary', ProductivityCategory.meetings),
  actionItemExtractor('action_item_extractor', ProductivityCategory.meetings),
  meetingFollowupPlanner(
    'meeting_followup_planner',
    ProductivityCategory.meetings,
  ),
  decisionMatrix('decision_matrix', ProductivityCategory.decisions),
  prosConsAnalyzer('pros_cons_analyzer', ProductivityCategory.decisions),
  swotAnalyzer('swot_analyzer', ProductivityCategory.decisions),
  rootCauseAnalyzer('root_cause_analyzer', ProductivityCategory.decisions),
  priorityMatrix('priority_matrix', ProductivityCategory.execution),
  timeBlockPlanner('time_block_planner', ProductivityCategory.execution),
  focusSessionPlanner('focus_session_planner', ProductivityCategory.execution),
  sopGenerator('sop_generator', ProductivityCategory.execution),
  checklistGenerator('checklist_generator', ProductivityCategory.execution),
  workflowOptimizer('workflow_optimizer', ProductivityCategory.execution),
  habitPlanner('habit_planner', ProductivityCategory.execution);

  const ProductivityTool(this.id, this.category);
  final String id;
  final ProductivityCategory category;

  static final byId = Map<String, ProductivityTool>.unmodifiable(
    <String, ProductivityTool>{for (final tool in values) tool.id: tool},
  );
}

class ToolConfig {
  const ToolConfig(
    this.tool, {
    this.available = false,
    this.credits,
    this.premiumOnly = false,
    this.inputLimit,
    this.taskLines,
    this.horizonDays,
  });
  final ProductivityTool tool;
  final bool available;
  final int? credits;
  final bool premiumOnly;
  final int? inputLimit, taskLines, horizonDays;
  int effectiveLimit(int global) =>
      inputLimit != null && inputLimit! < global ? inputLimit! : global;
}

class ProductivityCatalog {
  const ProductivityCatalog(this.tools, this.inputLimit);
  final List<ToolConfig> tools;
  final int inputLimit;

  static final offline = ProductivityCatalog(
    List.unmodifiable(ProductivityTool.values.map((tool) => ToolConfig(tool))),
    0,
  );

  factory ProductivityCatalog.fromJson(Map<String, dynamic> json) {
    final configs = <ProductivityTool, ToolConfig>{};
    final limit = json['max_input_chars'] as int;
    if (limit < 1 || limit > 6000) throw const FormatException();
    for (final row in json['tools'] as List) {
      final tool = ProductivityTool.byId[row['id']];
      if (tool == null) continue;
      final cost = row['credits'] as int?;
      if (row['category'] != tool.category.name || configs.containsKey(tool)) {
        throw const FormatException();
      }
      configs[tool] = ToolConfig(
        tool,
        available: row['available'] == true && cost != null && cost > 0,
        credits: cost,
        premiumOnly: row['premium_only'] as bool,
        inputLimit: row['max_input_chars'] as int?,
        taskLines: row['max_task_lines'] as int?,
        horizonDays: row['horizon_days'] as int?,
      );
    }
    return ProductivityCatalog(
      List.unmodifiable([
        for (final tool in ProductivityTool.values)
          configs[tool] ?? ToolConfig(tool),
      ]),
      limit,
    );
  }
}

typedef ProductivityActivity = ({ProductivityTool tool, DateTime createdAt});

abstract interface class ProductivityRepository {
  Future<ProductivityCatalog> catalog();
  Future<List<ProductivityActivity>> recent();
  Future<ProductivityResult> generate(ProductivityRequest request);
}
