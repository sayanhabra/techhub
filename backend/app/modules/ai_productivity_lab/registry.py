from dataclasses import dataclass, replace
from enum import StrEnum

from app.core.config import Settings


class Category(StrEnum):
    PLANNING = "planning"
    MEETINGS = "meetings"
    DECISIONS = "decisions"
    EXECUTION = "execution"


class ToolId(StrEnum):
    DAILY_PLANNER = "daily_planner"
    WEEKLY_PLANNER = "weekly_planner"
    GOAL_PLANNER = "goal_planner"
    PROJECT_PLANNER = "project_planner"
    TASK_BREAKDOWN = "task_breakdown"
    MEETING_AGENDA = "meeting_agenda"
    MEETING_SUMMARY = "meeting_summary"
    ACTION_ITEM_EXTRACTOR = "action_item_extractor"
    MEETING_FOLLOWUP_PLANNER = "meeting_followup_planner"
    DECISION_MATRIX = "decision_matrix"
    PROS_CONS_ANALYZER = "pros_cons_analyzer"
    SWOT_ANALYZER = "swot_analyzer"
    ROOT_CAUSE_ANALYZER = "root_cause_analyzer"
    PRIORITY_MATRIX = "priority_matrix"
    TIME_BLOCK_PLANNER = "time_block_planner"
    FOCUS_SESSION_PLANNER = "focus_session_planner"
    SOP_GENERATOR = "sop_generator"
    CHECKLIST_GENERATOR = "checklist_generator"
    WORKFLOW_OPTIMIZER = "workflow_optimizer"
    HABIT_PLANNER = "habit_planner"


@dataclass(frozen=True)
class ToolSpec:
    category: Category
    # Both an approved instruction and price are required before activation.
    instruction: str
    tokens: int
    input_chars: int
    horizon_days: int | None = None
    credits: int | None = None
    premium_only: bool = False

    def available(self, settings: Settings) -> bool:
        return (
            bool(self.instruction.strip())
            and self.credits is not None
            and self.credits > 0
            and 0 < self.tokens <= TOKEN_LIMIT
            and 0 < self.input_chars <= MAX_INPUT
            and settings.ai_provider != "stub"
            and bool(settings.ai_api_key)
        )


TOOLS = {
    ToolId.DAILY_PLANNER: ToolSpec(
        Category.PLANNING,
        (
            "Build a realistic daily schedule in HH:MM local time. Exclude busy intervals "
            "and reserve requested break_minutes in gaps. Never overlap. Warn about "
            "deferred tasks. Include actionable breaks."
            " Use at most 12 work blocks. If a task cannot fit, name it in warnings."
        ),
        credits=2,
        tokens=1200,
        input_chars=4200,
        horizon_days=366,
    ),
    ToolId.WEEKLY_PLANNER: ToolSpec(
        Category.PLANNING,
        (
            "Plan seven consecutive days from week. hours is net availability in date "
            "order. Respect commitments and rest days. Zero hours means zero minutes and "
            "empty priorities. Flag overload."
            " Use ISO dates and at most three priorities per active day. Make review items "
            "observable."
        ),
        credits=3,
        tokens=1650,
        input_chars=4300,
        horizon_days=366,
    ),
    ToolId.GOAL_PLANNER: ToolSpec(
        Category.PLANNING,
        (
            "State a realistic goal. Supply weekly or monthly actions through target,"
            " measurable metrics, paired risks and mitigations and one concrete first "
            "action. Avoid guarantees."
            " Use proposed relative week or month ranges from now, with no invented calendar "
            "deadlines."
        ),
        credits=2,
        tokens=1200,
        input_chars=4800,
        horizon_days=1826,
    ),
    ToolId.PROJECT_PLANNER: ToolSpec(
        Category.PLANNING,
        (
            "Plan feasible phases through deadline. Assign roles for actual team size. One "
            "person owns all solo work. Provide ordered work, dependencies, effort ranges "
            "and risks within constraints."
            " Use up to eight assignments. A dependency is a 1-based earlier work index. "
            "Label effort as an estimate."
        ),
        credits=3,
        tokens=2200,
        input_chars=5600,
        horizon_days=730,
    ),
    ToolId.TASK_BREAKDOWN: ToolSpec(
        Category.PLANNING,
        (
            "Break down the parent task at requested granularity with acceptance criteria "
            "and definition of done. Do not assume repository structure, files or completed"
            " work."
            " Use 2 to 6 concise steps where feasible. Give one acceptance check per step. "
            "Dependencies are 1-based earlier indices. Effort is estimated."
        ),
        credits=1,
        tokens=800,
        input_chars=3500,
        horizon_days=366,
    ),
    ToolId.MEETING_AGENDA: ToolSpec(
        Category.MEETINGS,
        (
            "Create a proposed meeting agenda. Allocate whole minutes to each agenda item"
            " and separate closing actions. Their combined total must fit duration. "
            "Include discussion topics, preparation and expected decisions, never "
            "decisions already made."
            " Use up to six agenda topics and one closing block. When no decision is proposed "
            "use an empty expected_decisions list."
        ),
        credits=2,
        tokens=1200,
        input_chars=4800,
    ),
    ToolId.MEETING_SUMMARY: ToolSpec(
        Category.MEETINGS,
        (
            "Summarize only the supplied notes at the requested detail. No inferred "
            "attendees, commitments, dates, decisions or assignments. Distinguish "
            "discussion from final decisions. Include only supported unresolved questions"
            " and next topics."
            " Use short exact evidence for discussion, decisions and each action. Prioritize "
            "decisions and actions over background."
        ),
        credits=2,
        tokens=1800,
        input_chars=6000,
    ),
    ToolId.ACTION_ITEM_EXTRACTOR: ToolSpec(
        Category.MEETINGS,
        (
            "Extract only actual tasks explicitly raised in the text. Include only stated"
            " dependencies. Use unknown priority unless explicitly indicated. Return an "
            "empty action_items array if no tasks are stated."
            " Keep evidence to the shortest exact span establishing the task and any owner or "
            "deadline. Never turn a question into an assignment."
        ),
        credits=2,
        tokens=1500,
        input_chars=5700,
    ),
    ToolId.MEETING_FOLLOWUP_PLANNER: ToolSpec(
        Category.MEETINGS,
        (
            "Propose a follow-up timeline with relative timing within any deadline. Use "
            "only explicitly assigned owners supported by evidence, otherwise null. "
            "Suggest reminders and review checkpoints. Distinguish open decisions. Never "
            "contact anyone, send messages or schedule events."
            " Use null evidence for an unsupported suggested step and null owner. Keep "
            "pending decisions distinct from commitments."
        ),
        credits=2,
        tokens=1250,
        input_chars=5000,
        horizon_days=366,
    ),
    ToolId.DECISION_MATRIX: ToolSpec(
        Category.DECISIONS,
        (
            "Compare alternatives under the supplied criteria. Return one advantage and "
            "one risk per alternative in input order. State assumptions. Never generate "
            "scores, weights, totals, numeric rankings or a winner. Suggest how to verify"
            " the decision."
            " Identify missing evidence for the most important criterion. Leave all "
            "arithmetic to the caller."
        ),
        credits=2,
        tokens=1050,
        input_chars=4200,
    ),
    ToolId.PROS_CONS_ANALYZER: ToolSpec(
        Category.DECISIONS,
        (
            "Assess each option against priorities and constraints. For pros, cons, "
            "short_term and long_term return exactly one concise entry per alternative in"
            " input order. Describe possible implications, not certain outcomes."
            " Separate near-term costs from longer-term effects. Record missing information "
            "explicitly."
        ),
        credits=2,
        tokens=1350,
        input_chars=4800,
    ),
    ToolId.SWOT_ANALYZER: ToolSpec(
        Category.DECISIONS,
        (
            "Analyze internal strengths and weaknesses and external opportunities and "
            "threats. Return only inferred hypotheses in each quadrant, not repetitions "
            "of supplied notes. Use empty lists if unsupported. Never claim current "
            "market facts or research. Link strategic actions to assumptions."
            " Limit each quadrant to three concise hypotheses. Propose a concrete validation step."
        ),
        credits=3,
        tokens=1600,
        input_chars=5400,
    ),
    ToolId.ROOT_CAUSE_ANALYZER: ToolSpec(
        Category.DECISIONS,
        (
            "Restate the problem. Provide exactly five sequential why questions, each "
            "with a possible explanation or an explicit unknown. Treat all causes as "
            "hypotheses. Do not invent evidence or claim confirmation. Suggest evidence "
            "to gather and distinguish corrective and preventive actions."
            " For each hypothetical cause identify a check that could disprove it."
        ),
        credits=3,
        tokens=1400,
        input_chars=5200,
    ),
    ToolId.PRIORITY_MATRIX: ToolSpec(
        Category.EXECUTION,
        (
            "Classify 1-based task indices using deadlines, importance and effort. do_now"
            " is urgent and important; schedule important but not urgent; delegate urgent"
            " but lower value; defer means postpone or consider dropping. Include each "
            "index exactly once across quadrants. Return all indices again in ranked "
            "next-action order."
            " Return integer IDs only. A missing deadline alone does not establish urgency."
        ),
        credits=1,
        tokens=450,
        input_chars=5300,
    ),
    ToolId.TIME_BLOCK_PLANNER: ToolSpec(
        Category.EXECUTION,
        (
            "Plan ordered nonoverlapping same-day HH:MM blocks inside start and end. "
            "Never schedule over busy commitments. Include at least one focus_block "
            "aligned with energy. Allocate exactly break_minutes total pause minutes "
            "(default zero). Recommend how to handle overflow. Use concise labels."
            " Prefer at most twelve concise blocks. Name tasks that cannot fit in overflow."
        ),
        credits=2,
        tokens=1200,
        input_chars=4200,
    ),
    ToolId.FOCUS_SESSION_PLANNER: ToolSpec(
        Category.EXECUTION,
        (
            "Give a practical preparation checklist, distraction management suggestions "
            "and observable completion criteria for this task. Timing is calculated "
            "separately. Do not prescribe times or claim medical or mental health "
            "benefits."
            " Use at most three items per list. Do not emit interval or duration fields."
        ),
        credits=1,
        tokens=650,
        input_chars=2800,
    ),
    ToolId.SOP_GENERATOR: ToolSpec(
        Category.EXECUTION,
        (
            "Draft an SOP from the process notes and resources. State the responsible "
            "role, operational scope and ordered steps without numbering. Include quality"
            " checks and exception handling. Never invent organization policies, "
            "approvals or regulations. Flag unknown requirements for verification."
            " Use observable step outcomes. Identify stop conditions and where a human must "
            "verify an exception."
        ),
        credits=3,
        tokens=1800,
        input_chars=5500,
    ),
    ToolId.CHECKLIST_GENERATOR: ToolSpec(
        Category.EXECUTION,
        (
            "Create a concise categorized checklist matching the requested detail and "
            "type. Mark each item required or optional. Give verifiable completion "
            "criteria. Do not claim the work is done or invent policies."
            " Use 1 to 4 groups with at most 12 items in total. Keep each item short and "
            "independently checkable."
        ),
        credits=1,
        tokens=800,
        input_chars=3600,
    ),
    ToolId.WORKFLOW_OPTIMIZER: ToolSpec(
        Category.EXECUTION,
        (
            "Review the existing workflow, resources, bottlenecks and constraints. Preserve "
            "dependencies and safeguards. Flag possible redundancies only when supported. "
            "Give ordered optimized steps, ordered rollout steps, risks, assumptions and "
            "manual next actions. Benefits are uncertain estimates; avoid invented numbers. "
            "Do not claim to integrate, execute or automate anything. Suggest manual steps only."
            " Use at most five optimized steps and five rollout steps. Label benefits as "
            "estimates and explain the assumptions."
        ),
        credits=3,
        tokens=1700,
        input_chars=5800,
    ),
    ToolId.HABIT_PLANNER: ToolSpec(
        Category.EXECUTION,
        (
            "Design a gentle habit starting with one small action. Provide one schedule slot "
            "per supplied ISO weekday (Monday=1) within available_minutes per day. Include "
            "a routine cue, flexible weekly progression (one entry per week), suggested manual "
            "reminders, a simple checklist, review checkpoints and missed-day recovery. "
            "No streak pressure, guilt, catch-up quotas, guaranteed results, medical claims "
            "or actual notifications. Use short, supportive phrasing."
            " Prefer two to four weeks of optional progression. Never invent a clock time or "
            "start date."
        ),
        credits=1,
        tokens=1200,
        input_chars=4700,
    ),
}

MAX_INPUT = 6000
MAX_OUTPUT = 12000
TOKEN_LIMIT = 2200
TASK_PREFIX = "prod:"


def configured_tool(tool: ToolId, settings: Settings) -> ToolSpec:
    # Both catalog and generation resolve the same server policy.
    spec = TOOLS[tool]
    return replace(
        spec,
        credits=settings.ai_productivity_costs.get(tool.value, spec.credits),
        premium_only=spec.premium_only or tool.value in settings.ai_productivity_premium_tools,
    )
