"""User sync schemas for favorites, privacy-safe tool history, and digital notes."""

import uuid
from datetime import datetime
from typing import Any, Literal

from pydantic import Field

from app.shared.schemas import APIModel


class FavoriteUpsertRequest(APIModel):
    target_type: Literal["tool", "media", "guide", "offer"]
    target_id: str = Field(min_length=1, max_length=120)
    label: str = Field(default="", max_length=160)


class FavoriteOut(APIModel):
    id: uuid.UUID
    target_type: str
    target_id: str
    label: str
    created_at: datetime
    updated_at: datetime


class ToolHistoryCreate(APIModel):
    client_op_id: str | None = Field(default=None, min_length=1, max_length=64)
    tool_slug: str = Field(min_length=2, max_length=80)
    action_label: str = Field(min_length=2, max_length=120)
    file_count: int = Field(default=1, ge=0, le=5000)
    bytes_processed: int = Field(default=0, ge=0)
    bytes_saved: int = Field(default=0, ge=0)
    duration_ms: int = Field(default=0, ge=0)
    metadata_json: dict[str, Any] = Field(default_factory=dict)


class ToolHistoryOut(APIModel):
    id: uuid.UUID
    client_op_id: str | None = None
    tool_slug: str
    action_label: str
    file_count: int
    bytes_processed: int
    bytes_saved: int
    duration_ms: int
    metadata_json: dict[str, Any]
    created_at: datetime


class NoteUpsertItem(APIModel):
    client_id: str = Field(min_length=1, max_length=64)
    title: str = Field(default="", max_length=200)
    content: str = Field(default="", max_length=50000)
    color_hex: str = Field(default="#FFFFFF", pattern=r"^#[0-9A-Fa-f]{6}$")
    is_pinned: bool = False
    is_archived: bool = False
    is_deleted: bool = False
    expected_version: int | None = Field(default=None, ge=1)


class NoteBatchSyncRequest(APIModel):
    notes: list[NoteUpsertItem] = Field(min_length=1, max_length=100)


class NoteOut(APIModel):
    id: uuid.UUID
    client_id: str
    title: str
    content: str
    color_hex: str
    is_pinned: bool
    is_archived: bool
    is_deleted: bool
    version: int
    created_at: datetime
    updated_at: datetime


class NoteConflictOut(APIModel):
    client_id: str
    expected_version: int
    server_note: NoteOut


class NoteSyncResponse(APIModel):
    synced: list[NoteOut]
    conflicts: list[NoteConflictOut]
    server_time: datetime
