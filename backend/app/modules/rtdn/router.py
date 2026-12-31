"""Google Cloud Pub/Sub push webhook router for Google Play RTDN."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db

from .auth import verify_pubsub_oidc_token
from .schemas import PubSubPushEnvelope, RTDNAckResponse
from .service import process_rtdn_push

router = APIRouter(prefix="/monetization/google-play", tags=["Google Play RTDN"])


@router.post("/rtdn", response_model=RTDNAckResponse)
async def receive_rtdn(
    envelope: PubSubPushEnvelope,
    _claims: dict[str, object] = Depends(verify_pubsub_oidc_token),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> RTDNAckResponse:
    """Receive and idempotently process authenticated Pub/Sub RTDN push messages."""
    return await process_rtdn_push(db, envelope, settings)
