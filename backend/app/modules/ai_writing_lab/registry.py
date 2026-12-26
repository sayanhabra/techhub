"""Typed server-side registry for all 20 TechHub+ AI Writing Lab tools.

Centralizes per-tool input limits, output token budgets, temperature hints,
prompt versions, allowed option keys, and default credit prices so orchestration
remains data-driven and never trusts client-provided pricing, models, or limits.
"""

from dataclasses import dataclass

SUPPORTED_LANGUAGES: tuple[str, ...] = ("en", "bn", "hi")


@dataclass(frozen=True)
class WritingToolSpec:
    """Server-authoritative execution specification for a single writing tool."""

    tool_id: str
    category: str
    default_credits: int
    max_input_chars: int
    max_output_tokens: int
    temperature: float
    response_schema_name: str
    allowed_options: tuple[str, ...] = ()
    supported_languages: tuple[str, ...] = SUPPORTED_LANGUAGES
    prompt_version: str = "v1"
    length_token_budgets: tuple[tuple[str, int], ...] = ()


WRITING_TOOL_REGISTRY: dict[str, WritingToolSpec] = {
    # ------------------------------------------------------------------
    # Content & Editing (6)
    # ------------------------------------------------------------------
    "content_writer": WritingToolSpec(
        tool_id="content_writer",
        category="editing",
        default_credits=3,
        max_input_chars=1500,
        max_output_tokens=1800,
        temperature=0.5,
        response_schema_name="ContentOutput",
        allowed_options=("audience", "keywords", "instructions", "content_type"),
        length_token_budgets=(("short", 650), ("medium", 1200), ("long", 1800)),
    ),
    "grammar_corrector": WritingToolSpec(
        tool_id="grammar_corrector",
        category="editing",
        default_credits=1,
        max_input_chars=4000,
        max_output_tokens=900,
        temperature=0.1,
        response_schema_name="GrammarOutput",
        allowed_options=("mode",),
    ),
    "text_rewriter": WritingToolSpec(
        tool_id="text_rewriter",
        category="editing",
        default_credits=2,
        max_input_chars=4000,
        max_output_tokens=900,
        temperature=0.4,
        response_schema_name="RewriteOutput",
        allowed_options=("mode",),
    ),
    "text_summarizer": WritingToolSpec(
        tool_id="text_summarizer",
        category="editing",
        default_credits=1,
        max_input_chars=7000,
        max_output_tokens=700,
        temperature=0.2,
        response_schema_name="SummaryOutput",
        allowed_options=("format",),
    ),
    "text_resizer": WritingToolSpec(
        tool_id="text_resizer",
        category="editing",
        default_credits=2,
        max_input_chars=4000,
        max_output_tokens=900,
        temperature=0.3,
        response_schema_name="ResizeOutput",
        allowed_options=("mode", "source_type"),
    ),
    "tone_changer": WritingToolSpec(
        tool_id="tone_changer",
        category="editing",
        default_credits=1,
        max_input_chars=4000,
        max_output_tokens=850,
        temperature=0.35,
        response_schema_name="ToneOutput",
        allowed_options=(),
    ),
    # ------------------------------------------------------------------
    # Communication (4)
    # ------------------------------------------------------------------
    "email_writer": WritingToolSpec(
        tool_id="email_writer",
        category="communication",
        default_credits=2,
        max_input_chars=2000,
        max_output_tokens=800,
        temperature=0.35,
        response_schema_name="EmailOutput",
        allowed_options=("format", "recipient_role", "key_points"),
        length_token_budgets=(("short", 400), ("medium", 600), ("long", 800)),
    ),
    "letter_writer": WritingToolSpec(
        tool_id="letter_writer",
        category="communication",
        default_credits=2,
        max_input_chars=2000,
        max_output_tokens=1000,
        temperature=0.3,
        response_schema_name="LetterOutput",
        allowed_options=(
            "format",
            "recipient_role",
            "key_points",
            "sender",
            "date",
            "sender_address",
            "recipient_address",
        ),
        length_token_budgets=(("short", 450), ("medium", 700), ("long", 1000)),
    ),
    "reply_generator": WritingToolSpec(
        tool_id="reply_generator",
        category="communication",
        default_credits=1,
        max_input_chars=4000,
        max_output_tokens=450,
        temperature=0.35,
        response_schema_name="ReplyOutput",
        allowed_options=("format", "recipient_role", "key_points"),
        length_token_budgets=(("short", 200), ("medium", 320), ("long", 450)),
    ),
    "professional_message": WritingToolSpec(
        tool_id="professional_message",
        category="communication",
        default_credits=1,
        max_input_chars=2000,
        max_output_tokens=500,
        temperature=0.3,
        response_schema_name="MessageOutput",
        allowed_options=("format", "recipient_role", "key_points"),
        length_token_budgets=(("short", 220), ("medium", 350), ("long", 500)),
    ),
    # ------------------------------------------------------------------
    # Marketing & Creator (6)
    # ------------------------------------------------------------------
    "caption_generator": WritingToolSpec(
        tool_id="caption_generator",
        category="marketing",
        default_credits=1,
        max_input_chars=2000,
        max_output_tokens=550,
        temperature=0.6,
        response_schema_name="Captions",
        allowed_options=("platform", "audience", "emoji", "cta"),
        length_token_budgets=(("short", 260), ("medium", 400), ("long", 550)),
    ),
    "hashtag_generator": WritingToolSpec(
        tool_id="hashtag_generator",
        category="marketing",
        default_credits=1,
        max_input_chars=2000,
        max_output_tokens=350,
        temperature=0.45,
        response_schema_name="Hashtags",
        allowed_options=("platform", "count"),
    ),
    "product_description": WritingToolSpec(
        tool_id="product_description",
        category="marketing",
        default_credits=2,
        max_input_chars=300,
        max_output_tokens=850,
        temperature=0.4,
        response_schema_name="ProductOutput",
        allowed_options=("category", "features", "specifications", "audience", "platform"),
        length_token_budgets=(("short", 450), ("medium", 650), ("long", 850)),
    ),
    "ad_copy": WritingToolSpec(
        tool_id="ad_copy",
        category="marketing",
        default_credits=2,
        max_input_chars=2000,
        max_output_tokens=650,
        temperature=0.55,
        response_schema_name="Advertisement",
        allowed_options=("platform", "audience", "benefit", "cta"),
        length_token_budgets=(("short", 350), ("medium", 500), ("long", 650)),
    ),
    "blog_outline": WritingToolSpec(
        tool_id="blog_outline",
        category="marketing",
        default_credits=2,
        max_input_chars=300,
        max_output_tokens=950,
        temperature=0.45,
        response_schema_name="BlogOutput",
        allowed_options=("style", "audience"),
        length_token_budgets=(("short", 550), ("medium", 750), ("long", 950)),
    ),
    "youtube_metadata": WritingToolSpec(
        tool_id="youtube_metadata",
        category="marketing",
        default_credits=2,
        max_input_chars=300,
        max_output_tokens=850,
        temperature=0.5,
        response_schema_name="VideoOutput",
        allowed_options=("style", "audience"),
        length_token_budgets=(("short", 480), ("medium", 680), ("long", 850)),
    ),
    # ------------------------------------------------------------------
    # Language & Creative (4)
    # ------------------------------------------------------------------
    "translator": WritingToolSpec(
        tool_id="translator",
        category="creative",
        default_credits=2,
        max_input_chars=4000,
        max_output_tokens=900,
        temperature=0.15,
        response_schema_name="Translation",
        allowed_options=("source_language", "explain"),
    ),
    "story_script": WritingToolSpec(
        tool_id="story_script",
        category="creative",
        default_credits=3,
        max_input_chars=2000,
        max_output_tokens=2048,
        temperature=0.7,
        response_schema_name="CreativeOutput",
        allowed_options=("genre", "audience", "format"),
        length_token_budgets=(("short", 750), ("medium", 1400), ("long", 2048)),
    ),
    "speech_presentation": WritingToolSpec(
        tool_id="speech_presentation",
        category="creative",
        default_credits=3,
        max_input_chars=2000,
        max_output_tokens=1800,
        temperature=0.5,
        response_schema_name="CreativeOutput",
        allowed_options=("audience", "format"),
        length_token_budgets=(("short", 650), ("medium", 1200), ("long", 1800)),
    ),
    "bio_generator": WritingToolSpec(
        tool_id="bio_generator",
        category="creative",
        default_credits=1,
        max_input_chars=2000,
        max_output_tokens=400,
        temperature=0.55,
        response_schema_name="Bio",
        allowed_options=("format", "audience"),
    ),
}


def get_tool_spec(tool_id: str) -> WritingToolSpec | None:
    """Return the server-authoritative specification for a writing tool."""
    return WRITING_TOOL_REGISTRY.get(tool_id)


def effective_max_output_tokens(
    spec: WritingToolSpec,
    settings_cap: int,
    *,
    length: str | None = None,
    input_chars: int | None = None,
) -> int:
    """Clamp per-tool, per-length, and input-proportional token budgets to the server cap."""
    budget = spec.max_output_tokens
    if length is not None and spec.length_token_budgets:
        budget = dict(spec.length_token_budgets).get(length, budget)
    if spec.tool_id == "translator" and input_chars is not None:
        # Leave headroom for Indic scripts (bn/hi) and JSON wrapper fields.
        proportional = max(250, (input_chars * 2) // 3 + 180)
        budget = min(budget, proportional)
    return max(1, min(budget, settings_cap))
