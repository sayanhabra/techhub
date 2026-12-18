"""Authentication, JWT rotation, user profile, preferences, and deletion tests."""

from httpx import AsyncClient


async def test_register_login_refresh_and_reuse_detection(client: AsyncClient) -> None:
    reg = await client.post(
        "/api/v1/auth/register",
        json={
            "email": "arjun@example.com",
            "password": "Password123!",
            "full_name": "Arjun Mehta",
            "device_name": "Pixel 8",
        },
    )
    assert reg.status_code == 201
    reg_data = reg.json()
    assert reg_data["user"]["email"] == "arjun@example.com"
    assert reg_data["token_type"] == "bearer"
    first_refresh = reg_data["refresh_token"]

    # Duplicate email rejected
    dup = await client.post(
        "/api/v1/auth/register",
        json={
            "email": "ARJUN@example.com",
            "password": "Password123!",
            "full_name": "Duplicate",
        },
    )
    assert dup.status_code == 409

    # Login succeeds
    login = await client.post(
        "/api/v1/auth/login",
        json={"email": "arjun@example.com", "password": "Password123!"},
    )
    assert login.status_code == 200

    # Bad password rejected
    bad = await client.post(
        "/api/v1/auth/login",
        json={"email": "arjun@example.com", "password": "WrongPassword"},
    )
    assert bad.status_code == 401

    # Refresh rotates token
    refreshed = await client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": first_refresh},
    )
    assert refreshed.status_code == 200
    second_refresh = refreshed.json()["refresh_token"]
    assert second_refresh != first_refresh

    # Reusing the already-rotated first refresh token triggers revocation
    reused = await client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": first_refresh},
    )
    assert reused.status_code == 401

    # Second refresh token is also revoked because reuse was detected
    revoked_chain = await client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": second_refresh},
    )
    assert revoked_chain.status_code == 401


async def test_profile_preferences_logout_and_delete(
    client: AsyncClient, user_headers: dict[str, str]
) -> None:
    me = await client.get("/api/v1/users/me", headers=user_headers)
    assert me.status_code == 200
    assert me.json()["email"] == "user@techhub.in"

    patched = await client.patch(
        "/api/v1/users/me",
        headers=user_headers,
        json={"full_name": "Updated Name"},
    )
    assert patched.status_code == 200
    assert patched.json()["full_name"] == "Updated Name"

    prefs = await client.get("/api/v1/users/me/preferences", headers=user_headers)
    assert prefs.status_code == 200
    assert prefs.json()["theme_mode"] == "system"

    prefs_patch = await client.patch(
        "/api/v1/users/me/preferences",
        headers=user_headers,
        json={"theme_mode": "dark", "default_image_quality": 90},
    )
    assert prefs_patch.status_code == 200
    assert prefs_patch.json()["theme_mode"] == "dark"
    assert prefs_patch.json()["default_image_quality"] == 90

    deleted = await client.delete("/api/v1/auth/account", headers=user_headers)
    assert deleted.status_code == 200

    after_delete = await client.get("/api/v1/users/me", headers=user_headers)
    assert after_delete.status_code == 401
