# Phase 15.10 — AI Writing Lab Cost, Token Budgets & Pricing Reference

> **Status:** Development reference only. Do not treat estimated formulas as actual provider invoices or approved commercial pricing.

## 1. Server-Authoritative Credit & Token Matrix (All 20 Tools)

All prices, limits, models, and entitlements are enforced server-side in `app/modules/ai_writing_lab/registry.py` and `catalog.py` (overridable via `settings.ai_writing_costs`). Clients cannot override model names, credit prices, or token limits.

| # | Tool ID | Category | Default Credits | Max Input Chars | Output Token Budget (`short` / `medium` / `long`) | Temp | Prompt Ver. |
| ---: | --- | --- | ---: | ---: | --- | ---: | --- |
| 1 | `content_writer` | editing | 3 (length: 2/3/4) | 1,500 | 650 / 1,200 / 1,800 | 0.50 | `v1` |
| 2 | `grammar_corrector` | editing | 1 | 4,000 | 900 | 0.10 | `v1` |
| 3 | `text_rewriter` | editing | 2 (short override: 1) | 4,000 | 900 | 0.40 | `v1` |
| 4 | `text_summarizer` | editing | 1 | 7,000 | 700 | 0.20 | `v1` |
| 5 | `text_resizer` | editing | 2 | 4,000 | 900 | 0.30 | `v1` |
| 6 | `tone_changer` | editing | 1 | 4,000 | 850 | 0.35 | `v1` |
| 7 | `email_writer` | communication | 2 | 2,000 | 400 / 600 / 800 | 0.35 | `v1` |
| 8 | `letter_writer` | communication | 2 | 2,000 | 450 / 700 / 1,000 | 0.30 | `v1` |
| 9 | `reply_generator` | communication | 1 | 4,000 | 200 / 320 / 450 | 0.35 | `v1` |
| 10 | `professional_message` | communication | 1 | 2,000 | 220 / 350 / 500 | 0.30 | `v1` |
| 11 | `caption_generator` | marketing | 1 | 2,000 | 260 / 400 / 550 | 0.60 | `v1` |
| 12 | `hashtag_generator` | marketing | 1 | 2,000 | 350 | 0.45 | `v1` |
| 13 | `product_description` | marketing | 2 | 300 | 450 / 650 / 850 | 0.40 | `v1` |
| 14 | `ad_copy` | marketing | 2 | 2,000 | 350 / 500 / 650 | 0.55 | `v1` |
| 15 | `blog_outline` | marketing | 2 | 300 | 550 / 750 / 950 | 0.45 | `v1` |
| 16 | `youtube_metadata` | marketing | 2 | 300 | 480 / 680 / 850 | 0.50 | `v1` |
| 17 | `translator` | creative | 2 | 4,000 | `min(900, max(250, 2*input/3 + 180))` | 0.15 | `v1` |
| 18 | `story_script` | creative | 3 | 2,000 | 750 / 1,400 / 2,048 | 0.70 | `v1` |
| 19 | `speech_presentation` | creative | 3 | 2,000 | 650 / 1,200 / 1,800 | 0.50 | `v1` |
| 20 | `bio_generator` | creative | 1 | 2,000 | 400 | 0.55 | `v1` |

> **Global cap:** Every tool budget is clamped to `settings.ai_writing_max_output_tokens` via `effective_max_output_tokens(...)`.

## 2. Credit Lifecycle & Refund Safety

1. **Eligibility:** JWT auth, `feature.availability == "available"`, `enforce_access()` premium check (`403 PREMIUM_REQUIRED`), input/language validation (`400`/`422`), and optimistic `expected_credits` check (`409 PRICE_CHANGED`).
2. **Idempotency:** Deterministic `uuid5(user.id, f"writing:{request_id}")` + HMAC `writing_fingerprint` prevents double billing on retries or concurrent submissions.
3. **Atomic reservation:** `reserve_ai_credits(..., in_transaction=True)` runs inside the same DB transaction as the `AIUsageLog` claim.
4. **Automatic refund:** Any validation error, provider failure, timeout (`30s`), truncation, invalid JSON/schema, or `asyncio.CancelledError` executes `await db.rollback()`, releasing both the usage claim and the reserved credits.
5. **Telemetry:** Content-free structured logs emit `tool_id`, `provider`, `model`, `prompt_version`, `latency_ms`, `input_tokens`, `output_tokens`, `estimated_cost_usd`, `credits_used`, and `status` — never raw prompts or outputs.

## 3. Configurable Cost & Break-Even Formulas

Replace variables with your actual contracted provider invoice rates and fee structure:

- **Estimated API Cost per Request (USD):**
  ```text
  cost_usd = (prompt_tokens / 1_000_000) * input_rate_per_1m
           + (completion_tokens / 1_000_000) * output_rate_per_1m
  ```
- **Current Provider Adapter Estimate:** `OpenAICompatibleProvider` currently records a placeholder estimate (`total_tokens * 0.0000006`) for observability only — **not** actual billing.
- **Net Revenue per Paid Credit Pack:**
  ```text
  net_pack_revenue = gross_pack_price * (1 - payment_fee_pct) - fixed_payment_fee
  ```
- **Break-Even Credits / Month:**
  ```text
  break_even_units = fixed_monthly_infra_usd / (net_revenue_per_credit - avg_api_cost_per_credit)
  ```
  (valid only when `net_revenue_per_credit > avg_api_cost_per_credit`; also account for free daily credit allowances).
