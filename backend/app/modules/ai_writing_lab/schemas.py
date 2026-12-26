import re
from collections import Counter
from datetime import datetime
from enum import StrEnum
from typing import Annotated, Literal
from uuid import UUID

from pydantic import UUID4, BaseModel, ConfigDict, Field, StringConstraints, model_validator

from .communication import COMM_FIELDS, FORMATS, validate_options
from .creative import ONLY, TOOLS, CreativeOutput
from .creative import validate_brief as validate_creative
from .creator import CREATOR_ONLY, CREATORS, CreatorOutput, validate_creator
from .marketing import (
    FIELDS,
    MARKETING_ONLY,
    MarketingOutput,
)
from .marketing import validate_options as validate_marketing

Option = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=300)]


CONTENT_TYPES = {
    "article": "Write an article with an opening, useful section headings and a conclusion.",
    "paragraph": "Write one cohesive paragraph with a single central idea.",
    "introduction": "Write only an opening that sets context and introduces the main idea.",
    "conclusion": "Write only a closing that synthesizes the main idea without new claims.",
    "product": "Write product copy connecting supplied features to benefits. Invent no specs.",
    "website": "Write scannable web copy with a headline, short sections and a next step.",
    "informational": "Explain the subject clearly and objectively with helpful examples.",
    "promotional": "Write persuasive promotional copy with a clear call to action.",
}


EDIT_MODES = {
    "grammar_corrector": {"minimal", "standard", "thorough"},
    "text_rewriter": {
        "standard",
        "simple",
        "professional",
        "creative",
        "academic",
        "shorter",
        "more_detailed",
    },
    "text_resizer": {"expand", "shorten"},
    "tone_changer": set(),
}


SUMMARY_FORMATS = {
    "short": "Give a concise overview in a few sentences.",
    "detailed": "Explain the main ideas, supporting evidence and caveats in paragraphs.",
    "bullets": "Use one standalone bullet per main point, separated by newlines.",
    "takeaways": "Lead with the core lesson and put important lessons in key_points.",
    "executive": "Prioritize outcomes, risks and decisions stated by the source.",
    "student": "Explain simply for a student and clarify terms using source context only.",
}
RESIZE_SOURCES = {
    "expand": {"sentence", "paragraph", "notes", "outline"},
    "shorten": {"article", "message", "caption", "long_paragraph"},
}


class Availability(StrEnum):
    AVAILABLE = "available"
    COMING_SOON = "coming_soon"


class WritingRequest(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)
    tool_id: str = Field(min_length=1, max_length=64)
    input_text: str = Field(min_length=1, max_length=8000)
    language: Literal["en", "bn", "hi"] = "en"
    tone: Literal[
        "neutral",
        "professional",
        "friendly",
        "formal",
        "casual",
        "persuasive",
        "empathetic",
        "confident",
    ] = "neutral"
    length: Literal["short", "medium", "long"] = "medium"
    options: dict[
        Literal[
            "audience",
            "context",
            "keywords",
            "format",
            "content_type",
            "instructions",
            "mode",
            "source_type",
            "recipient_role",
            "key_points",
            "sender",
            "date",
            "sender_address",
            "recipient_address",
            "platform",
            "emoji",
            "count",
            "benefit",
            "cta",
            "category",
            "features",
            "specifications",
            "style",
            "source_language",
            "explain",
            "genre",
        ],
        Option,
    ] = Field(default_factory=dict)
    request_id: UUID4
    expected_credits: int | None = Field(default=None, ge=0)

    @model_validator(mode="after")
    def validate_brief(self) -> "WritingRequest":
        if self.tool_id in TOOLS:
            validate_creative(self.tool_id, self.input_text, self.options, self.language)
            return self
        if self.options.keys() & ONLY:
            raise ValueError("Unexpected creative fields")
        if self.tool_id in CREATORS:
            validate_creator(self.tool_id, self.input_text, self.options)
            return self
        if self.options.keys() & CREATOR_ONLY:
            raise ValueError("Unexpected creator fields")
        if self.tool_id in FIELDS:
            if len(self.input_text) > 2000:
                raise ValueError("Marketing input exceeds limit")
            validate_marketing(self.tool_id, self.options)
            return self
        if self.options.keys() & MARKETING_ONLY:
            raise ValueError("Unexpected marketing options")
        if self.tool_id in FORMATS:
            validate_options(self.tool_id, self.options)
            if len(self.input_text) > (4000 if self.tool_id == "reply_generator" else 2000):
                raise ValueError("Communication input too long")
            return self
        if self.options.keys() & COMM_FIELDS:
            raise ValueError("Unsupported communication field")
        if self.tool_id == "text_summarizer":
            if (
                self.options.keys() != {"format"}
                or self.options["format"] not in SUMMARY_FORMATS
                or self.tone != "neutral"
                or len(self.input_text) > 7000
            ):
                raise ValueError("Invalid summary settings or input length")
            return self
        if self.tool_id == "text_resizer":
            mode = self.options.get("mode", "")
            if mode not in RESIZE_SOURCES or self.options.keys() - {"mode", "source_type"}:
                raise ValueError("Invalid resize mode")
            if (
                "source_type" in self.options
                and self.options["source_type"] not in RESIZE_SOURCES[mode]
            ):
                raise ValueError("Unsupported source type")
            if len(self.input_text) > (3999 if mode == "expand" else 4000):
                raise ValueError("Invalid source length")
            return self
        if "source_type" in self.options:
            raise ValueError("Unsupported source type")
        if self.tool_id in EDIT_MODES:
            if len(self.input_text) > 4000 or self.length != "medium":
                raise ValueError("Invalid editing input length")
            if self.tool_id == "tone_changer":
                if self.tone == "neutral" or self.options:
                    raise ValueError("Select a supported target tone")
            elif (
                self.tone != "neutral"
                or self.options.keys() != {"mode"}
                or self.options["mode"] not in EDIT_MODES[self.tool_id]
            ):
                raise ValueError("Invalid editing mode")
            if self.options.get("mode") == "more_detailed" and len(self.input_text) >= 4000:
                raise ValueError("Allow space for expansion")
            return self
        if "mode" in self.options or self.tone not in {
            "neutral",
            "professional",
            "friendly",
            "formal",
        }:
            raise ValueError("Unsupported writing option")
        if self.tool_id == "content_writer":
            if len(self.input_text) > 1500:
                raise ValueError("Topic exceeds 1500 characters")
            if self.options.get("content_type", "article") not in CONTENT_TYPES:
                raise ValueError("Invalid content type")
            if self.options.keys() - {"audience", "keywords", "instructions", "content_type"}:
                raise ValueError("Unsupported brief option")
        elif self.options.keys() & {"content_type", "instructions"}:
            raise ValueError("Unsupported option")
        return self


class WritingResponse(BaseModel):
    model_config = ConfigDict(frozen=True)


class WritingOutput(WritingResponse):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)
    result: str = Field(min_length=1, max_length=8000)
    suggestions: list[Option] = Field(max_length=5)


class ContentOutput(WritingOutput):
    suggested_title: Option
    alternative_title: Option | None = None
    suggestions: list[Option] = Field(min_length=1, max_length=5)


class Correction(WritingResponse):
    model_config = ConfigDict(extra="forbid")
    original: Option
    corrected: Option
    explanation: Option


class GrammarOutput(WritingOutput):
    result: str = Field(min_length=1, max_length=4000)
    corrections: list[Correction] = Field(max_length=10)
    suggestions: list[Option] = Field(default_factory=list, max_length=5)


class RewriteOutput(WritingOutput):
    result: str = Field(min_length=1, max_length=4000)


class ToneOutput(WritingOutput):
    result: str = Field(min_length=1, max_length=4000)


class ResizeOutput(WritingOutput):
    result: str = Field(min_length=1, max_length=4000)


EDIT_OUTPUTS = {
    "grammar_corrector": GrammarOutput,
    "text_rewriter": RewriteOutput,
    "tone_changer": ToneOutput,
    "text_resizer": ResizeOutput,
}


def validate_edit(body: WritingRequest, text: str) -> WritingOutput:
    output = EDIT_OUTPUTS[body.tool_id].model_validate_json(text, strict=True)
    source, result = body.input_text, output.result
    mode = body.options.get("mode")
    if mode in {"shorten", "shorter"} and len(result) >= len(source):
        raise ValueError("Result was not shorter")
    if mode in {"expand", "more_detailed"} and len(result) <= len(source):
        raise ValueError("Result was not longer")
    numbers = r"[+-]?\d+(?:[.,:/-]\d+)*%?"
    if Counter(re.findall(numbers, source)) != Counter(re.findall(numbers, result)):
        raise ValueError("Numeric values changed")
    if isinstance(output, GrammarOutput):
        if (source != result) != bool(output.corrections):
            raise ValueError("Correction list does not match the edit")
        for change in output.corrections:
            if (
                change.original not in source
                or change.corrected not in result
                or change.original == change.corrected
            ):
                raise ValueError("Invalid correction excerpts")
    return output


class SummaryOutput(WritingResponse):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)
    title: Option
    summary: str = Field(min_length=1, max_length=4000)
    key_points: list[Option] = Field(max_length=8)
    suggested_actions: list[Option] = Field(max_length=5)


def validate_summary(body: WritingRequest, text: str) -> SummaryOutput:
    output = SummaryOutput.model_validate_json(text, strict=True)
    if body.options["format"] == "takeaways" and not output.key_points:
        raise ValueError("Missing takeaways")
    if body.options["format"] == "bullets" and not output.summary.startswith(("-", "•", "*")):
        raise ValueError("Missing bullet list")
    numbers = r"[+-]?\d+(?:[.,:/-]\d+)*%?"
    source_numbers = set(re.findall(numbers, body.input_text))
    for section in (output.title, output.summary, *output.key_points, *output.suggested_actions):
        if set(re.findall(numbers, section)) - source_numbers:
            raise ValueError("Unsupported numeric claim")
    return output


class GenerationResponse(WritingOutput):
    idempotent_replay: bool = False
    creative: CreativeOutput | None = None
    marketing: MarketingOutput | CreatorOutput | None = None
    subject: Option | None = None
    alternative_subject: Option | None = None
    body: str | None = None
    title: Option | None = None
    summary: str | None = None
    key_points: list[Option] = Field(default_factory=list)
    suggested_actions: list[Option] = Field(default_factory=list)
    corrections: list[Correction] = Field(default_factory=list)
    suggested_title: Option | None = None
    alternative_title: Option | None = None
    generation_id: UUID
    tool_id: str
    language: Literal["en", "bn", "hi"] = "en"
    prompt_version: str = "v1"
    truncated: bool = False
    input_tokens: int | None = None
    output_tokens: int | None = None
    provider: str
    model: str
    is_mock: bool
    credits_used: int
    remaining_credits: int
    created_at: datetime


class WritingFeature(WritingResponse):
    length_costs: dict[str,int] = Field(default_factory=dict)
    short_input_cost: int | None = None
    short_input_chars: int | None = None
    id: str
    category: str
    estimated_credits: int = Field(ge=0)
    availability: Availability = Availability.COMING_SOON


class WritingCatalog(WritingResponse):
    max_input_chars: int = 8000
    max_output_tokens: int = 2048
    premium_options: tuple[str,...] = ()
    upgrade_url: str | None = None
    credit_packs_url: str | None = None
    tools: tuple[WritingFeature, ...]
