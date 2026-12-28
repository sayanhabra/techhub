import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../domain/productivity.dart';

extension ProductivityLabels on AppLocalizations {
  String toolLabel(ProductivityTool tool) => switch (tool) {
    ProductivityTool.dailyPlanner => productivityDailyPlanner,
    ProductivityTool.weeklyPlanner => productivityWeeklyPlanner,
    ProductivityTool.goalPlanner => productivityGoalPlanner,
    ProductivityTool.projectPlanner => productivityProjectPlanner,
    ProductivityTool.taskBreakdown => productivityTaskBreakdown,
    ProductivityTool.meetingAgenda => productivityMeetingAgenda,
    ProductivityTool.meetingSummary => productivityMeetingSummary,
    ProductivityTool.actionItemExtractor => productivityActionItemExtractor,
    ProductivityTool.meetingFollowupPlanner =>
      productivityMeetingFollowupPlanner,
    ProductivityTool.decisionMatrix => productivityDecisionMatrix,
    ProductivityTool.prosConsAnalyzer => productivityProsConsAnalyzer,
    ProductivityTool.swotAnalyzer => productivitySwotAnalyzer,
    ProductivityTool.rootCauseAnalyzer => productivityRootCauseAnalyzer,
    ProductivityTool.priorityMatrix => productivityPriorityMatrix,
    ProductivityTool.timeBlockPlanner => productivityTimeBlockPlanner,
    ProductivityTool.focusSessionPlanner => productivityFocusSessionPlanner,
    ProductivityTool.sopGenerator => productivitySopGenerator,
    ProductivityTool.checklistGenerator => productivityChecklistGenerator,
    ProductivityTool.workflowOptimizer => productivityWorkflowOptimizer,
    ProductivityTool.habitPlanner => productivityHabitPlanner,
  };
  String categoryLabel(ProductivityCategory category) => switch (category) {
    ProductivityCategory.planning => productivityPlanning,
    ProductivityCategory.meetings => productivityMeetings,
    ProductivityCategory.decisions => productivityDecisions,
    ProductivityCategory.execution => productivityExecution,
  };
  String toolDescription(ProductivityTool tool) => switch (tool) {
    ProductivityTool.dailyPlanner => labUiDailyPlanner,
    ProductivityTool.weeklyPlanner => labUiWeeklyPlanner,
    ProductivityTool.goalPlanner => labUiGoalPlanner,
    ProductivityTool.projectPlanner => labUiProjectPlanner,
    ProductivityTool.taskBreakdown => labUiTaskBreakdown,
    ProductivityTool.meetingAgenda => labUiMeetingAgenda,
    ProductivityTool.meetingSummary => labUiMeetingSummary,
    ProductivityTool.actionItemExtractor => labUiActionItemExtractor,
    ProductivityTool.meetingFollowupPlanner => labUiMeetingFollowupPlanner,
    ProductivityTool.decisionMatrix => labUiDecisionMatrix,
    ProductivityTool.prosConsAnalyzer => labUiProsConsAnalyzer,
    ProductivityTool.swotAnalyzer => labUiSwotAnalyzer,
    ProductivityTool.rootCauseAnalyzer => labUiRootCauseAnalyzer,
    ProductivityTool.priorityMatrix => labUiPriorityMatrix,
    ProductivityTool.timeBlockPlanner => labUiTimeBlockPlanner,
    ProductivityTool.focusSessionPlanner => labUiFocusSessionPlanner,
    ProductivityTool.sopGenerator => labUiSopGenerator,
    ProductivityTool.checklistGenerator => labUiChecklistGenerator,
    ProductivityTool.workflowOptimizer => labUiWorkflowOptimizer,
    ProductivityTool.habitPlanner => labUiHabitPlanner,
  };
}
