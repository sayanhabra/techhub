"""Text-only meeting contracts. Evidence is checked before a charge commits."""

from datetime import date
from typing import Annotated, Literal

from pydantic import Field, StringConstraints

from .planning import Detail, Items, Strict, Text
from .registry import ToolId

Notes = Annotated[str, StringConstraints(min_length=1, max_length=5600)]
Points = Annotated[list[Text], Field(max_length=12)]
Evidence = Annotated[str, StringConstraints(min_length=1, max_length=200)]


class AgendaInput(Strict):
    objective: Detail
    participants: Detail
    duration: int = Field(ge=5, le=480)
    topics: Detail
    outcomes: Detail


class NotesInput(Strict):
    notes: Notes


class SummaryInput(NotesInput):
    meeting_title: Text | None = None
    meeting_date: date | None = None
    detail: Literal["brief", "standard", "detailed"]


class FollowupInput(Strict):
    summary: Detail
    decisions: Detail | None = None
    questions: Detail | None = None
    actions: Detail | None = None
    deadline: date | None = None


class TimedItem(Strict):
    topic: Text
    minutes: int = Field(ge=1, le=480)


class Agenda(Strict):
    meeting_title: Text
    agenda: list[TimedItem] = Field(min_length=1, max_length=6)
    discussion: Items
    preparation: Points
    expected_decisions: Points
    closing: list[TimedItem] = Field(min_length=1, max_length=1)


class Finding(Strict):
    point: Text
    evidence: Evidence


class Action(Strict):
    task: Text
    owner: Text | None
    due: Text | None
    priority: Literal["high", "medium", "low", "unknown"]
    dependencies: Points
    evidence: Evidence


class Extraction(Strict):
    action_items: list[Action] = Field(max_length=15)


class Summary(Extraction):
    executive: Text
    discussion: list[Finding] = Field(max_length=10)
    decisions: list[Finding] = Field(max_length=10)
    questions: Points
    next_topics: Points


class FollowupStep(Strict):
    when: Text
    task: Text
    owner: Text | None
    evidence: Evidence | None


class Followup(Strict):
    timeline: list[FollowupStep] = Field(min_length=1, max_length=12)
    reminders: Points
    pending_decisions: Points
    checkpoints: Items


MeetingInput = AgendaInput | SummaryInput | NotesInput | FollowupInput
MeetingResult = Agenda | Summary | Extraction | Followup

MEETINGS = {
    ToolId.MEETING_AGENDA: (AgendaInput, Agenda),
    ToolId.MEETING_SUMMARY: (SummaryInput, Summary),
    ToolId.ACTION_ITEM_EXTRACTOR: (NotesInput, Extraction),
    ToolId.MEETING_FOLLOWUP_PLANNER: (FollowupInput, Followup),
}


def validate_meeting(source: MeetingInput, result: MeetingResult) -> None:
    if isinstance(source, AgendaInput) and isinstance(result, Agenda):
        if sum(item.minutes for item in result.agenda + result.closing) > source.duration:
            raise ValueError("Agenda exceeds available time")
    elif isinstance(source, NotesInput) and isinstance(result, Extraction):
        for action in result.action_items:
            if action.evidence not in source.notes or any(
                value is not None and value not in action.evidence
                for value in (action.owner, action.due)
            ):
                raise ValueError("Unverified assignment")
        if isinstance(result, Summary):
            for finding in result.discussion + result.decisions:
                if finding.evidence not in source.notes:
                    raise ValueError("Unsupported statement")
    elif isinstance(source, FollowupInput) and isinstance(result, Followup):
        originals = (source.summary, source.actions, source.decisions, source.questions)
        for step in result.timeline:
            if step.evidence and not any(step.evidence in (s or "") for s in originals):
                raise ValueError("Unsupported context")
            if step.owner and step.owner not in (step.evidence or ""):
                raise ValueError("Unsupported owner")
    else:
        raise ValueError("Meeting contract mismatch")
