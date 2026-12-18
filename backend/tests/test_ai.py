"""Tests for cost-controlled AI Utilities and credit gating."""

from httpx import AsyncClient


async def test_ai_utilities_and_credit_quota(
    client: AsyncClient, user_headers: dict[str, str]
) -> None:
    credits = await client.get("/api/v1/ai/credits", headers=user_headers)
    assert credits.status_code == 200
    initial_total = credits.json()["total_available"]
    assert initial_total >= 1

    # Call AI summarize until free daily credits are exhausted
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
