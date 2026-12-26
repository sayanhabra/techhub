# Phase 15.11 — AI Writing Lab Threat Model & Security Baseline

> Honest baseline summary: prompt injection cannot be completely eliminated, and in-memory rate limits / concurrency guards apply per worker process only.

| Risk | Existing Mitigation | Implemented Improvement (Phase 15.11) | Residual Risk | Production Requirement |
| --- | --- | --- | --- | --- |
| **API key theft** | Keys server-side only in `.env`/Render env vars; `git ls-files` confirms no `.env` tracked. | Added `.env.local`, `.env.prod`, `*.pem`, `*.key` to `backend/.gitignore`. | Host/env compromise exposes runtime secret. | Rotate keys periodically via Render env vars; never commit secrets. |
| **Unauthorized access** | JWT auth required (`get_current_user`); identity derived server-side only; `extra="forbid"` rejects client `user_id`/`model`. | Verified across `router.py` and `schemas.py`. | Token theft if device is compromised. | Short-lived access tokens + HTTPS everywhere. |
| **Credit abuse / overspending** | Atomic `AIUsageLog` unique claim (`uuid5(user.id, request_id)`) + HMAC fingerprint + `reserve_ai_credits(..., in_transaction=True)` + `409 PRICE_CHANGED` + rollback refund. | Added per-user in-flight concurrency guard (`429 CONCURRENT_REQUEST`). | Process-local guard does not span multiple workers/instances. | Use Redis or DB advisory locks before multi-instance scaling. |
| **Request flooding** | Sliding-window `rate_limit` on `/features` and `/generate` with trusted-proxy IP extraction. | Documented single-worker scope; per-user concurrency guard added. | Shared-IP NAT users share IP bucket; in-memory resets on restart. | Deploy Redis-backed distributed rate limiting keyed by user ID + IP. |
| **Prompt injection** | Untrusted user text isolated inside JSON user messages; strict Pydantic output validation; no code execution or arbitrary URL fetching. | Verified regex/numeric/claim checks across `schemas.py`, `communication.py`, `marketing.py`, `creator.py`, `creative.py`. | Adversarial prompts may still degrade text quality inside allowed JSON fields. | Never let model output trigger privileged server actions. |
| **Data leakage** | `DioLogger.privatePayload: true` on Flutter; content-free `AIUsageLog`; sanitized `ExternalServiceError` messages. | Verified `writing_generation_complete` / `aborted` logs exclude prompts and outputs. | Local Drift SQLite DB is not encrypted at rest. | Disclose third-party AI processing in privacy policy; consider SQLCipher if required. |
| **Cross-user access** | Drift `writing_records` queries filter by `ownerUserId == owner`; keyed `.family` provider isolates accounts. | Verified in `writing_library.dart`. | Shared unlocked device exposes local OS storage. | Enforce device lock / sign-out cleanup policies. |
| **Cost amplification** | Per-tool `max_input_chars`, per-tool & per-length `max_output_tokens`, translator input-proportional cap, 30s timeout, zero auto-retries. | Verified across `registry.py`, `service.py`, `writing_repository.dart`. | High legitimate traffic increases provider invoice. | Set provider-side budget alerts and hard monthly spend caps. |
| **Provider outage** | 30s timeout, `asyncio.CancelledError` & error `db.rollback()` credit refund, clean `ExternalServiceError`. | Verified structured abort telemetry (`credits_refunded`). | Service unavailable while upstream Gemini is down. | Monitor `/health/ready` and abort rates; keep manual outage banner ready. |

## Key Rotation Procedure

1. Generate a new Gemini API key in Google AI Studio / Cloud Console.
2. Update `AI_API_KEY` in Render environment variables (never commit to Git).
3. Trigger a zero-downtime redeploy and verify `/health/ready` + one authenticated smoke test.
4. Revoke the old key after confirming the new deployment serves healthy responses.
