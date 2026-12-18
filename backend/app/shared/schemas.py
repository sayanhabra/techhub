"""Shared Pydantic v2 API schemas."""

from datetime import datetime

from pydantic import BaseModel, ConfigDict


class APIModel(BaseModel):
    """Base schema with ORM compatibility enabled."""

    model_config = ConfigDict(from_attributes=True, populate_by_name=True)


class MessageResponse(APIModel):
    """Simple confirmation payload."""

    message: str


class PaginatedResponse[T](APIModel):
    """Standard paginated list wrapper."""

    items: list[T]
    total: int
    limit: int
    offset: int


class TimestampSchema(APIModel):
    """Common created/updated timestamps for output schemas."""

    created_at: datetime
    updated_at: datetime
