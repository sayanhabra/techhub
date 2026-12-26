from app.core.config import Settings

from .communication import FORMATS
from .creative import TOOLS
from .creator import CREATORS
from .marketing import FIELDS
from .schemas import EDIT_MODES, Availability, WritingCatalog, WritingFeature

# Server-owned per-generation prices.
CATALOG = WritingCatalog(
    tools=(
        WritingFeature(id="content_writer", category="editing", estimated_credits=3),
        WritingFeature(id="grammar_corrector", category="editing", estimated_credits=1),
        WritingFeature(id="text_rewriter", category="editing", estimated_credits=2),
        WritingFeature(id="text_summarizer", category="editing", estimated_credits=1),
        WritingFeature(id="text_resizer", category="editing", estimated_credits=2),
        WritingFeature(id="tone_changer", category="editing", estimated_credits=1),
        WritingFeature(id="email_writer", category="communication", estimated_credits=2),
        WritingFeature(id="letter_writer", category="communication", estimated_credits=2),
        WritingFeature(id="reply_generator", category="communication", estimated_credits=1),
        WritingFeature(id="professional_message", category="communication", estimated_credits=1),
        WritingFeature(id="caption_generator", category="marketing", estimated_credits=1),
        WritingFeature(id="hashtag_generator", category="marketing", estimated_credits=1),
        WritingFeature(id="product_description", category="marketing", estimated_credits=2),
        WritingFeature(id="ad_copy", category="marketing", estimated_credits=2),
        WritingFeature(id="blog_outline", category="marketing", estimated_credits=2),
        WritingFeature(id="youtube_metadata", category="marketing", estimated_credits=2),
        WritingFeature(id="translator", category="creative", estimated_credits=2),
        WritingFeature(id="story_script", category="creative", estimated_credits=3),
        WritingFeature(id="speech_presentation", category="creative", estimated_credits=3),
        WritingFeature(id="bio_generator", category="creative", estimated_credits=1),
    )
)


def catalog_for(settings: Settings) -> WritingCatalog:
    enabled = settings.ai_writing_enabled_tools & {
        "content_writer",
        "text_summarizer",
        *EDIT_MODES,
        *FORMATS,
        *FIELDS,
        *CREATORS,
        *TOOLS,
    }
    if settings.environment == "production" and settings.ai_provider == "stub":
        enabled = set()
    def destination(url):
        if url and url.scheme == "https" and not (url.username or url.password):
            return str(url)
        return None

    def configured(item:WritingFeature)->WritingFeature:
        overrides=settings.ai_writing_costs
        base=overrides.get(item.id,item.estimated_credits)
        mock=settings.ai_provider=="stub"
        lengths={}
        if item.id != "text_rewriter":
            defaults = (
                {"short": 2, "medium": 3, "long": 4}
                if item.id == "content_writer" and item.id not in overrides
                else {}
            )
            for length in ("short", "medium", "long"):
                lengths[length] = (
                    0
                    if mock
                    else overrides.get(f"{item.id}.{length}", defaults.get(length, base))
                )
        changes=dict(estimated_credits=0 if mock else base,length_costs=lengths)
        if item.id=="text_rewriter":
            changes.update(short_input_chars=settings.ai_writing_short_rewrite_chars,
                           short_input_cost=0 if mock else overrides.get("text_rewriter.short",1))
        if item.id in enabled:
            changes["availability"]=Availability.AVAILABLE
        return item.model_copy(update=changes)

    return WritingCatalog(
        premium_options=tuple(sorted(settings.ai_writing_premium_options)),
        max_input_chars=settings.ai_writing_max_input_chars,
        max_output_tokens=settings.ai_writing_max_output_tokens,
        upgrade_url=destination(settings.subscription_upgrade_url),
        credit_packs_url=destination(settings.ai_credit_packs_url),
        tools=tuple(configured(item) for item in CATALOG.tools)
    )
