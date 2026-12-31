"""TechHub+ Modular Monolith FastAPI Application."""

import logging
import os
from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import APIRouter, FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import Settings, get_settings
from app.core.database import engine
from app.core.db_url import normalize_database_url
from app.core.exceptions import register_exception_handlers
from app.core.logging import configure_logging
from app.core.middleware import RequestContextMiddleware, SecurityHeadersMiddleware
from app.core.rate_limit import InMemorySlidingWindowLimiter
from app.modules.admin.router import router as admin_router
from app.modules.ads_rewards.router import router as ads_rewards_router
from app.modules.ai.router import router as ai_router
from app.modules.ai_document_lab.router import router as ai_document_lab_router
from app.modules.ai_productivity_lab.router import router as ai_productivity_lab_router
from app.modules.ai_vision_studio.router import router as ai_vision_studio_router
from app.modules.ai_writing_lab.router import router as ai_writing_lab_router
from app.modules.auth.router import router as auth_router
from app.modules.catalog.router import router as catalog_router
from app.modules.credit_recharge.router import router as credit_recharge_router
from app.modules.daily_vibe.router import router as daily_vibe_router
from app.modules.entitlements.router import (
    account_router as entitlements_account_router,
)
from app.modules.entitlements.router import (
    admin_router as entitlements_admin_router,
)
from app.modules.guides.router import router as guides_router
from app.modules.health.router import router as health_router
from app.modules.media.router import router as media_router
from app.modules.notifications.router import router as notifications_router
from app.modules.offers.router import router as offers_router
from app.modules.rtdn.router import router as rtdn_router
from app.modules.subscriptions.router import router as subscriptions_router
from app.modules.sync.router import router as sync_router
from app.modules.users.router import router as users_router

logger = logging.getLogger("techhub.app")


@asynccontextmanager
async def lifespan(app_instance: FastAPI) -> AsyncGenerator[None, None]:
    """Startup and graceful shutdown hooks with non-secret runtime diagnostics."""
    cfg: Settings = getattr(app_instance.state, "settings", None) or get_settings()
    try:
        db_cfg = normalize_database_url(cfg.database_url)
        db_profile = (
            "sqlite"
            if db_cfg.is_sqlite
            else (
                "neon-pooler"
                if db_cfg.is_pooler
                else ("neon-direct" if db_cfg.is_neon else "postgres")
            )
        )
    except Exception:
        db_profile = "invalid"
    logger.info(
        "TechHub+ starting | env=%s port=%s db=%s pool=%s limiter=%s proxy=%s",
        cfg.environment,
        os.getenv("PORT", "unset"),
        db_profile,
        cfg.db_pool_size,
        cfg.rate_limit_backend,
        cfg.trust_proxy_headers,
    )
    yield
    await engine.dispose()
    logger.info("TechHub+ backend shut down cleanly")


def create_app(settings: Settings | None = None) -> FastAPI:
    """Create and configure the FastAPI application instance."""
    cfg = settings or get_settings()
    configure_logging(
        log_level=cfg.log_level,
        json_logs=cfg.environment in {"staging", "production"},
    )

    app = FastAPI(
        title=cfg.app_name,
        version=cfg.app_version,
        description=(
            "TechHub+ Smart Tools. Smarter Life. — Modular monolith backend supporting "
            "offline-first utilities, dynamic catalog, privacy-safe user sync, guides, "
            "media, offers, notifications, and cost-controlled AI utilities."
        ),
        openapi_url=None if cfg.environment == "production" else "/openapi.json",
        docs_url=None if cfg.environment == "production" else "/docs",
        redoc_url=None if cfg.environment == "production" else "/redoc",
        lifespan=lifespan,
    )
    app.state.settings = cfg
    app.state.rate_limiter = InMemorySlidingWindowLimiter()

    # Starlette wraps middleware in reverse order: last added runs first on request.
    app.add_middleware(
        CORSMiddleware,
        allow_origins=cfg.cors_origins,
        allow_credentials=True,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type", "X-Request-ID"],
    )
    app.add_middleware(SecurityHeadersMiddleware)
    app.add_middleware(RequestContextMiddleware)

    register_exception_handlers(app)

    # Health probes at root
    app.include_router(health_router)

    # Versioned API v1 routes
    api_v1 = APIRouter(prefix=cfg.api_v1_prefix)
    api_v1.include_router(auth_router)
    api_v1.include_router(users_router)
    api_v1.include_router(catalog_router)
    api_v1.include_router(sync_router)
    api_v1.include_router(guides_router)
    api_v1.include_router(daily_vibe_router)
    api_v1.include_router(media_router)
    api_v1.include_router(offers_router)
    api_v1.include_router(notifications_router)
    api_v1.include_router(ai_router)
    api_v1.include_router(ai_document_lab_router)
    api_v1.include_router(ai_productivity_lab_router)
    api_v1.include_router(ai_vision_studio_router)
    api_v1.include_router(ai_writing_lab_router)
    api_v1.include_router(admin_router)
    api_v1.include_router(subscriptions_router)
    api_v1.include_router(credit_recharge_router)
    api_v1.include_router(rtdn_router)
    api_v1.include_router(ads_rewards_router)
    api_v1.include_router(entitlements_account_router)
    api_v1.include_router(entitlements_admin_router)
    app.include_router(api_v1)

    return app


app = create_app()
