# TechHub+ AI Productivity Lab — Architecture & Phase 17.12 Audit

> **Status:** Source-complete and ready for Phase 17.13 testing. No automated tests, live AI calls, or Android builds were executed in Phase 17.12.

## 1. Architecture
- **Flutter:** `flutter_app/lib/features/ai_productivity_lab/`
  - `domain/` — `productivity.dart`, `plans.dart`, `decision_grid.dart`, `execution.dart`
  - `data/` — `productivity_repository.dart`, `plan_export.dart`
  - `presentation/` — `dashboard.dart`, `workspace.dart`, `planning_form.dart`, `planning_drafts.dart`, `meeting_fields.dart`, `decision_fields.dart`, `decision_results.dart`, `execution_fields.dart`, `execution_results.dart`, `plan_view.dart`, `plan_sections.dart`, `plan_editor.dart`, `plan_history.dart`, `plan_store.dart`, `habit_tracker.dart`, `providers.dart`, `labels.dart`, `plan_labels.dart`
- **Backend:** `backend/app/modules/ai_productivity_lab/`
  - `registry.py`, `schemas.py`, `service.py`, `router.py`, `quality.py`, `telemetry.py`, `planning.py`, `meetings.py`, `decisions.py`, `execution.py`
  - Mounted under `/api/v1/ai/productivity` in `backend/app/main.py`

## 2. Shared Infrastructure Integration
- **Home Entry:** Single `ProductivityEntryCard()` on `home_screen.dart` (no duplicates).
- **Routes:** `/ai-productivity-lab` and `/ai-productivity-lab/:tool` (unknown tool IDs redirect to dashboard). Document, Writing, and Vision Lab routes remain intact.
- **Credit Wallet & Subscriptions:** Reuses `AICreditBalance` / `AIUsageLog` (`app/modules/ai/service.py`), `documentLabRemoteDatasourceProvider`, `user.is_premium`, and HTTPS-validated `subscription_upgrade_url` / `ai_credit_packs_url`.
- **Shared AI Gateway:** Reuses `get_ai_provider(settings)` — provider switching requires only changing `AI_PROVIDER`, `AI_API_BASE_URL`, `AI_DEFAULT_MODEL`, and `AI_API_KEY` on the backend.
- **Localization:** 197 keys verified with exact parity across `app_en.arb`, `app_bn.arb`, and `app_hi.arb`.

## 3. API Endpoints
- `GET /api/v1/ai/productivity/features` — Public catalog, authoritative credit prices, input caps, and optional HTTPS upgrade/credit-pack URLs.
- `GET /api/v1/ai/productivity/recent` — Authenticated user's last 5 productivity generations (`AIUsageLog`).
- `POST /api/v1/ai/productivity/generate` — Authenticated, rate-limited, idempotent (`uuid5`), server-priced execution with atomic debit and rollback refund on failure/timeout/invalid output.

## 4. Environment Variables (No Secrets Exposed)
Reuses existing backend settings:
- `AI_PROVIDER` (`stub` | `openai_compatible`)
- `AI_API_BASE_URL`, `AI_DEFAULT_MODEL`, `AI_API_KEY` (backend-only)
- `AI_MAX_INPUT_CHARS`, `AI_FREE_DAILY_CREDITS`
- `AI_PRODUCTIVITY_COSTS` (optional per-tool override, validated `ge=1, le=3`)
- `AI_PRODUCTIVITY_PREMIUM_TOOLS` (optional tool ID allowlist)
- `SUBSCRIPTION_UPGRADE_URL`, `AI_CREDIT_PACKS_URL` (optional HTTPS links)
- `RATE_LIMIT_BACKEND` (`memory` | `redis`), `REDIS_URL`

## 5. Complete 20-Tool Catalog & Status

| # | Tool ID | Category | Credits | Form | Result View | Backend Contract | History / Export | Status |
|---:|---|---|---:|---|---|---|---|---|
| 1 | `daily_planner` | Planning | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 2 | `weekly_planner` | Planning | 3 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 3 | `goal_planner` | Planning | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 4 | `project_planner` | Planning | 3 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 5 | `task_breakdown` | Planning | 1 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 6 | `meeting_agenda` | Meetings | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 7 | `meeting_summary` | Meetings | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 8 | `action_item_extractor` | Meetings | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 9 | `meeting_followup_planner` | Meetings | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 10 | `decision_matrix` | Decisions | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 11 | `pros_cons_analyzer` | Decisions | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 12 | `swot_analyzer` | Decisions | 3 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 13 | `root_cause_analyzer` | Decisions | 3 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 14 | `priority_matrix` | Execution | 1 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 15 | `time_block_planner` | Execution | 2 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 16 | `focus_session_planner` | Execution | 1 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 17 | `sop_generator` | Execution | 3 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 18 | `checklist_generator` | Execution | 1 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 19 | `workflow_optimizer` | Execution | 3 | Implemented | Implemented | Implemented | Implemented | Implemented |
| 20 | `habit_planner` | Execution | 1 | Implemented | Implemented | Implemented | Implemented | Implemented |

## 6. Privacy & Deployment Limitations
- Backend stores **no** meeting notes or transcripts in `AIUsageLog` (only metadata & token/credit counts).
- Local saved plans are capped at 20 per owner and support clear/delete; favorites use unencrypted `SharedPreferences`.
- No database migrations required (reuses existing tables).
- No new Android permissions or paid dependencies added.
- **Single-worker rate limit / busy-guard default:** Enable `RATE_LIMIT_BACKEND=redis` before scaling to multiple Render instances.
