from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.exceptions import AppError, RateLimitExceededError
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.auth.models import User

from . import service
from .schemas import Activity, Catalog, GenerateRequest, GenerateResult

router = APIRouter(prefix="/ai/productivity", tags=["AI Productivity Lab"])
read_limit = rate_limit("productivity_read", lambda s: s.rate_limit_public_action_per_minute)
generate_limit = rate_limit("productivity_generate", lambda s: s.rate_limit_ai_per_minute)


@router.get("/features", dependencies=[Depends(read_limit)])
async def features(settings: Settings = Depends(get_request_settings)) -> Catalog:
    return service.catalog(settings)


@router.get("/recent", dependencies=[Depends(read_limit)])
async def recent(
    user: User = Depends(get_current_user), db: AsyncSession = Depends(get_db)
) -> list[Activity]:
    return await service.recent(db, user)


@router.post("/generate", dependencies=[Depends(generate_limit)])
async def generate(
    body: GenerateRequest,
    request: Request,
    user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> GenerateResult:
    # generate_limit initializes the shared worker limiter and checks the client IP.
    # An account bucket independent of IP also covers switching networks.
    state = request.app.state
    owner = user.id
    if settings.rate_limit_enabled:
        check = await state.rate_limiter.check(
            f"productivity_owner:{owner}", settings.rate_limit_ai_per_minute
        )
        if not check.allowed:
            raise RateLimitExceededError(headers={"Retry-After": str(check.reset_after_seconds)})
    # A fast local guard only. The ledger and conditional wallet UPDATE remain
    # authoritative for requests arriving via separate workers.
    if not hasattr(state, "productivity_active"):
        state.productivity_active = set()
    active = state.productivity_active
    if owner in active:
        raise AppError("Generation in progress", status_code=409, code="PRODUCTIVITY_BUSY")
    active.add(owner)
    try:
        return await service.generate(db, user, settings, body)
    finally:
        active.discard(owner)
