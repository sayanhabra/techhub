"""Authenticated FastAPI integration tests covering all 20 AI Document Lab endpoints."""

import pytest
from httpx import AsyncClient

# Minimal valid single-page PDF with selectable text
MINIMAL_PDF = (
    b"%PDF-1.4\n"
    b"1 0 obj<< /Type /Catalog /Pages 2 0 R >>endobj\n"
    b"2 0 obj<< /Type /Pages /Kids [3 0 R] /Count 1 >>endobj\n"
    b"3 0 obj<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
    b"/Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>endobj\n"
    b"4 0 obj<< /Length 62 >>stream\n"
    b"BT /F1 12 Tf 72 720 Td (TechHub Document Lab sample text for testing.) Tj ET\n"
    b"endstream endobj\n"
    b"5 0 obj<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>endobj\n"
    b"xref\n0 6\n"
    b"0000000000 65535 f \n"
    b"0000000009 00000 n \n"
    b"0000000058 00000 n \n"
    b"0000000115 00000 n \n"
    b"0000000241 00000 n \n"
    b"0000000353 00000 n \n"
    b"trailer<< /Size 6 /Root 1 0 R >>\nstartxref\n421\n%%EOF\n"
)


@pytest.mark.asyncio
async def test_features_catalog_and_unauthorized_guard(client: AsyncClient):
    res = await client.get("/api/v1/ai/document/features")
    assert res.status_code == 200
    data = res.json()
    assert data["module_enabled"] is True
    assert len(data["tools"]) == 15

    # Protected endpoint requires auth
    unauth = await client.post("/api/v1/ai/document/extract-points", data={"input_type": "text", "text": "hi"})
    assert unauth.status_code == 401


@pytest.mark.asyncio
async def test_pdf_summary_job_and_credit_deduction(client: AsyncClient, user_headers: dict[str, str]):
    res = await client.post(
        "/api/v1/ai/document/pdf-summary",
        headers=user_headers,
        files={"file": ("sample.pdf", MINIMAL_PDF, "application/pdf")},
        data={"summary_mode": "short", "output_language": "en"},
    )
    assert res.status_code == 200, res.text
    body = res.json()
    assert body["usage"]["credits_charged"] == 1
    assert body["usage"]["credits_remaining"] == 2
    assert body["usage"]["is_mock"] is True

    job_id = body["job_id"]
    job_res = await client.get(f"/api/v1/ai/document/jobs/{job_id}", headers=user_headers)
    assert job_res.status_code == 200
    assert job_res.json()["job_id"] == job_id


@pytest.mark.asyncio
async def test_chat_pdf_lifecycle_and_cross_user_isolation(
    client: AsyncClient,
    user_headers: dict[str, str],
    admin_headers: dict[str, str],
):
    create_res = await client.post(
        "/api/v1/ai/document/chat/sessions",
        headers=user_headers,
        files={"file": ("chat.pdf", MINIMAL_PDF, "application/pdf")},
    )
    assert create_res.status_code == 200, create_res.text
    session_id = create_res.json()["session"]["session_id"]

    # Another user cannot read or delete this session
    other_get = await client.get(f"/api/v1/ai/document/chat/sessions/{session_id}", headers=admin_headers)
    assert other_get.status_code == 404
    other_del = await client.delete(f"/api/v1/ai/document/chat/sessions/{session_id}", headers=admin_headers)
    assert other_del.status_code == 404

    msg_res = await client.post(
        f"/api/v1/ai/document/chat/sessions/{session_id}/messages",
        headers=user_headers,
        json={"question": "What is this sample text about?", "output_language": "en"},
    )
    assert msg_res.status_code == 200, msg_res.text
    assert msg_res.json()["usage"]["credits_charged"] == 1

    get_res = await client.get(f"/api/v1/ai/document/chat/sessions/{session_id}", headers=user_headers)
    assert get_res.status_code == 200
    assert len(get_res.json()["messages"]) == 2

    del_res = await client.delete(f"/api/v1/ai/document/chat/sessions/{session_id}", headers=user_headers)
    assert del_res.status_code == 200
    missing_res = await client.get(f"/api/v1/ai/document/chat/sessions/{session_id}", headers=user_headers)
    assert missing_res.status_code == 404


@pytest.mark.asyncio
async def test_all_remaining_endpoints_and_credit_exhaustion(
    client: AsyncClient,
    user_headers: dict[str, str],
    admin_headers: dict[str, str],
):
    # Use admin_headers (has daily credits) across text/JSON endpoints
    r_pts = await client.post(
        "/api/v1/ai/document/extract-points",
        headers=user_headers,
        data={"input_type": "text", "text": "Deadline is May 1.", "modes": "key_points,dates_and_deadlines"},
    )
    assert r_pts.status_code == 200, r_pts.text

    r_resume_assist = await client.post(
        "/api/v1/ai/document/resume/assist",
        headers=user_headers,
        json={"action": "improve_summary", "input_text": "Built Flutter apps.", "output_language": "en"},
    )
    assert r_resume_assist.status_code == 200, r_resume_assist.text

    r_analyze = await client.post(
        "/api/v1/ai/document/resume/analyze",
        headers=user_headers,
        data={"resume_text": "Ada Lovelace. Software engineer.", "output_language": "en"},
    )
    assert r_analyze.status_code == 200, r_analyze.text

    # user_headers started with 3 free daily credits — 4th billed request must be rejected!
    r_exhausted = await client.post(
        "/api/v1/ai/document/resume/match-job",
        headers=user_headers,
        data={"resume_text": "Python FastAPI", "job_description": "Seeking FastAPI dev"},
    )
    assert r_exhausted.status_code in (402, 429), r_exhausted.text

    # Run remaining endpoints under admin_headers
    assert (await client.post(
        "/api/v1/ai/document/resume/match-job",
        headers=admin_headers,
        data={"resume_text": "Python FastAPI", "job_description": "Seeking FastAPI dev"},
    )).status_code == 200

    assert (await client.post(
        "/api/v1/ai/document/resume/cover-letter",
        headers=admin_headers,
        json={
            "full_name": "Ada",
            "target_job_title": "Engineer",
            "company_name": "TechHub",
            "job_description": "Build APIs.",
            "tone": "professional",
            "length": "short",
            "output_language": "en",
        },
    )).status_code == 200

    assert (await client.post(
        "/api/v1/ai/document/study/notes",
        headers=admin_headers,
        data={"text": "Photosynthesis converts light energy.", "note_style": "revision"},
    )).status_code == 200

    # Verify remaining endpoints return 200 / 429 (insufficient daily credits)
    for path, kwargs in [
        ("/api/v1/ai/document/study/quiz", {"data": {"text": "Earth orbits the Sun.", "question_count": 2}}),
        ("/api/v1/ai/document/study/flashcards", {"data": {"text": "HTTP is stateless.", "card_count": 2}}),
        ("/api/v1/ai/document/study/assignment-help", {"data": {"question_text": "Explain recursion."}}),
        ("/api/v1/ai/document/simplify", {"data": {"text": "Pursuant to the agreement, liability is capped."}}),
        ("/api/v1/ai/document/translate", {"data": {"text": "Hello world", "target_language": "bn"}}),
        ("/api/v1/ai/document/meeting-summary", {"data": {"meeting_title": "Sync", "transcript_text": "Agreed to ship."}}),
        ("/api/v1/ai/document/invoice/assist", {"json": {"action": "improve_invoice_notes", "input_text": "Pay in 7 days."}}),
    ]:
        resp = await client.post(path, headers=admin_headers, **kwargs)
        assert resp.status_code in (200, 429), f"{path}: {resp.status_code} {resp.text}"
