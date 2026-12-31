"""Application configuration using pydantic-settings."""

from functools import lru_cache
from typing import Annotated, Literal

from fastapi import Request
from pydantic import Field, HttpUrl, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Typed runtime settings loaded from environment variables or .env."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # Application
    app_name: str = "TechHub+ API"
    app_version: str = "0.1.0"
    environment: Literal["development", "staging", "production", "test"] = "development"
    debug: bool = False
    log_level: str = "INFO"
    api_v1_prefix: str = "/api/v1"

    # Security & JWT
    jwt_secret_key: str = Field(
        default="dev-only-insecure-secret-key-please-override-in-prod-32bytes",
        min_length=32,
    )
    jwt_algorithm: str = "HS256"
    jwt_issuer: str = "techhub-api"
    jwt_audience: str = "techhub-app"
    access_token_expire_minutes: int = Field(default=30, ge=5, le=1440)
    refresh_token_expire_days: int = Field(default=30, ge=1, le=365)
    cors_origins: list[str] = Field(default_factory=lambda: ["http://localhost:3000"])

    # Rate Limiting & Proxy Trust
    rate_limit_enabled: bool = True
    rate_limit_backend: Literal["memory", "redis"] = "memory"
    redis_url: str | None = None
    trust_proxy_headers: bool = False
    trusted_proxy_ips: list[str] = Field(default_factory=lambda: ["127.0.0.1"])
    rate_limit_auth_per_minute: int = Field(default=10, ge=1, le=1000)
    rate_limit_public_action_per_minute: int = Field(default=30, ge=1, le=5000)
    rate_limit_ai_per_minute: int = Field(default=20, ge=1, le=1000)

    # Database
    database_url: str = "postgresql+asyncpg://techhub:techhub_dev_password@localhost:5432/techhub"
    migration_database_url: str | None = None
    db_pool_size: int = Field(default=5, ge=1, le=100)
    db_max_overflow: int = Field(default=5, ge=0, le=100)
    db_pool_recycle: int = Field(default=300, ge=30, le=3600)
    db_connect_timeout: int = Field(default=15, ge=1, le=120)
    db_echo: bool = False

    # S3-Compatible Object Storage
    s3_endpoint_url: str | None = None
    s3_public_base_url: str | None = None
    s3_bucket_name: str = "techhub-media"
    s3_region: str = "ap-south-1"
    s3_access_key_id: str | None = None
    s3_secret_access_key: str | None = None
    s3_presigned_expires_seconds: int = Field(default=900, ge=60, le=86400)

    # AI Utilities (optional, cost-controlled)
    ai_provider: Literal["stub", "openai_compatible"] = "stub"
    ai_api_base_url: str = "https://api.openai.com/v1"
    ai_api_key: str | None = None
    ai_default_model: str = "gpt-4o-mini"
    ai_free_daily_credits: int = Field(default=5, ge=0, le=1000)
    ai_max_input_chars: int = Field(default=8000, ge=100, le=50000)

    # Internal Tester Mode (disabled by default in production)
    internal_tester_entitlements_enabled: bool = False
    internal_tester_ai_monthly_credits: int = Field(default=100, ge=0, le=10000)
    internal_tester_daily_ai_request_limit: int = Field(default=15, ge=1, le=500)
    internal_tester_default_expiry_days: int = Field(default=30, ge=1, le=365)

    # Google Play Premium Subscriptions (Phase M.4)
    google_play_subscription_provider: Literal["disabled", "google_play", "mock"] = "disabled"
    google_play_package_name: str = "com.techhub.techhub_app"
    google_play_service_account_json: str | None = None
    subscription_token_encryption_key: str | None = None
    subscription_token_key_id: str = "v1"
    google_play_rtdn_enabled: bool = False
    google_play_rtdn_package_name: str = "com.techhub.techhub_app"
    google_play_pubsub_audience: str | None = None
    google_play_pubsub_service_account_email: str | None = None
    google_play_rtdn_timeout_seconds: int = Field(default=15, ge=5, le=60)
    # Rewarded Ads SSV (Phase M.8 — provisional values, disabled by default)
    ad_rewarded_enabled: bool = False
    ad_rewarded_credit_amount: int = Field(default=2, ge=1, le=20)
    ad_rewarded_daily_limit: int = Field(default=3, ge=1, le=20)
    ad_rewarded_daily_credit_cap: int = Field(default=6, ge=1, le=100)
    ad_rewarded_attempt_ttl_seconds: int = Field(default=600, ge=60, le=3600)
    techhub_premium_product_id: str = "techhub_premium"
    techhub_premium_monthly_base_plan_id: str = "monthly"
    techhub_premium_yearly_base_plan_id: str = "yearly"
    premium_monthly_ai_credits: int = Field(default=100, ge=0, le=10000)
    premium_yearly_monthly_ai_credits: int = Field(default=100, ge=0, le=10000)
    ai_writing_enabled_tools: set[str] = Field(
        default_factory=lambda: {
            "content_writer",
            "grammar_corrector",
            "text_rewriter",
            "tone_changer",
            "text_resizer",
            "text_summarizer",
            "email_writer",
            "letter_writer",
            "reply_generator",
            "professional_message",
            "caption_generator",
            "hashtag_generator",
            "ad_copy",
            "product_description",
            "blog_outline",
            "youtube_metadata",
            "translator",
            "story_script",
            "speech_presentation",
            "bio_generator",
        }
    )
    # Shared TechHub+ purchase destinations. No checkout is assumed to exist.
    subscription_upgrade_url: HttpUrl | None = None
    ai_credit_packs_url: HttpUrl | None = None
    ai_productivity_costs: dict[str, Annotated[int, Field(strict=True, ge=1, le=3)]] = Field(
        default_factory=dict
    )
    ai_productivity_premium_tools: set[str] = Field(default_factory=set)
    ai_writing_costs: dict[str, Annotated[int, Field(ge=1, le=10000)]] = Field(
        default_factory=dict
    )
    ai_writing_short_rewrite_chars: int = Field(default=500, ge=1, le=4000)
    ai_writing_max_input_chars: int = Field(default=8000, ge=1, le=8000)
    ai_writing_max_output_tokens: int = Field(default=2048, ge=1, le=16384)
    ai_writing_daily_generations: int | None = Field(default=None, ge=0)
    ai_writing_premium_daily_generations: int | None = Field(default=None, ge=0)
    ai_writing_daily_regenerations: int | None = Field(default=None, ge=0)
    ai_writing_premium_options: set[str] = Field(default_factory=set)

    ai_document_lab_enabled: bool = True
    ai_pdf_summary_max_file_mb: int = Field(default=10, ge=1, le=50)
    ai_pdf_summary_max_pages: int = Field(default=30, ge=1, le=200)
    ai_pdf_summary_max_chunks: int = Field(default=6, ge=1, le=20)
    ai_pdf_summary_credit_cost: int = Field(default=1, ge=1, le=20)
    ai_chat_pdf_max_chunks: int = Field(default=20, ge=1, le=60)
    ai_chat_pdf_top_k_chunks: int = Field(default=4, ge=1, le=10)
    ai_chat_pdf_max_history_messages: int = Field(default=10, ge=2, le=30)
    ai_chat_pdf_max_question_chars: int = Field(default=1200, ge=100, le=4000)
    ai_chat_pdf_session_ttl_seconds: int = Field(default=3600, ge=300, le=86400)
    ai_chat_pdf_max_sessions: int = Field(default=100, ge=10, le=1000)
    ai_chat_pdf_message_credit_cost: int = Field(default=1, ge=1, le=20)
    ai_extract_points_max_chunks: int = Field(default=8, ge=1, le=30)
    ai_extract_points_max_text_chars: int = Field(default=40000, ge=1000, le=200000)
    ai_extract_points_credit_cost: int = Field(default=1, ge=1, le=20)
    ai_resume_assist_credit_cost: int = Field(default=1, ge=1, le=20)

    # Firebase Cloud Messaging (optional)
    fcm_project_id: str | None = None
    fcm_service_account_json: str | None = None

    @model_validator(mode="after")
    def validate_production_secrets(self) -> "Settings":
        """Reject insecure defaults, weak secrets, and dev settings in production."""
        if self.environment != "production":
            return self

        insecure_markers = ("dev-only", "change-me", "local-docker", "test-suite")
        if any(marker in self.jwt_secret_key for marker in insecure_markers):
            raise ValueError(
                "JWT_SECRET_KEY must be overridden with a strong secret in production."
            )
        if len(set(self.jwt_secret_key)) < 12:
            raise ValueError("JWT_SECRET_KEY has insufficient character entropy for production.")
        if self.debug:
            raise ValueError("DEBUG must be false in production.")
        if "*" in self.cors_origins:
            raise ValueError("Wildcard '*' in CORS_ORIGINS is forbidden in production.")
        if self.is_sqlite:
            raise ValueError("SQLite database_url is not supported in production.")

        dev_db_markers = ("techhub_dev_password", ":12345@", "postgres:postgres@")
        for db_candidate in (self.database_url, self.migration_database_url):
            if db_candidate and any(marker in db_candidate for marker in dev_db_markers):
                raise ValueError("Development database credentials are forbidden in production.")

        if self.s3_access_key_id == "minioadmin" or self.s3_secret_access_key == "minioadmin":
            raise ValueError("Default MinIO credentials are forbidden in production.")

        for s3_url in (self.s3_endpoint_url, self.s3_public_base_url):
            if s3_url and ("localhost" in s3_url or "127.0.0.1" in s3_url):
                raise ValueError("Localhost S3 URLs are forbidden in production.")

        if self.google_play_subscription_provider == "mock":
            raise ValueError("Mock Google Play subscription provider is forbidden in production.")
        if self.google_play_subscription_provider == "google_play":
            if not (self.google_play_service_account_json or "").strip():
                raise ValueError(
                    "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON is required in production "
                    "when google_play subscription provider is enabled."
                )
            if not (self.subscription_token_encryption_key or "").strip():
                raise ValueError(
                    "SUBSCRIPTION_TOKEN_ENCRYPTION_KEY is required in production "
                    "when google_play subscription provider is enabled."
                )
        if self.google_play_rtdn_enabled:
            if not (self.google_play_pubsub_audience or "").strip():
                raise ValueError(
                    "GOOGLE_PLAY_PUBSUB_AUDIENCE is required in production when RTDN is enabled."
                )
            if not (self.google_play_pubsub_service_account_email or "").strip():
                raise ValueError(
                    "GOOGLE_PLAY_PUBSUB_SERVICE_ACCOUNT_EMAIL is required in production "
                    "when RTDN is enabled."
                )

        return self

    @property
    def is_sqlite(self) -> bool:
        """Return True when configured with a SQLite database URL."""
        return self.database_url.strip().startswith("sqlite")


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Return cached application settings instance."""
    return Settings()


def get_request_settings(request: Request) -> Settings:
    """Return app-scoped settings if set on app.state, else cached Settings."""
    return getattr(request.app.state, "settings", None) or get_settings()
