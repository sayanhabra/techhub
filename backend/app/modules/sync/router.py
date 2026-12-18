"""User sync API routes (favorites, privacy-safe tool history, digital notes)."""

import uuid
from datetime import datetime
from typing import Literal

from fastapi import APIRouter, Depends, Path, Query, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.auth.models import User
from app.modules.sync.schemas import (
    FavoriteOut,
    FavoriteUpsertRequest,
    NoteBatchSyncRequest,
    NoteConflictOut,
    NoteOut,
    NoteSyncResponse,
    ToolHistoryCreate,
    ToolHistoryOut,
)
from app.modules.sync.service import (
    add_favorite,
    clear_history,
    delete_note,
    list_favorites,
    list_history,
    list_notes,
    record_history,
    remove_favorite,
    sync_notes_optimistic,
    upsert_notes_batch,
)
from app.shared.schemas import MessageResponse, PaginatedResponse

router = APIRouter(prefix="/sync", tags=["User Sync"])


@router.get("/favorites", response_model=list[FavoriteOut])
async def get_favorites(
    target_type: str | None = Query(default=None),
    since: datetime | None = Query(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[FavoriteOut]:
    rows = await list_favorites(db, current_user, target_type=target_type, since=since)
    return [FavoriteOut.model_validate(r) for r in rows]


@router.put("/favorites", response_model=FavoriteOut, status_code=status.HTTP_200_OK)
async def put_favorite(
    payload: FavoriteUpsertRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> FavoriteOut:
    fav = await add_favorite(db, current_user, payload)
    return FavoriteOut.model_validate(fav)


@router.delete("/favorites/{target_type}/{target_id}", response_model=MessageResponse)
async def delete_favorite(
    target_type: Literal["tool", "media", "guide", "offer"],
    target_id: str = Path(min_length=1, max_length=120),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    await remove_favorite(db, current_user, target_type, target_id)
    return MessageResponse(message="Favorite removed")


@router.get("/history", response_model=PaginatedResponse[ToolHistoryOut])
async def get_history(
    limit: int = Query(default=30, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    since: datetime | None = Query(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> PaginatedResponse[ToolHistoryOut]:
    rows, total = await list_history(db, current_user, limit=limit, offset=offset, since=since)
    return PaginatedResponse(
        items=[ToolHistoryOut.model_validate(r) for r in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.post("/history", response_model=ToolHistoryOut, status_code=status.HTTP_201_CREATED)
async def post_history(
    payload: ToolHistoryCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ToolHistoryOut:
    entry = await record_history(db, current_user, payload)
    return ToolHistoryOut.model_validate(entry)


@router.delete("/history", response_model=MessageResponse)
async def delete_all_history(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    await clear_history(db, current_user)
    return MessageResponse(message="Tool history cleared")


@router.get("/notes", response_model=list[NoteOut])
async def get_notes(
    include_deleted: bool = Query(default=False),
    since: datetime | None = Query(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[NoteOut]:
    rows = await list_notes(db, current_user, include_deleted=include_deleted, since=since)
    return [NoteOut.model_validate(r) for r in rows]


@router.post("/notes/batch", response_model=list[NoteOut])
async def sync_notes(
    payload: NoteBatchSyncRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[NoteOut]:
    rows = await upsert_notes_batch(db, current_user, payload.notes)
    return [NoteOut.model_validate(r) for r in rows]


@router.post("/notes/sync", response_model=NoteSyncResponse)
async def sync_notes_with_conflicts(
    payload: NoteBatchSyncRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> NoteSyncResponse:
    """Optimistic version-checked note batch sync returning both synced items and conflicts."""
    saved, conflicts, server_time = await sync_notes_optimistic(db, current_user, payload.notes)
    return NoteSyncResponse(
        synced=[NoteOut.model_validate(r) for r in saved],
        conflicts=[
            NoteConflictOut(
                client_id=cid,
                expected_version=exp,
                server_note=NoteOut.model_validate(srv_note),
            )
            for cid, exp, srv_note in conflicts
        ],
        server_time=server_time,
    )


@router.delete("/notes/{note_id}", response_model=MessageResponse)
async def soft_delete_note(
    note_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    await delete_note(db, current_user, note_id)
    return MessageResponse(message="Note deleted")
