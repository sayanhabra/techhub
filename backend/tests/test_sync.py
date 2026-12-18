"""User sync tests: favorites, privacy-safe tool history, and digital notes."""

from httpx import AsyncClient


async def test_favorites_history_and_notes_sync(
    client: AsyncClient, user_headers: dict[str, str]
) -> None:
    # Favorites upsert + list + delete
    put_fav = await client.put(
        "/api/v1/sync/favorites",
        headers=user_headers,
        json={"target_type": "tool", "target_id": "pdf-merge", "label": "PDF Merge"},
    )
    assert put_fav.status_code == 200

    favs = await client.get("/api/v1/sync/favorites?target_type=tool", headers=user_headers)
    assert favs.status_code == 200
    assert len(favs.json()) == 1

    del_fav = await client.delete("/api/v1/sync/favorites/tool/pdf-merge", headers=user_headers)
    assert del_fav.status_code == 200

    # History metadata logging + pagination + clear
    hist_post = await client.post(
        "/api/v1/sync/history",
        headers=user_headers,
        json={
            "tool_slug": "image-compress",
            "action_label": "Compressed 3 photos",
            "file_count": 3,
            "bytes_processed": 4_200_000,
            "bytes_saved": 2_900_000,
            "duration_ms": 620,
            "metadata_json": {"format": "jpg", "quality": 80},
        },
    )
    assert hist_post.status_code == 201

    hist_get = await client.get("/api/v1/sync/history", headers=user_headers)
    assert hist_get.status_code == 200
    assert hist_get.json()["total"] == 1
    assert hist_get.json()["items"][0]["bytes_saved"] == 2_900_000

    hist_del = await client.delete("/api/v1/sync/history", headers=user_headers)
    assert hist_del.status_code == 200

    # Notes offline batch sync + soft delete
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

    # Idempotent update via same client_id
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

    soft_del = await client.delete(f"/api/v1/sync/notes/{note_id}", headers=user_headers)
    assert soft_del.status_code == 200

    active_notes = await client.get("/api/v1/sync/notes", headers=user_headers)
    assert active_notes.status_code == 200
    assert active_notes.json() == []
