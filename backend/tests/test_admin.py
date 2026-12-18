"""Tests for Admin RBAC, admin CRUD APIs, and Alembic migration sanity."""

from pathlib import Path

from alembic.config import Config
from httpx import AsyncClient

from alembic import command


async def test_admin_rbac_and_operations(
    client: AsyncClient,
    user_headers: dict[str, str],
    admin_headers: dict[str, str],
) -> None:
    # Regular user is forbidden
    forbidden = await client.get("/api/v1/admin/metrics", headers=user_headers)
    assert forbidden.status_code == 403

    # Admin creates category, tool, flag, guide, offer, and checks metrics
    cat_res = await client.post(
        "/api/v1/admin/categories",
        headers=admin_headers,
        json={"slug": "pdf-tools", "name": "PDF Tools", "sort_order": 1},
    )
    assert cat_res.status_code == 201
    cat_id = cat_res.json()["id"]

    tool_res = await client.post(
        "/api/v1/admin/tools",
        headers=admin_headers,
        json={
            "category_id": cat_id,
            "slug": "pdf-split",
            "name": "PDF Split",
            "execution_mode": "offline",
        },
    )
    assert tool_res.status_code == 201

    flag_res = await client.put(
        "/api/v1/admin/flags",
        headers=admin_headers,
        json={"key": "ads_enabled", "is_enabled": False, "description": "Ads toggle"},
    )
    assert flag_res.status_code == 200

    metrics = await client.get("/api/v1/admin/metrics", headers=admin_headers)
    assert metrics.status_code == 200
    assert metrics.json()["active_tools"] == 1


def test_alembic_upgrade_and_downgrade(tmp_path: Path) -> None:
    db_file = tmp_path / "alembic_test.db"
    cfg = Config("alembic.ini")
    cfg.set_main_option("sqlalchemy.url", f"sqlite+aiosqlite:///{db_file.as_posix()}")

    command.upgrade(cfg, "head")
    command.downgrade(cfg, "base")
    command.upgrade(cfg, "head")
