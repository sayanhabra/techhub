"""Catalog, tools, feature flags, and bootstrap tests."""

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.catalog.models import Category, FeatureFlag, Tool


async def test_catalog_bootstrap_and_filters(client: AsyncClient, db_session: AsyncSession) -> None:
    pdf_cat = Category(
        slug="pdf-tools",
        name="PDF Tools",
        description="Local PDF utilities",
        sort_order=1,
    )
    qr_cat = Category(
        slug="qr-barcode",
        name="QR & Barcode",
        description="Offline QR tools",
        sort_order=2,
    )
    db_session.add_all([pdf_cat, qr_cat])
    await db_session.flush()

    db_session.add_all(
        [
            Tool(
                category_id=pdf_cat.id,
                slug="pdf-merge",
                name="PDF Merge",
                execution_mode="offline",
                is_featured=True,
                sort_order=1,
            ),
            Tool(
                category_id=qr_cat.id,
                slug="upi-qr",
                name="UPI QR Generator",
                execution_mode="offline",
                is_featured=False,
                sort_order=1,
            ),
            FeatureFlag(key="ai_utilities_enabled", is_enabled=True, description="AI toggle"),
        ]
    )
    await db_session.commit()

    boot = await client.get("/api/v1/catalog/bootstrap")
    assert boot.status_code == 200
    payload = boot.json()
    assert len(payload["categories"]) == 2
    assert len(payload["tools"]) == 2
    assert payload["feature_flags"]["ai_utilities_enabled"]["is_enabled"] is True
    assert payload["theme_palette"]["primary"] == "#2563EB"

    filtered = await client.get("/api/v1/catalog/tools?category=pdf-tools&featured=true")
    assert filtered.status_code == 200
    assert [t["slug"] for t in filtered.json()] == ["pdf-merge"]
