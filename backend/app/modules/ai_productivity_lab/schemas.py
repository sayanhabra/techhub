import json
from datetime import datetime
from typing import Literal

from pydantic import UUID4, BaseModel, ConfigDict, Field, ValidationInfo, field_validator

from .decisions import DECISIONS, DecisionInput, DecisionResult
from .execution import EXECUTION, ExecutionInput, ExecutionResult
from .meetings import MEETINGS, MeetingInput, MeetingResult
from .planning import (
    CONTRACTS,
    BreakdownInput,
    DailyInput,
    GoalInput,
    Plan,
    ProjectInput,
    WeeklyInput,
    validate_dates,
)
from .registry import TOOLS, Category, ToolId

ALL_CONTRACTS = {**CONTRACTS, **MEETINGS, **DECISIONS, **EXECUTION}


class ToolInfo(BaseModel):
    id: ToolId
    category: Category
    available: bool
    credits: int | None
    premium_only: bool
    max_input_chars: int
    max_task_lines: int | None
    horizon_days: int | None


class Catalog(BaseModel):
    upgrade_url: str | None = None
    credit_packs_url: str | None = None
    tools: list[ToolInfo]
    max_input_chars: int


class GenerateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    request_id: UUID4
    tool_id: ToolId
    language: Literal["en", "bn", "hi"]
    inputs: (
        ExecutionInput
        | DecisionInput
        | MeetingInput
        | DailyInput
        | WeeklyInput
        | GoalInput
        | ProjectInput
        | BreakdownInput
    )
    expected_credits: int = Field(strict=True, ge=0)

    @field_validator("inputs", mode="before")
    @classmethod
    def parse_inputs(cls, value: object, info: ValidationInfo):
        tool = info.data.get("tool_id")
        if tool not in ALL_CONTRACTS:
            raise ValueError("Unknown productivity tool")
        payload = json.dumps(value, ensure_ascii=False, separators=(",", ":"))
        if len(payload) > TOOLS[tool].input_chars:
            raise ValueError("Productivity input too large")
        source = ALL_CONTRACTS[tool][0].model_validate_json(payload, strict=True)
        validate_dates(source, tool)
        return source


class GenerateResult(BaseModel):
    tool_id: ToolId
    data: ExecutionResult | DecisionResult | MeetingResult | Plan
    credits_used: int
    remaining_credits: int


class Activity(BaseModel):
    tool_id: ToolId
    created_at: datetime
