# AI Vision Studio — Cost Optimization & Pricing Architecture (Phase 16.10)

## 1. Current Provider Strategy
- **Default multimodal provider:** Existing Gemini configuration via the OpenAI-compatible gateway (`AI_PROVIDER=openai_compatible`).
- **Local-first deterministic tools (0 credits):**
  - `color_palette_extractor`
  - `product_photo_enhancer`
  - `background_remover`
  - `lighting_fixer`
  - `social_crop_advisor`
- **Disabled generative providers (0 credits, HTTP 501):**
  - `portrait_retoucher`, `style_transfer`, `image_upscaler` (`background_generator`, `photo_restyle`, `generate-image`) explicitly return `IMAGE_PROVIDER_NOT_CONFIGURED` rather than falling back silently to expensive providers.

## 2. Authoritative Server-Side Pricing
All pricing, limits, and entitlement tiers live in `app/modules/ai_vision_studio/pricing.py` and are exposed at `GET /api/v1/ai/vision/pricing`. Flutter clients must not hardcode authoritative prices.

| Tool Category | Typical Mode | Base Credits | Max Dimension | JPEG Quality | Max Output Tokens | Est. Cost USD* |
|---|---|---:|---:|---:|---:|---:|
| Local-only tools | `local_only` | 0 | 512–1600 px | — | 0 | `$0.0000` |
| Caption / Alt Text / Quality | `standard_vision` | 1 | 1024 px | 78–82 | 300–500 | `$0.0007–$0.0009` |
| Scene / Objects / Listing / Brand | `standard_vision` | 2 | 1024 px | 80–82 | 600–800 | `$0.0012–$0.0014` |
| Smart OCR / Handwriting / Translator | `ocr` | 2 | 1600 px | 90–92 | 900–1000 | `$0.0018–$0.0020` |
| Receipt Scanner | `structured_doc` | 2 | 1600 px | 92 | 1000 | `$0.0022` |
| Table Extractor (Premium) | `structured_doc` | 3 | 1600 px | 92 | 1400 | `$0.0028` |
| Image Editing / Generation (disabled) | `image_editing` / `image_generation` | 3–4 | 1024 px | — | 0 | `$0.0300–$0.0400` |

*\*Conservative planning estimates only — not actual billed charges.*

## 3. Configurable Limits & Optimization
- **Single-image default:** `max_input_images=1`, `max_output_count=1`.
- **OCR readability protection:** OCR and receipt endpoints preserve up to `1600 px` with JPEG quality `90–92` (never aggressively compressed).
- **Standard vision optimization:** General analysis/captions use `1024 px` with JPEG quality `78–82`.
- **Resolution multiplier:** `standard` (`1.0×`), `high_ocr` (`1.5×`).
- **Prompt & output bounds:** `max_prompt_chars <= 1200–4000`, `max_output_tokens <= 300–1400`.
- **Per-request cost cap:** `DEFAULT_MAX_COST_USD = $0.0200` for standard multimodal requests; rejected before credit reservation if exceeded.

## 4. Credit Lifecycle & Failure Refunds
Reuses `app/modules/ai/service.py` (`get_or_refresh_credits`, `reserve_ai_credits(..., in_transaction=True)`):
1. Validate image bytes, MIME type, resolution tier, and pricing limits.
2. Check idempotency key (`vision_idempotency_guard`) and circuit breaker (`vision_circuit_breaker`).
3. Reserve credits atomically inside the database transaction (negative wallet balances are prevented at the SQL update level).
4. Execute provider request with bounded timeout (`35s`).
5. Validate structured JSON output against strict Pydantic schema.
6. **Success:** Commit transaction and emit non-sensitive telemetry.
7. **Failure / Timeout / Invalid output:** `db.rollback()` refunds reserved credits atomically, releases the idempotency key so the user can retry safely, and increments the circuit breaker.

## 5. Estimated vs. Actual Cost
- `estimated_cost_usd` in `VisionToolPricing`, `VisionPricingQuote`, and `VisionTelemetryEvent` is a conservative **estimate** derived from static assumptions and token budgets.
- `actual_billed_cost_usd` is explicitly kept `None` in real-time telemetry and must only be populated during offline reconciliation against provider invoices.

## 6. Privacy-Safe Usage Telemetry
Logged fields: `tool_id`, `provider`, `model`, `request_count`, `input_image_count`, `generation_count`, `prompt_tokens`, `completion_tokens`, `estimated_cost_usd`, `actual_billed_cost_usd`, `credits_charged`, `credits_refunded`, `latency_ms`, `status`, `error_category`.

Never logged: raw images, base64 payloads, OCR contents, private user prompts, API keys, or full provider responses.

## 7. Future Provider Expansion & Multi-Worker Notes
- New providers must plug into `cost_router.py` behind explicit capability checks and cost caps — never silent fallback.
- `VisionCircuitBreaker` and `VisionIdempotencyGuard` are currently process-local (single-worker); replace with Redis before scaling to multiple Render instances.
- Existing production subscription prices are unchanged.
