"""User sync service for favorites, privacy-first history metadata, and notes."""

import uuid
from datetime import UTC, datetime

from sqlalchemy import delete, func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import NotFoundError
from app.modules.auth.models import User
from app.modules.sync.models import Note, ToolHistory, UserFavorite
from app.modules.sync.schemas import (
    FavoriteUpsertRequest,
    NoteUpsertItem,
    ToolHistoryCreate,
)


async def list_favorites(
    db: AsyncSession,
    user: User,
    *,
    target_type: str | None = None,
    since: datetime | None = None,
) -> list[UserFavorite]:
    stmt = select(UserFavorite).where(UserFavorite.user_id == user.id)
    if target_type:
        stmt = stmt.where(UserFavorite.target_type == target_type)
    if since is not None:
        stmt = stmt.where(UserFavorite.updated_at >= since)
    stmt = stmt.order_by(UserFavorite.created_at.desc())
    result = await db.execute(stmt)
    return list(result.scalars().all())


async def add_favorite(
    db: AsyncSession, user: User, payload: FavoriteUpsertRequest
) -> UserFavorite:
    existing = await db.execute(
        select(UserFavorite).where(
            UserFavorite.user_id == user.id,
            UserFavorite.target_type == payload.target_type,
            UserFavorite.target_id == payload.target_id,
        )
    )
    fav = existing.scalar_one_or_none()
    if fav is None:
        fav = UserFavorite(user_id=user.id, **payload.model_dump())
        db.add(fav)
    else:
        fav.label = payload.label
    await db.commit()
    await db.refresh(fav)
    return fav


async def remove_favorite(db: AsyncSession, user: User, target_type: str, target_id: str) -> None:
    result = await db.execute(
        delete(UserFavorite).where(
            UserFavorite.user_id == user.id,
            UserFavorite.target_type == target_type,
            UserFavorite.target_id == target_id,
        )
    )
    await db.commit()
    if result.rowcount == 0:
        raise NotFoundError("Favorite item not found")


async def list_history(
    db: AsyncSession,
    user: User,
    *,
    limit: int = 30,
    offset: int = 0,
    since: datetime | None = None,
) -> tuple[list[ToolHistory], int]:
    count_stmt = select(func.count(ToolHistory.id)).where(ToolHistory.user_id == user.id)
    stmt = select(ToolHistory).where(ToolHistory.user_id == user.id)
    if since is not None:
        count_stmt = count_stmt.where(ToolHistory.created_at >= since)
        stmt = stmt.where(ToolHistory.created_at >= since)

    total_res = await db.execute(count_stmt)
    total = int(total_res.scalar_one() or 0)
    stmt = stmt.order_by(ToolHistory.created_at.desc()).limit(limit).offset(offset)
    rows = (await db.execute(stmt)).scalars().all()
    return list(rows), total


def _resolve_history_client_op_id(payload: ToolHistoryCreate) -> str | None:
    candidate = payload.client_op_id
    if candidate is None:
        raw_meta_op = payload.metadata_json.get("client_op_id")
        if isinstance(raw_meta_op, str):
            candidate = raw_meta_op
    if candidate is None:
        return None
    cleaned = candidate.strip()
    if not cleaned:
        return None
    return cleaned[:64]


async def record_history(db: AsyncSession, user: User, payload: ToolHistoryCreate) -> ToolHistory:
    client_op_id = _resolve_history_client_op_id(payload)
    if client_op_id is not None:
        existing = (
            await db.execute(
                select(ToolHistory).where(
                    ToolHistory.user_id == user.id,
                    ToolHistory.client_op_id == client_op_id,
                )
            )
        ).scalar_one_or_none()
        if existing is not None:
            return existing

    data = payload.model_dump(exclude={"client_op_id"})
    entry = ToolHistory(user_id=user.id, client_op_id=client_op_id, **data)
    db.add(entry)
    try:
        await db.commit()
    except IntegrityError:
        await db.rollback()
        if client_op_id is not None:
            existing = (
                await db.execute(
                    select(ToolHistory).where(
                        ToolHistory.user_id == user.id,
                        ToolHistory.client_op_id == client_op_id,
                    )
                )
            ).scalar_one_or_none()
            if existing is not None:
                return existing
        raise
    await db.refresh(entry)
    return entry


async def clear_history(db: AsyncSession, user: User) -> None:
    await db.execute(delete(ToolHistory).where(ToolHistory.user_id == user.id))
    await db.commit()


async def list_notes(
    db: AsyncSession,
    user: User,
    *,
    include_deleted: bool = False,
    since: datetime | None = None,
) -> list[Note]:
    stmt = select(Note).where(Note.user_id == user.id)
    if not include_deleted:
        stmt = stmt.where(Note.is_deleted.is_(False))
    if since is not None:
        stmt = stmt.where(Note.updated_at >= since)
    stmt = stmt.order_by(Note.is_pinned.desc(), Note.updated_at.desc())
    result = await db.execute(stmt)
    return list(result.scalars().all())


def _apply_note_fields(note: Note, item: NoteUpsertItem) -> None:
    for field, value in item.model_dump(exclude={"expected_version"}).items():
        setattr(note, field, value)
    note.version = int(note.version or 1) + 1


async def upsert_notes_batch(
    db: AsyncSession, user: User, items: list[NoteUpsertItem]
) -> list[Note]:
    saved: list[Note] = []
    for item in items:
        existing_res = await db.execute(
            select(Note).where(Note.user_id == user.id, Note.client_id == item.client_id)
        )
        note = existing_res.scalar_one_or_none()
        if note is None:
            note = Note(
                user_id=user.id,
                version=1,
                **item.model_dump(exclude={"expected_version"}),
            )
            db.add(note)
        else:
            _apply_note_fields(note, item)
        saved.append(note)

    await db.commit()
    for note in saved:
        await db.refresh(note)
    return saved


async def sync_notes_optimistic(
    db: AsyncSession, user: User, items: list[NoteUpsertItem]
) -> tuple[list[Note], list[tuple[str, int, Note]], datetime]:
    """Batch upsert notes while detecting version conflicts without losing concurrent edits."""
    saved: list[Note] = []
    conflicts: list[tuple[str, int, Note]] = []

    for item in items:
        existing_res = await db.execute(
            select(Note).where(Note.user_id == user.id, Note.client_id == item.client_id)
        )
        note = existing_res.scalar_one_or_none()
        if note is None:
            note = Note(
                user_id=user.id,
                version=1,
                **item.model_dump(exclude={"expected_version"}),
            )
            db.add(note)
            saved.append(note)
        elif item.expected_version is not None and int(note.version) != item.expected_version:
            conflicts.append((item.client_id, item.expected_version, note))
        else:
            _apply_note_fields(note, item)
            saved.append(note)

    await db.commit()
    for note in saved:
        await db.refresh(note)
    return saved, conflicts, datetime.now(UTC)


async def delete_note(db: AsyncSession, user: User, note_id: uuid.UUID) -> None:
    result = await db.execute(select(Note).where(Note.id == note_id, Note.user_id == user.id))
    note = result.scalar_one_or_none()
    if note is None:
        raise NotFoundError("Note not found")
    note.is_deleted = True
    note.version = int(note.version or 1) + 1
    await db.commit()
