"""Health probe and readiness degradation tests."""

import io
import logging

from httpx import ASGITransport, AsyncClient

from app.core.database import get_db
from app.main import create_app
from tests.conftest import TEST_SETTINGS


async def test_health_live_and_ready(client: AsyncClient) -> None:
    live = await client.get("/health/live")
    assert live.status_code == 200
    assert live.json()["status"] == "ok"
    assert "X-Request-ID" in live.headers

    ready = await client.get("/health/ready")
    assert ready.status_code == 200
    assert ready.json() == {"status": "ready", "database": "connected"}


async def test_health_ready_returns_503_and_masks_secret_on_db_error() -> None:
    class BrokenSession:
        async def execute(self, *_args, **_kwargs) -> None:
            raise ConnectionError("postgresql://user:supersecret@host/db down")

    app = create_app(TEST_SETTINGS)
    buf = io.StringIO()
    handler = logging.StreamHandler(buf)
    health_logger = logging.getLogger("techhub.health")
    health_logger.addHandler(handler)
    try:
        async def broken_db():
            yield BrokenSession()

        app.dependency_overrides[get_db] = broken_db
        transport = ASGITransport(app=app)
        async with AsyncClient(transport=transport, base_url="http://test") as ac:
            resp = await ac.get("/health/ready")
    finally:
        health_logger.removeHandler(handler)

    logged = buf.getvalue()
    assert resp.status_code == 503
    assert resp.json() == {"status": "degraded", "database": "unreachable"}
    assert "supersecret" not in logged
    assert "ConnectionError" in logged
