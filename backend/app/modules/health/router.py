"""Liveness and readiness probe endpoints."""

import logging

from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.database import get_db

logger = logging.getLogger("techhub.health")
router = APIRouter(tags=["Health"])


@router.get("/health/live", summary="Liveness probe")
async def liveness() -> dict[str, str]:
    """Return process liveness status without external dependencies."""
    settings = get_settings()
    return {
        "status": "ok",
        "service": settings.app_name,
        "version": settings.app_version,
        "environment": settings.environment,
    }


@router.get("/health/ready", summary="Readiness probe (DB connectivity)")
async def readiness(db: AsyncSession = Depends(get_db)) -> JSONResponse:
    """Verify PostgreSQL/database connectivity before accepting traffic."""
    try:
        await db.execute(text("SELECT 1"))
        return JSONResponse(
            status_code=status.HTTP_200_OK,
            content={"status": "ready", "database": "connected"},
        )
    except Exception as exc:
        logger.warning("Readiness database check failed: %s", type(exc).__name__)
        return JSONResponse(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            content={"status": "degraded", "database": "unreachable"},
        )
