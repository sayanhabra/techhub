from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.ai.providers import AIProvider
from app.modules.auth.models import User

from .catalog import catalog_for
from .dependencies import features_limit, generation_limit, get_writing_provider
from .schemas import GenerationResponse, WritingCatalog, WritingRequest
from .service import generate

router = APIRouter(prefix="/ai/writing", tags=["AI Writing Lab"])


@router.get(
    "/features",
    response_model=WritingCatalog,
    dependencies=[Depends(features_limit)],
)
async def get_features(settings: Settings = Depends(get_request_settings)) -> WritingCatalog:
    return catalog_for(settings)


@router.post("/generate", dependencies=[Depends(generation_limit)])
async def generate_writing(
    body: WritingRequest,
    user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
    provider: AIProvider = Depends(get_writing_provider),
) -> GenerationResponse:
    return await generate(db, user, settings, provider, body)
