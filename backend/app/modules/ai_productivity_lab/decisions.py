"""Decision support. Only the caller can supply scores and weights."""

from typing import Annotated

from pydantic import Field, StringConstraints, model_validator

from .planning import Detail, Items, Strict, Text
from .registry import ToolId

Label = Annotated[str, StringConstraints(min_length=1, max_length=80)]
Score = Annotated[int, Field(ge=0, le=10)]
Weight = Annotated[int, Field(ge=1, le=100)]
Column = Annotated[list[Text], Field(min_length=2, max_length=6)]
Notes = Annotated[str, StringConstraints(max_length=900)]
Inferences = Annotated[list[Text], Field(max_length=3)]


def unique(values: list[str]) -> None:
    if len({value.casefold() for value in values}) != len(values):
        raise ValueError("Labels must be distinct")


class Alternatives(Strict):
    alternatives: list[Label] = Field(min_length=2, max_length=6)

    @model_validator(mode="after")
    def distinct(self):
        unique(self.alternatives)
        return self


class MatrixInput(Alternatives):
    objective: Detail
    criteria: list[Label] = Field(min_length=1, max_length=8)
    weights: list[Weight | None] | None = Field(default=None, max_length=8)
    scores: list[Annotated[list[Score | None], Field(max_length=8)]] | None = Field(
        default=None, max_length=6
    )

    @model_validator(mode="after")
    def dimensions(self):
        unique(self.criteria)
        count = len(self.criteria)
        if self.weights is not None and len(self.weights) != count:
            raise ValueError("Weight count mismatch")
        if self.scores is not None and (
            len(self.scores) != len(self.alternatives)
            or any(len(row) != count for row in self.scores)
        ):
            raise ValueError("Score dimensions mismatch")
        return self


class OptionsInput(Alternatives):
    situation: Detail
    priorities: Detail
    constraints: Notes = ""


class SwotInput(Strict):
    subject: Detail
    strengths: Notes = ""
    weaknesses: Notes = ""
    opportunities: Notes = ""
    threats: Notes = ""
    market: Notes = ""


class IncidentInput(Strict):
    problem: Detail
    symptoms: Detail
    facts: Detail
    incident: Notes = ""
    factors: Notes = ""


class MatrixAdvice(Strict):
    advantages: Column
    risks: Column
    assumptions: Items
    next_action: Text


class MatrixResult(MatrixAdvice):
    alternatives: list[Label]
    criteria: list[Label]
    weights: list[Weight]
    scores: list[list[Score | None]]
    totals: list[float | None]


class OptionsAdvice(Strict):
    pros: Column
    cons: Column
    short_term: Column
    long_term: Column
    tradeoffs: Items
    missing: Items
    next_action: Text


class OptionsResult(OptionsAdvice):
    alternatives: list[Label]


class SwotAdvice(Strict):
    strengths: Inferences
    weaknesses: Inferences
    opportunities: Inferences
    threats: Inferences
    strategy: Items
    assumptions: Items


class SwotResult(SwotAdvice):
    supplied: dict[str, Notes]


class IncidentAdvice(Strict):
    statement: Text
    whys: list[Text] = Field(min_length=5, max_length=5)
    hypotheses: Items
    gaps: Items
    corrective: Items
    preventive: Items


class IncidentResult(IncidentAdvice):
    facts: Detail


DecisionInput = MatrixInput | OptionsInput | SwotInput | IncidentInput
DecisionResult = MatrixResult | OptionsResult | SwotResult | IncidentResult
DECISIONS = {
    ToolId.DECISION_MATRIX: (MatrixInput, MatrixAdvice),
    ToolId.PROS_CONS_ANALYZER: (OptionsInput, OptionsAdvice),
    ToolId.SWOT_ANALYZER: (SwotInput, SwotAdvice),
    ToolId.ROOT_CAUSE_ANALYZER: (IncidentInput, IncidentAdvice),
}


def finish_decision(source: DecisionInput, advice: Strict) -> DecisionResult:
    data = advice.model_dump()
    if isinstance(source, Alternatives):
        names = source.alternatives
        keys = (
            ("advantages", "risks")
            if isinstance(source, MatrixInput)
            else ("pros", "cons", "short_term", "long_term")
        )
        if any(len(data[key]) != len(names) for key in keys):
            raise ValueError("Every option needs a separate assessment")
        if isinstance(source, OptionsInput):
            return OptionsResult(**data, alternatives=names)
        if isinstance(source, MatrixInput):
            width = len(source.criteria)
            weights = [w or 1 for w in (source.weights or [None] * width)]
            scores = source.scores or [[None] * width for _ in names]
            totals = [
                None
                if None in row
                else sum(w * s for w, s in zip(weights, row, strict=True) if s is not None)
                / sum(weights)
                for row in scores
            ]
            return MatrixResult(
                **data,
                alternatives=names,
                criteria=source.criteria,
                weights=weights,
                scores=scores,
                totals=totals,
            )
    if isinstance(source, SwotInput):
        keys = ("strengths", "weaknesses", "opportunities", "threats")
        return SwotResult(**data, supplied={key: getattr(source, key) for key in keys})
    if isinstance(source, IncidentInput):
        return IncidentResult(**data, facts=source.facts)
    raise ValueError("Unknown decision tool")
