"""Focused authorization, expiry, revocation, and idempotency tests for Phase 17.14."""

from datetime import UTC, datetime, timedelta

import pytest

from app.core.config import get_settings


@pytest.mark.asyncio
async def test_entitlements_default_production_and_auth_guards(client, user_headers):
    settings = get_settings()
    assert settings.internal_tester_entitlements_enabled is False

    unauth = await client.get("/api/v1/account/entitlements")
    assert unauth.status_code == 401

    free_resp = await client.get(
        "/api/v1/account/entitlements?is_internal_tester=true&premium_enabled=true",
        headers=user_headers,
    )
    assert free_resp.status_code == 200
    body = free_resp.json()
    assert body["access_level"] == "free"
    assert body["is_internal_tester"] is False
    assert body["premium_enabled"] is False
    assert body["ads_enabled"] is True
    assert body["subscription_required"] is True

    # Non-admin must never manage internal testers.
    forbidden = await client.get("/api/v1/admin/internal-testers", headers=user_headers)
    assert forbidden.status_code == 403


@pytest.mark.asyncio
async def test_internal_tester_lifecycle_idempotent_grant_and_revocation(
    client, admin_headers, user_headers, regular_user, monkeypatch
):
    from app.core import config

    app = client._transport.app
    base_settings = app.state.settings
    enabled_settings = base_settings.model_copy(
        update={
            "internal_tester_entitlements_enabled": True,
            "internal_tester_ai_monthly_credits": 100,
            "internal_tester_daily_ai_request_limit": 15,
        }
    )

    # Override request-scoped settings dependency used by entitlements router.
    app.dependency_overrides[config.get_request_settings] = lambda: enabled_settings
    try:
        # 1. Admin creates internal tester account.
        create_resp = await client.post(
            "/api/v1/admin/internal-testers",
            headers=admin_headers,
            json={"user_id": str(regular_user.id), "ai_credit_allowance": 100},
        )
        assert create_resp.status_code == 201
        tester_id = create_resp.json()["id"]

        # 2. Authorized tester receives premium access with ads disabled & bounded limits.
        ent = await client.get("/api/v1/account/entitlements", headers=user_headers)
        assert ent.status_code == 200
        data = ent.json()
        assert data["access_level"] == "internal_tester"
        assert data["is_internal_tester"] is True
        assert data["premium_enabled"] is True
        assert data["ads_enabled"] is False
        assert data["ai_credit_limit"] == 100
        assert data["daily_ai_request_limit"] == 15

        # 3. Monthly credit grant is strictly idempotent per YYYY-MM.
        grant1 = await client.post(
            f"/api/v1/admin/internal-testers/{tester_id}/grant-credits",
            headers=admin_headers,
        )
        assert grant1.status_code == 200
        assert grant1.json()["credits_granted"] == 100
        assert grant1.json()["already_granted"] is False

        grant2 = await client.post(
            f"/api/v1/admin/internal-testers/{tester_id}/grant-credits",
            headers=admin_headers,
        )
        assert grant2.status_code == 200
        assert grant2.json()["credits_granted"] == 0
        assert grant2.json()["already_granted"] is True

        # 4. Expired tester immediately loses tester entitlement.
        past = (datetime.now(UTC) - timedelta(days=1)).isoformat()
        upd = await client.patch(
            f"/api/v1/admin/internal-testers/{tester_id}",
            headers=admin_headers,
            json={"expires_at": past},
        )
        assert upd.status_code == 200
        ent_expired = await client.get("/api/v1/account/entitlements", headers=user_headers)
        assert ent_expired.json()["access_level"] == "free"
        assert ent_expired.json()["is_internal_tester"] is False

        # Expired tester cannot receive new credit grants.
        grant_expired = await client.post(
            f"/api/v1/admin/internal-testers/{tester_id}/grant-credits",
            headers=admin_headers,
        )
        assert grant_expired.status_code == 400

        # 5. Revoke tester access permanently until re-enabled.
        future = (datetime.now(UTC) + timedelta(days=30)).isoformat()
        await client.patch(
            f"/api/v1/admin/internal-testers/{tester_id}",
            headers=admin_headers,
            json={"expires_at": future},
        )
        rev = await client.delete(
            f"/api/v1/admin/internal-testers/{tester_id}",
            headers=admin_headers,
        )
        assert rev.status_code == 200
        assert rev.json()["revoked_at"] is not None

        ent_revoked = await client.get("/api/v1/account/entitlements", headers=user_headers)
        assert ent_revoked.json()["access_level"] == "free"
        assert ent_revoked.json()["premium_enabled"] is False
    finally:
        app.dependency_overrides.pop(config.get_request_settings, None)
