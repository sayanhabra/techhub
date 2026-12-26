from fastapi import Depends

from app.core.config import Settings, get_request_settings
from app.core.rate_limit import rate_limit
from app.modules.ai.providers import AIProvider, get_ai_provider

generation_limit = rate_limit("ai_writing_generate", lambda s: s.rate_limit_ai_per_minute)

features_limit = rate_limit(
    "ai_writing_features",
    lambda settings: settings.rate_limit_public_action_per_minute,
)


def get_writing_provider(
    settings: Settings = Depends(get_request_settings),
) -> AIProvider:
    """Resolve the existing gateway without passing credentials to clients."""
    return get_ai_provider(settings)
