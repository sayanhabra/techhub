"""Bounded execution contracts and deterministic time allocation."""

from datetime import date
from typing import Annotated, Literal

from pydantic import Field, model_validator

from .planning import Detail, Items, OptionalText, Strict, TaskList, Text, Warnings, Window
from .registry import ToolId


class Task(Strict):
    task: Text
    importance: Literal["high", "medium", "low"]
    deadline: date | None = None
    effort: int | None = Field(default=None, ge=1, le=60000)


class PriorityInput(Strict):
    tasks: list[Task] = Field(min_length=1, max_length=16)


class PriorityAdvice(Strict):
    do_now: list[int] = Field(max_length=16)
    schedule: list[int] = Field(max_length=16)
    delegate: list[int] = Field(max_length=16)
    defer: list[int] = Field(max_length=16)
    ranked: list[int] = Field(min_length=1, max_length=16)


class PriorityResult(PriorityAdvice):
    tasks: list[Task]


class TimeInput(Window):
    tasks: TaskList
    break_minutes: int = Field(default=0, ge=0, le=720)
    busy: list[Window] = Field(default_factory=list, max_length=12)
    energy: Detail

    @model_validator(mode="after")
    def check_capacity(self):
        check_windows(self, [])
        if self.minutes <= self.break_minutes + sum(item.minutes for item in self.busy):
            raise ValueError("No work time available")
        return self


class Block(Window):
    kind: Literal["work_block", "focus_block", "pause"]
    label: Text


class TimeResult(Strict):
    blocks: list[Block] = Field(min_length=1, max_length=24)
    overflow: Warnings


def check_windows(source: TimeInput, blocks: list[Block]) -> None:
    cursor = source.start
    for item in sorted([*source.busy, *blocks], key=lambda entry: entry.start):
        if item.minutes <= 0 or item.start < cursor or item.end > source.end:
            raise ValueError("Invalid or overlapping window")
        cursor = item.end
    if blocks:
        if blocks != sorted(blocks, key=lambda entry: entry.start):
            raise ValueError("Unordered blocks")
        if not any(item.kind == "focus_block" for item in blocks):
            raise ValueError("No focus time")
        if sum(item.minutes for item in blocks if item.kind == "pause") != source.break_minutes:
            raise ValueError("Incorrect break allocation")


class FocusInput(Strict):
    task: Detail
    duration: int = Field(ge=5, le=480)
    focus_minutes: int = Field(ge=5, le=180)
    rest_minutes: int = Field(ge=0, le=60)


class FocusAdvice(Strict):
    preparation: Items
    distractions: Items
    completion: Items


class Interval(Strict):
    kind: Literal["focus_block", "pause"]
    minutes: int = Field(ge=1, le=180)


class FocusResult(FocusAdvice):
    intervals: list[Interval]
    duration: int


def intervals(source: FocusInput) -> list[Interval]:
    remaining = source.duration
    result = []
    while remaining:
        work = min(remaining, source.focus_minutes)
        result.append(Interval(kind="focus_block", minutes=work))
        remaining -= work
        if remaining and source.rest_minutes:
            pause = min(remaining, source.rest_minutes)
            result.append(Interval(kind="pause", minutes=pause))
            remaining -= pause
    return result


class SopInput(Strict):
    process: Text
    objective: Detail
    role: Text
    resources: Detail
    notes: Detail


class SopResult(Strict):
    purpose: Text
    scope: Text
    prerequisites: Warnings
    procedure: Items
    quality: Items
    exceptions: Items
    completion: Items


class ChecklistInput(Strict):
    objective: Detail
    checklist_type: Text
    detail: Literal["brief", "standard", "detailed"]
    context: OptionalText = ""


class CheckItem(Strict):
    label: Text
    required: bool


class Group(Strict):
    category: Text
    items: list[CheckItem] = Field(min_length=1, max_length=10)


class ChecklistResult(Strict):
    groups: list[Group] = Field(min_length=1, max_length=4)
    completion: Items

    @model_validator(mode="after")
    def total_items(self):
        if sum(len(group.items) for group in self.groups) > 12:
            raise ValueError("Checklist exceeds item budget")
        return self


class WorkflowInput(Strict):
    workflow: Detail
    dependencies: Detail
    resources: Detail
    bottlenecks: Detail
    outcome: Detail
    limits: OptionalText = ""


class WorkflowResult(Strict):
    overview: Text
    obstacles: Items
    redundant: Warnings
    optimized: Items
    implementation: Items
    estimates: Items
    risks: Items
    assumptions: Items
    manual_actions: Items


Weekday = Annotated[int, Field(ge=1, le=7)]


class HabitInput(Strict):
    objective: Detail
    days: list[Weekday] = Field(min_length=1, max_length=7)
    available_minutes: int = Field(ge=1, le=720)
    preferred: Detail
    routine: Detail
    constraints: OptionalText = ""

    @model_validator(mode="after")
    def distinct_days(self):
        if len(set(self.days)) != len(self.days):
            raise ValueError("Duplicate weekday")
        return self


class HabitSlot(Strict):
    day: Weekday
    minutes: int = Field(ge=1, le=720)
    cue: Text


class HabitResult(Strict):
    starting_action: Text
    habit_schedule: list[HabitSlot] = Field(min_length=1, max_length=7)
    progression: list[Text] = Field(min_length=2, max_length=8)
    reminders: Items
    habit_checks: list[Text] = Field(min_length=1, max_length=8)
    checkpoints: Items
    recovery: Text


ExecutionInput = (
    WorkflowInput | HabitInput | PriorityInput | TimeInput | FocusInput | SopInput | ChecklistInput
)
ExecutionResult = (
    WorkflowResult
    | HabitResult
    | PriorityResult
    | TimeResult
    | FocusResult
    | SopResult
    | ChecklistResult
)

EXECUTION = {
    ToolId.WORKFLOW_OPTIMIZER: (WorkflowInput, WorkflowResult),
    ToolId.HABIT_PLANNER: (HabitInput, HabitResult),
    ToolId.PRIORITY_MATRIX: (PriorityInput, PriorityAdvice),
    ToolId.TIME_BLOCK_PLANNER: (TimeInput, TimeResult),
    ToolId.FOCUS_SESSION_PLANNER: (FocusInput, FocusAdvice),
    ToolId.SOP_GENERATOR: (SopInput, SopResult),
    ToolId.CHECKLIST_GENERATOR: (ChecklistInput, ChecklistResult),
}


def finish_execution(source: ExecutionInput, advice: Strict) -> ExecutionResult:
    if isinstance(source, WorkflowInput) and isinstance(advice, WorkflowResult):
        return advice
    if isinstance(source, HabitInput) and isinstance(advice, HabitResult):
        if sorted(s.day for s in advice.habit_schedule) != sorted(source.days):
            raise ValueError("Habit schedule does not match availability")
        if any(s.minutes > source.available_minutes for s in advice.habit_schedule):
            raise ValueError("Habit exceeds daily budget")
        return advice.model_copy(
            update={"habit_schedule": sorted(advice.habit_schedule, key=lambda slot: slot.day)}
        )
    if isinstance(source, PriorityInput) and isinstance(advice, PriorityAdvice):
        expected = list(range(1, len(source.tasks) + 1))
        ids = advice.do_now + advice.schedule + advice.delegate + advice.defer
        if sorted(ids) != expected or sorted(advice.ranked) != expected:
            raise ValueError("Each task must occur once per classification and ranking")
        return PriorityResult(tasks=source.tasks, **advice.model_dump())
    if isinstance(source, TimeInput) and isinstance(advice, TimeResult):
        check_windows(source, advice.blocks)
        return advice
    if isinstance(source, FocusInput) and isinstance(advice, FocusAdvice):
        return FocusResult(
            duration=source.duration, intervals=intervals(source), **advice.model_dump()
        )
    if isinstance(advice, (SopResult, ChecklistResult)):
        return advice
    raise ValueError("Unexpected execution result")
