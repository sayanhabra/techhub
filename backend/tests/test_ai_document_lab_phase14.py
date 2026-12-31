"""Phase 14.12 focused verification tests for AI Document Lab."""

import uuid
from datetime import UTC, datetime, timedelta

import pytest

from app.core.config import Settings
from app.core.exceptions import BadRequestError, ExternalServiceError
from app.modules.ai_document_lab.catalog import DOCUMENT_LAB_TOOLS
from app.modules.ai_document_lab.chat_pdf_service import (
    InMemoryDocumentChatStore,
    _retrieve_top_chunks,
    _validate_provider_for_environment,
)
from app.modules.ai_document_lab.pdf_extractor import DocumentChunk
from app.modules.ai_document_lab.point_extractor_service import (
    _parse_and_merge_categories,
    parse_extraction_modes,
)
from app.modules.ai_document_lab.schemas import ChatSessionMetadataOut


def test_catalog_has_all_15_tools_available():
    assert len(DOCUMENT_LAB_TOOLS) == 15
    for tool in DOCUMENT_LAB_TOOLS:
        assert tool.default_availability == "available", tool.tool_id
        assert tool.route_id and tool.route_id.startswith("/ai-document-lab/"), tool.tool_id


def test_production_stub_guard_rejects_stub_in_production():
    prod_stub = Settings(
        _env_file=None,
        environment="production",
        debug=False,
        jwt_secret_key="a" * 16 + "X9!zQ2#mL7@pR4&v",
        cors_origins=["https://app.techhub.example"],
        database_url="postgresql+asyncpg://realuser:s3cr3tPass!@db.example.com:5432/techhub",
        migration_database_url=None,
        ai_provider="stub",
    )
    with pytest.raises(ExternalServiceError):
        _validate_provider_for_environment(prod_stub)


def test_chat_session_ownership_isolation():
    store = InMemoryDocumentChatStore()
    owner_a = uuid.uuid4()
    owner_b = uuid.uuid4()
    now = datetime.now(UTC)
    meta = ChatSessionMetadataOut(
        session_id="sess-test-1",
        file_name="sample.pdf",
        file_size_bytes=1024,
        page_count=2,
        extracted_chars=200,
        chunk_count=1,
        created_at=now,
        expires_at=now + timedelta(hours=1),
    )
    chunk = DocumentChunk(
        chunk_index=1,
        start_page=1,
        end_page=2,
        text="[Page 1]\nAnnual revenue grew by 20 percent.",
        estimated_tokens=10,
    )
    store.create(
        owner_user_id=owner_a,
        metadata=meta,
        chunks=[chunk],
        ttl_seconds=3600,
        max_sessions=10,
    )
    assert store.get_for_user(session_id="sess-test-1", owner_user_id=owner_a, max_sessions=10) is not None
    assert store.get_for_user(session_id="sess-test-1", owner_user_id=owner_b, max_sessions=10) is None
    assert store.delete_for_user(session_id="sess-test-1", owner_user_id=owner_b, max_sessions=10) is False
    assert store.delete_for_user(session_id="sess-test-1", owner_user_id=owner_a, max_sessions=10) is True
    assert store.get_for_user(session_id="sess-test-1", owner_user_id=owner_a, max_sessions=10) is None


def test_lexical_retrieval_prefers_matching_chunk():
    c1 = DocumentChunk(1, 1, 1, "Flutter widgets and Riverpod providers.", 8)
    c2 = DocumentChunk(2, 2, 2, "PostgreSQL indexes and Alembic migrations.", 8)
    from collections import Counter

    from app.modules.ai_document_lab.chat_pdf_service import _tokenize

    top, _ = _retrieve_top_chunks(
        question="How do Alembic migrations work?",
        chunks=[c1, c2],
        chunk_tokens=[Counter(_tokenize(c1.text)), Counter(_tokenize(c2.text))],
        top_k=1,
    )
    assert len(top) == 1
    assert top[0].chunk_index == 2


def test_point_extractor_dedup_and_missing_categories():
    assert parse_extraction_modes("key_points,dates_and_deadlines") == [
        "key_points",
        "dates_and_deadlines",
    ]
    with pytest.raises(BadRequestError):
        parse_extraction_modes("invalid_mode")

    raw_chunk_1 = (
        '{"categories": [{"mode": "key_points", "items": [{"text": "Launch in May"}]},'
        ' {"mode": "risks_and_concerns", "items": []}]}'
    )
    raw_chunk_2 = (
        '{"categories": [{"mode": "key_points", "items": [{"text": "Launch in May!"}]}]}'
    )
    cats, dupes, _ = _parse_and_merge_categories(
        [raw_chunk_1, raw_chunk_2],
        requested_modes=["key_points", "risks_and_concerns"],
        max_page=2,
        has_pages=True,
    )
    assert dupes == 1
    by_mode = {c.mode: c for c in cats}
    assert len(by_mode["key_points"].items) == 1
    assert by_mode["risks_and_concerns"].is_empty is True
    assert by_mode["risks_and_concerns"].items == []
