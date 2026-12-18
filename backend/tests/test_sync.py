"""User sync tests: favorites, idempotent history, versioned notes, since cursors, isolation."""

from datetime import UTC, datetime, timedelta

from httpx import AsyncClient

from app.core.security import create_access_token
from app.modules.auth.models import User


async def test_favorites_history_and_notes_sync(
    client: AsyncClient, user_headers: dict[str, str]
) -> None:
    # Favorites upsert + list + updated_at + delete
    put_fav = await client.put(
        "/api/v1/sync/favorites",
        headers=user_headers,
        json={"target_type": "tool", "target_id": "pdf-merge", "label": "PDF Merge"},
    )
    assert put_fav.status_code == 200
    assert "updated_at" in put_fav.json()

    favs = await client.get("/api/v1/sync/favorites?target_type=tool", headers=user_headers)
    assert favs.status_code == 200
    assert len(favs.json()) == 1

    future_since = (datetime.now(UTC) + timedelta(minutes=5)).isoformat()
    empty_since = await client.get(
        "/api/v1/sync/favorites",
        headers=user_headers,
        params={"since": future_since},
    )
    assert empty_since.status_code == 200
    assert empty_since.json() == []

    del_fav = await client.delete("/api/v1/sync/favorites/tool/pdf-merge", headers=user_headers)
    assert del_fav.status_code == 200

    # History metadata logging + client_op_id idempotency + pagination + clear
    hist_payload = {
        "client_op_id": "op-hist-001",
        "tool_slug": "image-compress",
        "action_label": "Compressed 3 photos",
        "file_count": 3,
        "bytes_processed": 4_200_000,
        "bytes_saved": 2_900_000,
        "duration_ms": 620,
        "metadata_json": {"format": "jpg", "quality": 80},
    }
    hist_post = await client.post("/api/v1/sync/history", headers=user_headers, json=hist_payload)
    assert hist_post.status_code == 201
    first_hist_id = hist_post.json()["id"]

    # Duplicate retry with same client_op_id must return same record without inserting duplicate
    hist_retry = await client.post("/api/v1/sync/history", headers=user_headers, json=hist_payload)
    assert hist_retry.status_code == 201
    assert hist_retry.json()["id"] == first_hist_id

    hist_get = await client.get("/api/v1/sync/history", headers=user_headers)
    assert hist_get.status_code == 200
    assert hist_get.json()["total"] == 1
    assert hist_get.json()["items"][0]["bytes_saved"] == 2_900_000

    hist_del = await client.delete("/api/v1/sync/history", headers=user_headers)
    assert hist_del.status_code == 200

    # Notes offline batch sync + version increment + soft delete
    batch = await client.post(
        "/api/v1/sync/notes/batch",
        headers=user_headers,
        json={
            "notes": [
                {
                    "client_id": "local-note-1",
                    "title": "GST Invoice Checklist",
                    "content": "Verify HSN and GSTIN",
                    "is_pinned": True,
                }
            ]
        },
    )
    assert batch.status_code == 200
    note_id = batch.json()[0]["id"]
    assert batch.json()[0]["version"] == 1

    # Idempotent update via same client_id increments version
    batch_update = await client.post(
        "/api/v1/sync/notes/batch",
        headers=user_headers,
        json={
            "notes": [
                {
                    "client_id": "local-note-1",
                    "title": "GST Invoice Checklist v2",
                    "content": "Updated",
                    "is_pinned": True,
                }
            ]
        },
    )
    assert batch_update.status_code == 200
    assert batch_update.json()[0]["id"] == note_id
    assert batch_update.json()[0]["title"] == "GST Invoice Checklist v2"
    assert batch_update.json()[0]["version"] == 2

    # Optimistic conflict sync: stale expected_version=1 produces conflict while new note succeeds
    conflict_sync = await client.post(
        "/api/v1/sync/notes/sync",
        headers=user_headers,
        json={
            "notes": [
                {
                    "client_id": "local-note-1",
                    "title": "Stale Client Overwrite",
                    "content": "Old edit",
                    "expected_version": 1,
                },
                {
                    "client_id": "local-note-2",
                    "title": "Independent New Note",
                    "content": "Should still succeed",
                },
            ]
        },
    )
    assert conflict_sync.status_code == 200
    sync_body = conflict_sync.json()
    assert len(sync_body["conflicts"]) == 1
    assert sync_body["conflicts"][0]["client_id"] == "local-note-1"
    assert sync_body["conflicts"][0]["server_note"]["title"] == "GST Invoice Checklist v2"
    assert sync_body["conflicts"][0]["server_note"]["version"] == 2
    assert len(sync_body["synced"]) == 1
    assert sync_body["synced"][0]["client_id"] == "local-note-2"

    soft_del = await client.delete(f"/api/v1/sync/notes/{note_id}", headers=user_headers)
    assert soft_del.status_code == 200

    active_notes = await client.get("/api/v1/sync/notes", headers=user_headers)
    assert active_notes.status_code == 200
    assert [n["client_id"] for n in active_notes.json()] == ["local-note-2"]

    with_deleted = await client.get(
        "/api/v1/sync/notes",
        headers=user_headers,
        params={"include_deleted": True},
    )
    assert with_deleted.status_code == 200
    deleted_row = next(n for n in with_deleted.json() if n["client_id"] == "local-note-1")
    assert deleted_row["is_deleted"] is True
    assert deleted_row["version"] == 3


async def test_sync_account_isolation_between_users(
    client: AsyncClient,
    user_headers: dict[str, str],
    admin_user: User,
) -> None:
    from tests.conftest import TEST_SETTINGS

    other_token, _ = create_access_token(admin_user.id, admin_user.role, settings=TEST_SETTINGS)
    other_headers = {"Authorization": f"Bearer {other_token}"}

    # User A creates favorite, history, and note
    await client.put(
        "/api/v1/sync/favorites",
        headers=user_headers,
        json={"target_type": "tool", "target_id": "gst-calculator", "label": "GST"},
    )
    await client.post(
        "/api/v1/sync/history",
        headers=user_headers,
        json={"tool_slug": "gst-calculator", "action_label": "Computed GST"},
    )
    note_resp = await client.post(
        "/api/v1/sync/notes/batch",
        headers=user_headers,
        json={
            "notes": [
                {"client_id": "shared-id", "title": "User A Private Note", "content": "Secret"}
            ]
        },
    )
    user_a_note_id = note_resp.json()[0]["id"]

    # User B sees zero records and cannot delete User A's note
    assert (await client.get("/api/v1/sync/favorites", headers=other_headers)).json() == []
    assert (await client.get("/api/v1/sync/history", headers=other_headers)).json()["total"] == 0
    assert (await client.get("/api/v1/sync/notes", headers=other_headers)).json() == []
    del_resp = await client.delete(f"/api/v1/sync/notes/{user_a_note_id}", headers=other_headers)
    assert del_resp.status_code == 404

    # Anonymous calls are rejected
    assert (await client.get("/api/v1/sync/notes")).status_code == 401
