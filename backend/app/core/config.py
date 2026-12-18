"""Application configuration using pydantic-settings."""

from functools import lru_cache
from typing import Literal

from pydantic import Field, model_validator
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
    access_token_expire_minutes: int = Field(default=30, ge=5, le=1440)
    refresh_token_expire_days: int = Field(default=30, ge=1, le=365)
    cors_origins: list[str] = Field(default_factory=lambda: ["http://localhost:3000"])

    # Database
    database_url: str = "postgresql+asyncpg://techhub:techhub_dev_password@localhost:5432/techhub"
    db_pool_size: int = Field(default=10, ge=1, le=100)
    db_max_overflow: int = Field(default=20, ge=0, le=100)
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

    # Firebase Cloud Messaging (optional)
    fcm_project_id: str | None = None
    fcm_service_account_json: str | None = None

    @model_validator(mode="after")
    def validate_production_secrets(self) -> "Settings":
        """Reject insecure default JWT secrets when running in production."""
        if self.environment == "production" and "dev-only" in self.jwt_secret_key:
            raise ValueError(
                "JWT_SECRET_KEY must be overridden with a strong secret in production."
            )
        if self.environment == "production" and "change-me" in self.jwt_secret_key:
            raise ValueError(
                "JWT_SECRET_KEY must be overridden with a strong secret in production."
            )
        return self

    @property
    def is_sqlite(self) -> bool:
        """Return True when configured with a SQLite database URL."""
        return self.database_url.startswith("sqlite")


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Return cached application settings instance."""
    return Settings()
