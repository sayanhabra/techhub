"""Content-free generation metrics. Durable debits remain in AIUsageLog."""

import logging
import math
from dataclasses import dataclass

from app.core.config import Settings
from app.modules.ai.providers import AIProviderResult

from .registry import ToolId

logger = logging.getLogger(__name__)


def count(value: object) -> int | None:
    return value if type(value) is int and value >= 0 else None


@dataclass
class GenerationUsage:
    tool: ToolId
    outcome: str = "rejected"
    settlement: str = "not_reserved"
    calls: int = 0
    input_tokens: int | None = None
    output_tokens: int | None = None
    estimate: float | None = None
    charged: int | None = 0

    def observe(self, response: AIProviderResult) -> None:
        self.input_tokens = count(response.prompt_tokens)
        self.output_tokens = count(response.completion_tokens)
        cost = response.estimated_cost_usd
        if isinstance(cost, (int, float)) and math.isfinite(cost) and cost > 0:
            self.estimate = cost

    def record(self, settings: Settings) -> None:
        # Do not serialize the completion, exception, request, user or input fields.
        logger.info(
            "productivity_generation tool_id=%s provider=%s model=%s prompt_version=17.9 "
            "input_tokens=%s output_tokens=%s estimated_cost_usd=%s cost_basis=gateway_estimate "
            "outcome=%s provider_calls=%d retry_count=0 settlement=%s credits_charged=%s",
            self.tool.value,
            settings.ai_provider,
            settings.ai_default_model[:80],
            self.input_tokens,
            self.output_tokens,
            self.estimate,
            self.outcome,
            self.calls,
            self.settlement,
            self.charged,
        )
