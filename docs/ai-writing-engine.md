# Writing Lab generation

The shared provider is resolved through get_ai_provider(settings). Keep keys on
the backend. Phase 15.9 enables all 20 catalog tools by default.
An explicit AI_WRITING_ENABLED_TOOLS list overrides these defaults.
Use `AI_WRITING_ENABLED_TOOLS=[]` to disable all tools. Other tools remain gated.
Production excludes stub generation. Development stub output is a labeled,
zero-credit input preview.

## HTTP contract

GET /api/v1/ai/writing/features returns availability and prices. POST
/api/v1/ai/writing/generate requires bearer authentication and uses the AI
rate limit. The client supplies a fresh UUIDv4 for each deliberate generation.

```json
{
  "tool_id": "content_writer",
  "input_text": "Introduce a community garden.",
  "language": "en",
  "tone": "friendly",
  "length": "short",
  "options": {
    "content_type": "article",
    "audience": "New volunteers",
    "keywords": "community, planting",
    "instructions": "Use short sentences."
  },
  "request_id": "70c7c645-2209-463c-b203-24b4d2aaef52"
}
```

Languages are en, bn and hi. Tones are neutral, professional, friendly and
formal. Lengths are short, medium and long. Content Writer accepts a topic
of up to 1,500 characters in input_text and options as above (300 characters
each). The content_type defaults to article and also accepts paragraph,
introduction, conclusion, product, website, informational and promotional.
Other tools use the shared input limit of 8,000
characters. Serialized user data must also fit AI_MAX_INPUT_CHARS and 16,000
UTF-8 bytes. The shared gateway caps output at 2,048 tokens. Length targets
are prompt guidance. Input bounds are conservative size checks, not tokenizer counts.

Success returns generation_id, tool_id, result, suggestions, provider, model,
is_mock, credits_used, remaining_credits and created_at (UTC). The provider
must return a JSON object containing nonblank result text and a suggestions
array of up to five short strings. Content Writer requires at least one
suggestion and a suggested_title, with optional alternative_title. The body
is returned in result. Unknown output fields are rejected. Each successful
live generation or regeneration costs three credits. Flutter saves one
editable title and body per account in device secure storage on explicit save.

## Translation and creative drafts

These tools use the shared request and return structured fields in creative.
The result field also contains plain text. All four support en, bn and hi.
Each has a separate secure draft slot on the device for each signed-in user.

| ID | Input and options | Live credits |
| --- | --- | --- |
| translator | Up to 4,000 characters. language sets the target. options.source_language accepts auto, en, bn or hi. options.explain accepts the strings true or false. | 2 |
| story_script | Topic, audience, genre and format short_story, video_script, dialogue, educational_script or storytelling | 3 |
| speech_presentation | Topic, optional audience and format motivational, school, office, event or outline | 3 |
| bio_generator | Supplied background, optional audience and format professional, social, freelancer, business or about_me | 1 |

Use input_text for the topic or background (2,000 characters maximum) and
options for format, genre and audience. Tone and length apply to creative
drafts. Translation preserves the source register. The live provider reports
source_language and translated_text with optional alternative_phrasing and
requested explanation. Matching source and target languages are rejected.
If automatic detection finds a match, SAME_LANGUAGE rolls back the reservation.
Detection can be unreliable on short or mixed-language text. Translation is
for reference only and carries no certification or legal authority.

Stories return title and story_or_script. Speeches return title, opening,
main_points and closing. Bios return bio. Numeric checks and common quotation
and credential filters are safeguards, not independent verification. Review
all claims against the supplied material.

## Creator and business drafts

Use the shared generation endpoint with a product name or topic in input_text,
language, request_id and options.audience. Names, topics and each option are
limited to 300 characters. Each successful live generation costs two credits.
The structured response is under marketing, with plain text in result.

* product_description requires category, features and platform in options.
  Supply tone at the top level. Optional specifications are appended directly
  after generation. Results include product_title, short_description,
  detailed_description, key_features and search_keywords. Numeric and phrase
  checks catch common unsupported claims. They cannot establish product facts.
* blog_outline accepts options.style of how_to, educational, list, opinion
  or story. Output includes five distinct titles, introduction_idea,
  heading_outline and faq_suggestions.
* youtube_metadata accepts options.style of tutorial, vlog, review, explainer
  or interview. Output includes five distinct titles, video_description,
  chapters, tags and call_to_action. Chapter names are suggestions without
  timestamps. No ranking, volume or performance data is retrieved.

Future callers can import `presentation/widgets/creator_entry.dart` in the
Writing Lab feature. Invoke `openCreatorBrief(context, ref, brief)` from a user
action with `CreatorBrief.product(topic: name, features: reviewedText)` or
`CreatorBrief.topic(topic: reviewedText, video: true)` (false for a blog).
The entry accepts text only and respects the server catalog. No images or files
are read. The user reviews the fields and explicitly selects Generate.

## Marketing drafts

Use the shared generation endpoint with input_text up to 2,000 characters,
language, request_id and options.platform. The supported platform values are
instagram, facebook, linkedin, youtube and whatsapp. The structured payload
is in marketing. The shared result field contains a plain text version.

* caption_generator costs one credit. Supply a topic, tone, length and
  options.emoji (none, light or expressive). Audience and cta are optional
  options. The variations array contains three distinct captions capped at
  120, 300 or 600 characters each according to the length setting.
* hashtag_generator costs one credit. Supply a topic or caption and
  options.count as a decimal string from 1 to 30. The groups object contains
  topic, niche and audience arrays, using only the first one or two groups
  for smaller counts. Suggestions do not use live trend data.
* ad_copy costs two credits. Supply the product or service, tone and options
  audience, benefit and cta. Fields are headline, primary_copy,
  short_alternative and call_to_action. Numeric checks and phrase filters
  cannot verify claims. Review evidence before publishing.

All three tools support manual copying and one secure local draft per user
and tool. Saved drafts retain individual editable sections. No social login
or posting permissions are needed.

## Communication drafts

Use the shared generation endpoint. Set input_text to the purpose (up to 2,000
characters) or paste the incoming text for a reply (up to 4,000). Set
options.format using the table below. Optional recipient_role and key_points
provide context. Each optional field is limited to 300 characters. Language,
tone, length and request_id follow the shared request contract. The short
reply format takes precedence over the length control.

| ID | Formats | Live credits |
| --- | --- | --- |
| email_writer | professional, job_application, leave_request, follow_up, complaint, customer_support, sales, thank_you | 2 |
| letter_writer | formal, leave, education, office, complaint, request | 2 |
| reply_generator | professional, polite, short, friendly | 1 |
| professional_message | whatsapp, customer, team, meeting, follow_up | 1 |

All four return body mirrored in result. Email and letter responses include
subject. Email can include alternative_subject. For letters, sender,
sender_address, recipient_address and date are optional fields assembled by
the backend after generation. Missing fields use localized placeholders.
Review generated details before sharing. No inbox or sending integration
is used. Each tool has one secure local draft per account, saved explicitly.

## Summary and length requests

Digital Notes opens a copy of its editor text via an explicit action.
Other Flutter modules can call `openSummaryEditor(context, ref, text)` from
a user action. Opening the editor does not send the text to the writing
service. Generate submits the reviewed text. No document path or attachment
is accepted. The dashboard also supports typing and pasting directly.

For `text_summarizer` send up to 7,000 characters subject to the shared
serialized input limits. Use options.format of short, detailed, bullets,
takeaways, executive or student. The length field selects short, medium
or long. One live generation costs one credit. The response includes title,
summary (also in result), key_points and suggested_actions. Empty arrays
are omitted from the display. The service checks numeric tokens against
the source. Users should check facts and context against the original.

For `text_resizer`, options.mode selects expand or shorten. Optional
options.source_type accepts sentence, paragraph, notes or outline for
expansion and article, message, caption or long_paragraph for shortening.
The default sources are paragraph and long_paragraph respectively.
Set tone as desired. The short, medium and long length choices aim for
125%, 150% or 200% of the original character count when expanding and
30%, 50% or 75% when shortening. These are approximate targets subject
to the 4,000-character output cap. Both modes cost two live credits.

Save draft opens a local preview for review and confirmation. Summaries,
resized text and Content Writer have separate device draft slots per account.

## Editing requests

Send the original text in input_text, a fresh request_id and language en, bn
or hi. Except for the resize controls above, omit length and keep tone neutral except for tone_changer. For the
other three tools supply exactly one options key named mode.

| ID | Selection | Live credits |
| --- | --- | --- |
| grammar_corrector | minimal, standard, thorough | 1 |
| text_rewriter | standard, simple, professional, creative, academic, shorter, more_detailed | 2 |
| tone_changer | tone field with professional, friendly, formal, casual, persuasive, empathetic or confident | 1 |
| text_resizer | expand, shorten | 2 |

Editing input and result are limited to 4,000 Unicode code points after
trimming. Expansion requires space below this limit. Live responses must
preserve numeric tokens and respect the requested direction of length change.
The grammar response adds up to ten corrections, each containing original,
corrected and explanation. Readability tips appear in suggestions.

The client keeps the source separate from the editable result. Review both
versions before replacing. Numeric checks cannot establish semantic equivalence.
Changing accounts clears the editing workspace. Manual output edits are local.

## Local history, favorites and drafts (Phase 15.10)

Open the history icon in Writing Lab or visit `/ai-writing-lab/history`.
Signed-in users can search their entries, filter by tool, favorite generations
or input drafts, inspect output and delete entries with confirmation. The
dashboard shows the most recent saved generation. Switching accounts replaces
the library subscription and clears the previous account's search and editor.

Drift schema 6 adds writing_records to techhub_local, indexed by owner and
update time. Its composite key contains the authenticated owner and either the
server generation ID or an independent draft UUID. A null output marks an
unfinished input. The record contains a title, tool, original submitted input,
plain-text output, language, tone, length, options, favorite and timestamps.
Only request content and selected result fields are stored. Authentication
headers, provider credentials and raw HTTP objects are excluded. The app does
not log record contents. The local database uses the app's normal SQLite
storage and does not add per-record encryption. Device security and backups
therefore matter.

Save input draft preserves the current brief without generating. Reopening
restores its settings and saving again updates the same draft. Generate makes
a separate billed request and retains the draft. History entries are snapshots.
Reopening one loads the original inputs for a new request. Subsequent edits
to results can be saved in the existing per-tool secure storage slots, which
are also listed under Drafts. Saving over an existing result requires
confirmation. Those slots are separate from favorite history and input drafts.

Records are device-local. There is no cloud synchronization or server-side
backfill. The app saves successful responses received while the account is
active, including development previews. A lost response, interrupted session
or failed local write may leave no history entry even when billing succeeded.
Storage failure does not retry generation. Signing out hides records. Account
deletion attempts cleanup of both the database and secure drafts on this
device. Deleting a record does not remove a separate draft, exports, clipboard
copies, other devices, backups or the server's content-free billing audit.
Local deletion is not a forensic erasure guarantee.

Export uses the system clipboard, share sheet or file-save picker on explicit
request. TXT is UTF-8. DOCX is a plain WordprocessingML document packaged with
the existing archive library. History exports use the generated text. Input
draft exports include the draft text and options. To export an edited result,
save it and export its entry in Drafts.

PDF uses the shared Phase 14 A4 cover-letter layout and its built-in font.
The writer normalizes common punctuation and disables PDF for unsupported
characters. No reusable Bengali or Hindi shaping/font assets were found.
Rendering for those scripts is unverified. Use TXT or DOCX for that text.

## Accounting and failures

After daily allowance refresh, a user-scoped deterministic UUID derived from
request_id claims the usage log primary key. A single transaction reserves
free then paid credits, validates generation and commits the usage record
and debit together. Failure or cancellation rolls back both. The balance row
can remain locked during the provider call (30-second orchestration timeout).
The audit contains metadata only. Retain audit rows for duplicate protection.

Retry an uncertain submission with the same ID and unchanged payload.
A committed ID returns HTTP 409 even if the payload changes. Lost successful
responses cannot be replayed. Flutter retains the ID in the open workspace
until edits or success. Reopening the workspace creates a new submission.
Validation uses 400/422, authentication 401, unavailable tools 403, quota
or rate limits 429 and provider failures 502. Provider-side charges after
an interrupted call are outside the local credit transaction.

The system prompt uses trusted registry instructions and validated selections.
Source text and free-form options stay in a separate JSON user message.
Prompt separation reduces injection risk but cannot guarantee model compliance.
Render output as untrusted plain text. Review each tool's prompt, options and
price before adding its catalog ID to the allowlist.
