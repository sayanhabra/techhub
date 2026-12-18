"""Recovery guides API, localization, search/pagination, bookmarks, progress, and seed tests."""

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import create_access_token
from app.modules.auth.models import User
from app.modules.guides.models import RecoveryGuide
from app.modules.guides.seed_catalog import SEED_GUIDES, seed_multilingual_guides


async def test_guides_seed_localization_search_pagination_and_unpublished(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    inserted, updated = await seed_multilingual_guides(db_session)
    assert inserted == len(SEED_GUIDES)
    assert updated == 0

    # Add an unpublished draft guide to prove it is never exposed publicly.
    db_session.add(
        RecoveryGuide(
            slug="draft-internal-guide",
            platform="android",
            category_slug="android-data-recovery",
            category_name="Android Data Recovery",
            title="Draft Guide",
            summary="Should stay hidden",
            disclaimer="Internal unpublished draft only.",
            steps_json=[{"step_number": 1, "title": "Hidden", "instruction": "Do not expose"}],
            is_published=False,
        )
    )
    await db_session.commit()

    # Re-running seed is idempotent (0 new inserts, 0 updates).
    inserted_again, updated_again = await seed_multilingual_guides(db_session)
    assert inserted_again == 0
    assert updated_again == 0

    # Backwards-compatible GET /api/v1/guides returns list[RecoveryGuideOut].
    res_en = await client.get("/api/v1/guides")
    assert res_en.status_code == 200
    items_en = res_en.json()
    assert len(items_en) == 8
    assert all(g["slug"] != "draft-internal-guide" for g in items_en)
    assert all(g["actual_language"] == "en" and not g["is_fallback_language"] for g in items_en)

    # Categories endpoint returns all 8 categories.
    cats_bn = await client.get("/api/v1/guides/categories?lang=bn")
    assert cats_bn.status_code == 200
    assert len(cats_bn.json()) == 8
    assert any(c["slug"] == "whatsapp-recovery" for c in cats_bn.json())

    # Hindi detail & Bengali search filtering work accurately.
    res_hi = await client.get("/api/v1/guides/whatsapp-google-drive-restore?lang=hi")
    assert res_hi.status_code == 200
    hi_body = res_hi.json()
    assert hi_body["actual_language"] == "hi"
    assert hi_body["is_fallback_language"] is False
    assert "WhatsApp" in hi_body["title"]
    assert len(hi_body["warnings_json"]) >= 1
    assert len(hi_body["prerequisites_json"]) >= 1
    assert len(hi_body["related_slugs_json"]) >= 1

    # Unsupported language falls back transparently to English with is_fallback_language=True.
    res_fr = await client.get("/api/v1/guides/whatsapp-google-drive-restore?lang=fr")
    assert res_fr.status_code == 200
    assert res_fr.json()["requested_language"] == "fr"
    assert res_fr.json()["actual_language"] == "en"
    assert res_fr.json()["is_fallback_language"] is True

    # Paginated browse with featured, difficulty, and search filters.
    browse = await client.get("/api/v1/guides/browse?featured=true&limit=2&offset=0")
    assert browse.status_code == 200
    browse_json = browse.json()
    assert browse_json["total"] == 4
    assert len(browse_json["items"]) == 2

    search_res = await client.get("/api/v1/guides?q=OTP&category=privacy-security")
    assert search_res.status_code == 200
    assert [g["slug"] for g in search_res.json()] == ["privacy-and-otp-scam-protection"]

    # Unpublished draft returns 404 by slug.
    draft_res = await client.get("/api/v1/guides/draft-internal-guide")
    assert draft_res.status_code == 404


async def test_guide_bookmarks_and_reading_progress_auth_and_isolation(
    client: AsyncClient,
    db_session: AsyncSession,
    user_headers: dict[str, str],
    admin_user: User,
) -> None:
    from tests.conftest import TEST_SETTINGS

    await seed_multilingual_guides(db_session)
    await db_session.commit()

    # Unauthenticated access is rejected.
    assert (await client.get("/api/v1/guides/me/bookmarks")).status_code == 401
    assert (
        await client.put("/api/v1/guides/whatsapp-google-drive-restore/bookmark")
    ).status_code == 401

    # User A bookmarks & updates step progress.
    bm = await client.put(
        "/api/v1/guides/whatsapp-google-drive-restore/bookmark",
        headers=user_headers,
    )
    assert bm.status_code == 200
    assert bm.json()["guide_slug"] == "whatsapp-google-drive-restore"

    prog = await client.put(
        "/api/v1/guides/whatsapp-google-drive-restore/progress",
        headers=user_headers,
        json={"completed_steps": [2, 1, 2]},
    )
    assert prog.status_code == 200
    assert prog.json()["completed_steps"] == [1, 2]

    # User B cannot see or mutate User A's bookmarks or progress.
    other_token, _ = create_access_token(admin_user.id, admin_user.role, settings=TEST_SETTINGS)
    other_headers = {"Authorization": f"Bearer {other_token}"}
    assert (await client.get("/api/v1/guides/me/bookmarks", headers=other_headers)).json() == []
    assert (await client.get("/api/v1/guides/me/progress", headers=other_headers)).json() == []

    # Removing bookmark works cleanly and second delete returns 404.
    del_bm = await client.delete(
        "/api/v1/guides/whatsapp-google-drive-restore/bookmark",
        headers=user_headers,
    )
    assert del_bm.status_code == 200
    assert (
        await client.delete(
            "/api/v1/guides/whatsapp-google-drive-restore/bookmark",
            headers=user_headers,
        )
    ).status_code == 404
