"""Pydantic schemas for Google Cloud Pub/Sub RTDN push envelopes."""

import uuid

from pydantic import Field

from app.shared.schemas import APIModel


class PubSubMessage(APIModel):
    data: str = Field(min_length=1, max_length=32768)
    message_id: str = Field(alias="messageId", min_length=1, max_length=128)
    publish_time: str | None = Field(default=None, alias="publishTime")

    model_config = {"populate_by_name": True, "extra": "ignore"}


class PubSubPushEnvelope(APIModel):
    message: PubSubMessage
    subscription: str | None = Field(default=None, max_length=256)

    model_config = {"populate_by_name": True, "extra": "ignore"}


class RTDNAckResponse(APIModel):
    status: str
    event_id: uuid.UUID
    message_id: str
    event_category: str
    duplicate: bool = False
