"""Strict contracts for user input and generated plans."""

from datetime import UTC, date, datetime, timedelta
from typing import Annotated, Literal

from pydantic import (
    AfterValidator,
    BaseModel,
    ConfigDict,
    Field,
    StringConstraints,
    model_validator,
)

from .registry import TOOLS, ToolId

Text = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=240)]
Detail = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=2500)]
OptionalText = Annotated[str, StringConstraints(max_length=800)]
Clock = Annotated[str, StringConstraints(pattern=r"^(?:[01][0-9]|2[0-3]):[0-5][0-9]$")]
Items = Annotated[list[Text], Field(min_length=1, max_length=12)]
Warnings = Annotated[list[Text], Field(max_length=6)]


class Strict(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True, strict=True)


class Window(Strict):
    start: Clock
    end: Clock

    @property
    def minutes(self) -> int:
        def minute(value: str) -> int:
            return int(value[:2]) * 60 + int(value[3:])

        return minute(self.end) - minute(self.start)


MAX_TASK_LINES = 16


def check_task_lines(value: str) -> str:
    if sum(bool(line.strip()) for line in value.splitlines()) > MAX_TASK_LINES:
        raise ValueError("Too many task lines")
    return value


TaskList = Annotated[Detail, AfterValidator(check_task_lines)]


class DailyInput(Window):
    date: date
    tasks: TaskList
    preferences: Detail
    break_minutes: int = Field(default=0, ge=0, le=720)
    busy: list[Window] = Field(default_factory=list, max_length=12)
    constraints: OptionalText = ""

    def check(self, blocks: list[Window]) -> None:
        cursor = self.start
        free = self.minutes
        for block in sorted([*self.busy, *blocks], key=lambda x: x.start):
            if block.start < cursor or block.end > self.end or block.minutes <= 0:
                raise ValueError("Invalid or overlapping interval")
            free -= block.minutes
            cursor = block.end
        if free < self.break_minutes + (0 if blocks else 1):
            raise ValueError("Insufficient time")

    @model_validator(mode="after")
    def feasible(self):
        self.check([])
        return self


class WeeklyInput(Strict):
    week: date
    goals: Detail
    hours: list[Annotated[int, Field(ge=0, le=24)]] = Field(min_length=7, max_length=7)
    commitments: OptionalText = ""
    constraints: OptionalText = ""

    @model_validator(mode="after")
    def feasible(self):
        if not sum(self.hours) or self.week > date.max - timedelta(days=6):
            raise ValueError("No available week")
        return self


class GoalInput(Strict):
    goal: Detail
    target: date
    progress: Detail
    resources: Detail
    constraints: OptionalText = ""


class ProjectInput(Strict):
    name: Text
    objective: Detail
    scope: Detail
    team: int = Field(ge=1, le=50)
    deadline: date
    resources: Detail
    budget: OptionalText = ""
    constraints: OptionalText = ""


class BreakdownInput(Strict):
    description: Detail
    granularity: Literal["coarse", "standard", "fine"]
    stack: OptionalText = ""
    deadline: date | None = None


class Block(Window):
    task: Text


class DailyPlan(Strict):
    schedule: list[Block] = Field(min_length=1, max_length=12)
    priorities: Items
    breaks: Items
    warnings: Warnings
    checklist: Items


class Day(Strict):
    date: date
    minutes: int = Field(ge=0, le=1440)
    priorities: list[Text] = Field(max_length=5)


class WeeklyPlan(Strict):
    days: list[Day] = Field(min_length=7, max_length=7)
    milestones: Items
    review: Items
    warnings: Warnings


class GoalPlan(Strict):
    statement: Text
    milestones: Items
    actions: Items
    metrics: Items
    mitigation: Items
    next_action: Text


class Work(Strict):
    task: Text
    depends_on: list[int] = Field(max_length=12)
    min_minutes: int = Field(ge=1, le=60000)
    max_minutes: int = Field(ge=1, le=60000)


class Assignment(Work):
    role: Text


class Subtask(Work):
    acceptance: Items


class ProjectPlan(Strict):
    phases: Items
    work: list[Assignment] = Field(min_length=1, max_length=8)
    milestones: Items
    roles: Items
    risks: Items
    deliverables: Items


class BreakdownPlan(Strict):
    parent: Text
    subtasks: list[Subtask] = Field(min_length=1, max_length=6)
    done: Items


Plan = DailyPlan | WeeklyPlan | GoalPlan | ProjectPlan | BreakdownPlan
CONTRACTS = {
    ToolId.DAILY_PLANNER: (DailyInput, DailyPlan),
    ToolId.WEEKLY_PLANNER: (WeeklyInput, WeeklyPlan),
    ToolId.GOAL_PLANNER: (GoalInput, GoalPlan),
    ToolId.PROJECT_PLANNER: (ProjectInput, ProjectPlan),
    ToolId.TASK_BREAKDOWN: (BreakdownInput, BreakdownPlan),
}


def validate_plan(source: Strict, result: Plan) -> None:
    if isinstance(source, DailyInput) and isinstance(result, DailyPlan):
        source.check(result.schedule)
        if result.schedule != sorted(result.schedule, key=lambda x: x.start):
            raise ValueError("Out of order")
    if isinstance(source, WeeklyInput) and isinstance(result, WeeklyPlan):
        for offset, day in enumerate(result.days):
            if (
                day.date != source.week + timedelta(days=offset)
                or day.minutes > source.hours[offset] * 60
                or bool(day.minutes) != bool(day.priorities)
            ):
                raise ValueError("Invalid weekly allocation")
    if isinstance(result, (ProjectPlan, BreakdownPlan)):
        tasks = result.work if isinstance(result, ProjectPlan) else result.subtasks
        for number, item in enumerate(tasks, 1):
            if (
                len(set(item.depends_on)) != len(item.depends_on)
                or item.min_minutes > item.max_minutes
                or any(dep < 1 or dep >= number for dep in item.depends_on)
            ):
                raise ValueError("Invalid dependency or effort")


def validate_dates(source: Strict, tool: ToolId) -> None:
    today = datetime.now(UTC).date()
    end = getattr(source, "deadline", None) or getattr(source, "target", None)
    if end and end < today:
        raise ValueError("Past deadline")
    anchor = end or getattr(source, "date", None) or getattr(source, "week", None)
    limit = TOOLS[tool].horizon_days
    if anchor and limit and abs((anchor - today).days) > limit:
        raise ValueError("Planning date outside supported range")
