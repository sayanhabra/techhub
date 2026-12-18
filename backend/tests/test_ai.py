"""Tests for cost-controlled AI Utilities and credit gating."""

import asyncio

from httpx import AsyncClient


async def test_ai_utilities_and_credit_quota(
    client: AsyncClient,
    user_headers: dict[str, str],
    admin_headers: dict[str, str],
    regular_user,
) -> None:
    credits = await client.get("/api/v1/ai/credits", headers=user_headers)
    assert credits.status_code == 200
    initial_total = credits.json()["total_available"]
    assert initial_total == 3  # Matches TEST_SETTINGS.ai_free_daily_credits

    # Exhaust all free daily credits
    for _ in range(initial_total):
        res = await client.post(
            "/api/v1/ai/summarize",
            headers=user_headers,
            json={
                "text": "TechHub+ provides fast, offline-first PDF and image utilities on Android.",
                "style": "bullet_points",
            },
        )
        assert res.status_code == 200
        assert res.json()["provider"] == "stub"

    # Next call should hit 429 Quota Exceeded
    exhausted = await client.post(
        "/api/v1/ai/translate",
        headers=user_headers,
        json={"text": "Hello world", "target_language": "Hindi"},
    )
    assert exhausted.status_code == 429

    # Grant 2 paid credits and fire 5 concurrent AI calls: only 2 may succeed
    grant = await client.post(
        f"/api/v1/admin/users/{regular_user.id}/ai-credits",
        headers=admin_headers,
        json={"credits": 2},
    )
    assert grant.status_code == 200
    assert grant.json()["total_available"] == 2

    responses = await asyncio.gather(
        *[
            client.post(
                "/api/v1/ai/grammar",
                headers=user_headers,
                json={"text": "This are test sentence.", "tone": "neutral"},
            )
            for _ in range(5)
        ]
    )
    codes = sorted(r.status_code for r in responses)
    assert codes == [200, 200, 429, 429, 429]

    after_credits = await client.get("/api/v1/ai/credits", headers=user_headers)
    assert after_credits.json()["total_available"] == 0
