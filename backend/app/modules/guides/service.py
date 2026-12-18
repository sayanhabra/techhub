"""Recovery Assistant guides, localization, bookmark, and progress service."""

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ConflictError, NotFoundError
from app.modules.auth.models import User
from app.modules.guides.models import GuideBookmark, GuideProgress, RecoveryGuide
from app.modules.guides.schemas import (
    GuideCategoryOut,
    GuideProgressOut,
    GuideStep,
    RecoveryGuideCreate,
    RecoveryGuideOut,
)


def normalize_lang(raw_lang: str | None) -> str:
    if not raw_lang:
        return "en"
    cleaned = raw_lang.strip().lower().replace("_", "-")
    base = cleaned.split("-")[0]
    return base if base else "en"


def serialize_guide(guide: RecoveryGuide, *, lang: str = "en") -> RecoveryGuideOut:
    """Resolve requested localization cleanly with explicit fallback metadata."""
    requested = normalize_lang(lang)
    default_lang = normalize_lang(guide.default_language)
    translations = guide.translations_json if isinstance(guide.translations_json, dict) else {}

    selected_translation = translations.get(requested)
    if (
        isinstance(selected_translation, dict)
        and requested != default_lang
        and selected_translation.get("title")
    ):
        actual_lang = requested
        is_fallback = False
        title = str(selected_translation.get("title", guide.title))
        summary = str(selected_translation.get("summary", guide.summary))
        disclaimer = str(selected_translation.get("disclaimer", guide.disclaimer))
        category_name = str(selected_translation.get("category_name") or guide.category_name)
        steps_raw = selected_translation.get("steps_json") or guide.steps_json
        warnings_raw = selected_translation.get("warnings_json") or guide.warnings_json
        prereqs_raw = selected_translation.get("prerequisites_json") or guide.prerequisites_json
    else:
        actual_lang = default_lang
        is_fallback = requested != default_lang
        title = guide.title
        summary = guide.summary
        disclaimer = guide.disclaimer
        category_name = guide.category_name
        steps_raw = guide.steps_json
        warnings_raw = guide.warnings_json
        prereqs_raw = guide.prerequisites_json

    steps = [GuideStep.model_validate(s) for s in (steps_raw or [])]
    available_languages = sorted({default_lang, *(normalize_lang(k) for k in translations)})

    return RecoveryGuideOut(
        id=guide.id,
        slug=guide.slug,
        platform=guide.platform,
        category_slug=guide.category_slug,
        category_name=category_name,
        title=title,
        summary=summary,
        disclaimer=disclaimer,
        difficulty=guide.difficulty,
        estimated_read_minutes=guide.estimated_read_minutes,
        is_featured=guide.is_featured,
        cover_image_ref=guide.cover_image_ref,
        steps_json=steps,
        warnings_json=[str(w) for w in (warnings_raw or [])],
        prerequisites_json=[str(p) for p in (prereqs_raw or [])],
        related_slugs_json=[str(r) for r in (guide.related_slugs_json or [])],
        android_min_sdk=guide.android_min_sdk,
        sort_order=guide.sort_order,
        requested_language=requested,
        actual_language=actual_lang,
        is_fallback_language=is_fallback,
        available_languages=available_languages,
        updated_at=guide.updated_at,
    )


def _matches_search(guide_out: RecoveryGuideOut, query: str) -> bool:
    needle = query.strip().lower()
    if not needle:
        return True
    if (
        needle in guide_out.title.lower()
        or needle in guide_out.summary.lower()
        or needle in guide_out.category_name.lower()
        or needle in guide_out.platform.lower()
        or needle in guide_out.slug.lower()
    ):
        return True
    return any(
        needle in step.title.lower() or needle in step.instruction.lower()
        for step in guide_out.steps_json
    )


async def list_guides(
    db: AsyncSession,
    *,
    platform: str | None = None,
    category: str | None = None,
    q: str | None = None,
    featured: bool | None = None,
    difficulty: str | None = None,
    lang: str = "en",
    sort: str = "order",
    limit: int = 50,
    offset: int = 0,
    published_only: bool = True,
) -> tuple[list[RecoveryGuideOut], int]:
    stmt = select(RecoveryGuide)
    if published_only:
        stmt = stmt.where(RecoveryGuide.is_published.is_(True))
    if platform:
        stmt = stmt.where(RecoveryGuide.platform == platform.strip().lower())
    if category:
        stmt = stmt.where(RecoveryGuide.category_slug == category.strip().lower())
    if featured is not None:
        stmt = stmt.where(RecoveryGuide.is_featured.is_(featured))
    if difficulty:
        stmt = stmt.where(RecoveryGuide.difficulty == difficulty.strip().lower())

    if sort == "updated":
        stmt = stmt.order_by(RecoveryGuide.updated_at.desc(), RecoveryGuide.sort_order.asc())
    elif sort == "read_time":
        stmt = stmt.order_by(
            RecoveryGuide.estimated_read_minutes.asc(), RecoveryGuide.sort_order.asc()
        )
    else:
        stmt = stmt.order_by(RecoveryGuide.sort_order.asc(), RecoveryGuide.title.asc())

    result = await db.execute(stmt)
    rows = list(result.scalars().all())
    serialized = [serialize_guide(g, lang=lang) for g in rows]
    if q and q.strip():
        serialized = [g for g in serialized if _matches_search(g, q)]

    total = len(serialized)
    return serialized[offset : offset + limit], total


async def list_guide_categories(
    db: AsyncSession, *, lang: str = "en"
) -> list[GuideCategoryOut]:
    stmt = (
        select(RecoveryGuide)
        .where(RecoveryGuide.is_published.is_(True))
        .order_by(RecoveryGuide.sort_order.asc(), RecoveryGuide.title.asc())
    )
    rows = list((await db.execute(stmt)).scalars().all())
    grouped: dict[str, tuple[str, int]] = {}
    for row in rows:
        item = serialize_guide(row, lang=lang)
        prev = grouped.get(item.category_slug)
        if prev is None:
            grouped[item.category_slug] = (item.category_name, 1)
        else:
            grouped[item.category_slug] = (prev[0], prev[1] + 1)

    return [
        GuideCategoryOut(slug=slug, name=name, guide_count=count)
        for slug, (name, count) in grouped.items()
    ]


async def get_guide_by_slug(db: AsyncSession, slug: str) -> RecoveryGuide:
    result = await db.execute(
        select(RecoveryGuide).where(
            RecoveryGuide.slug == slug,
            RecoveryGuide.is_published.is_(True),
        )
    )
    guide = result.scalar_one_or_none()
    if guide is None:
        raise NotFoundError("Recovery guide not found")
    return guide


async def create_guide(db: AsyncSession, payload: RecoveryGuideCreate) -> RecoveryGuide:
    existing = await db.execute(select(RecoveryGuide).where(RecoveryGuide.slug == payload.slug))
    if existing.scalar_one_or_none() is not None:
        raise ConflictError(f"Guide '{payload.slug}' already exists")
    data = payload.model_dump()
    data["steps_json"] = [step.model_dump() for step in payload.steps_json]
    guide = RecoveryGuide(**data)
    db.add(guide)
    await db.commit()
    await db.refresh(guide)
    return guide


async def list_user_bookmarks(db: AsyncSession, user: User) -> list[GuideBookmark]:
    stmt = (
        select(GuideBookmark)
        .where(GuideBookmark.user_id == user.id)
        .order_by(GuideBookmark.created_at.desc())
    )
    return list((await db.execute(stmt)).scalars().all())


async def upsert_user_bookmark(db: AsyncSession, user: User, slug: str) -> GuideBookmark:
    await get_guide_by_slug(db, slug)
    existing = (
        await db.execute(
            select(GuideBookmark).where(
                GuideBookmark.user_id == user.id,
                GuideBookmark.guide_slug == slug,
            )
        )
    ).scalar_one_or_none()
    if existing is None:
        existing = GuideBookmark(user_id=user.id, guide_slug=slug)
        db.add(existing)
        await db.commit()
        await db.refresh(existing)
    return existing


async def remove_user_bookmark(db: AsyncSession, user: User, slug: str) -> None:
    result = await db.execute(
        delete(GuideBookmark).where(
            GuideBookmark.user_id == user.id,
            GuideBookmark.guide_slug == slug,
        )
    )
    await db.commit()
    if result.rowcount == 0:
        raise NotFoundError("Guide bookmark not found")


async def list_user_progress(db: AsyncSession, user: User) -> list[GuideProgressOut]:
    stmt = (
        select(GuideProgress)
        .where(GuideProgress.user_id == user.id)
        .order_by(GuideProgress.updated_at.desc())
    )
    rows = list((await db.execute(stmt)).scalars().all())
    return [
        GuideProgressOut(
            guide_slug=r.guide_slug,
            completed_steps=sorted({int(s) for s in (r.completed_steps_json or [])}),
            updated_at=r.updated_at,
        )
        for r in rows
    ]


async def upsert_user_progress(
    db: AsyncSession, user: User, slug: str, completed_steps: list[int]
) -> GuideProgressOut:
    await get_guide_by_slug(db, slug)
    normalized_steps = sorted({int(s) for s in completed_steps if int(s) >= 1})
    existing = (
        await db.execute(
            select(GuideProgress).where(
                GuideProgress.user_id == user.id,
                GuideProgress.guide_slug == slug,
            )
        )
    ).scalar_one_or_none()
    if existing is None:
        existing = GuideProgress(
            user_id=user.id,
            guide_slug=slug,
            completed_steps_json=normalized_steps,
        )
        db.add(existing)
    else:
        existing.completed_steps_json = normalized_steps
    await db.commit()
    await db.refresh(existing)
    return GuideProgressOut(
        guide_slug=existing.guide_slug,
        completed_steps=normalized_steps,
        updated_at=existing.updated_at,
    )
