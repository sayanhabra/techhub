# Productivity Lab · Phase 17.9 prompt and cost matrix

Source audit only. These are starting ceilings, with no live provider measurements or automated test results. The prior combined output budget for one invocation per tool was 39,500 tokens. The current combined ceiling is 26,000, a 34.2% reduction in allowed output. Prompt tokens and provider costs are separate.

## Per-tool contracts

The input column caps compact serialized JSON characters, including names and punctuation. The effective cap is the smaller of that value and the configured global limit. Credits are the server quote per successful generation. The response column names the model contract, followed by the delivered model when the server enriches the response. Each linked section gives the exact tool instruction and top-level fields. Nested bounds live in the strict Pydantic types.

| Tool and prompt | Input schema | Provider → delivered | Input chars | Output tokens | Credits | Constraints and safeguards |
|---|---|---|---:|---:|---:|---|
| [daily_planner](#daily_planner) | DailyInput | DailyPlan | 4,200 | 1,200 | 1 | 16 nonempty task lines, 12 busy intervals, date ±366 days. Positive ordered work blocks, no overlap, enough free minutes for breaks. |
| [weekly_planner](#weekly_planner) | WeeklyInput | WeeklyPlan | 4,300 | 1,650 | 2 | Week start ±366 days. Exactly seven consecutive days, daily allocation within 0–24 hours and no priorities on a zero-minute day. |
| [goal_planner](#goal_planner) | GoalInput | GoalPlan | 4,800 | 1,200 | 1 | Goal, progress and resources up to 2,500 each. Target today through +1,826 days. Relative actions and risk mitigations need human review. |
| [project_planner](#project_planner) | ProjectInput | ProjectPlan | 5,600 | 2,200 | 2 | Name 240, objective and scope 2,500 each, team 1–50, deadline through +730 days. At most eight assignments with earlier unique dependencies and ordered effort bounds. |
| [task_breakdown](#task_breakdown) | BreakdownInput | BreakdownPlan | 3,500 | 800 | 1 | Description 2,500, stack 800, optional deadline through +366 days. At most six subtasks with acceptance criteria and valid backward references. |
| [meeting_agenda](#meeting_agenda) | AgendaInput | Agenda | 4,800 | 1,200 | 1 | 5–480 minutes. At most six topics and one closing block. Check combined minutes against duration. |
| [meeting_summary](#meeting_summary) | SummaryInput | Summary | 6,000 | 1,800 | 2 | Notes 5,600 and title 240. Discussion and decisions need exact excerpts. Up to 15 actions, missing owners and due dates are null. |
| [action_item_extractor](#action_item_extractor) | NotesInput | Extraction | 5,700 | 1,500 | 1 | Notes 5,600. Allow zero to 15 actions, require verbatim evidence, validate owner and due substrings. Unknown priority is an enum. |
| [meeting_followup_planner](#meeting_followup_planner) | FollowupInput | Followup | 5,000 | 1,250 | 1 | Summary and optional sections 2,500 each. Optional deadline through +366 days. Up to 12 proposed steps. An owner requires matching evidence. |
| [decision_matrix](#decision_matrix) | MatrixInput | MatrixAdvice → MatrixResult | 4,200 | 1,050 | 2 | 2–6 distinct alternatives, 1–8 distinct criteria. Weights 1–100, scores 0–10 or null. Server computes weighted means for complete rows only. |
| [pros_cons_analyzer](#pros_cons_analyzer) | OptionsInput | OptionsAdvice → OptionsResult | 4,800 | 1,350 | 1 | 2–6 distinct options, constraints 900. Require one pro, con, short-term and long-term assessment per option. Preserve supplied labels. |
| [swot_analyzer](#swot_analyzer) | SwotInput | SwotAdvice → SwotResult | 5,400 | 1,600 | 1 | Subject 2,500. Optional context and each quadrant 900. Keep user notes separate from at most three inferred items per quadrant. |
| [root_cause_analyzer](#root_cause_analyzer) | IncidentInput | IncidentAdvice → IncidentResult | 5,200 | 1,400 | 2 | Problem, symptoms and facts 2,500 each. Timeline and factors 900 each. Exactly five whys. Original facts attached separately. |
| [priority_matrix](#priority_matrix) | PriorityInput | PriorityAdvice → PriorityResult | 5,300 | 450 | 1 | 1–16 tasks of 240 characters each. Quadrants and ranking must independently cover every task exactly once. |
| [time_block_planner](#time_block_planner) | TimeInput | TimeResult | 4,200 | 1,200 | 2 | 16 nonempty task lines, 12 busy windows, up to 24 output blocks. Require a focus block, exact pause total and ordered, positive, nonoverlapping intervals. |
| [focus_session_planner](#focus_session_planner) | FocusInput | FocusAdvice → FocusResult | 2,800 | 650 | 1 | 5–480 total minutes, 5–180 focus, 0–60 rest. Server constructs intervals, limiting the final interval to remaining time. |
| [sop_generator](#sop_generator) | SopInput | SopResult | 5,500 | 1,800 | 2 | Process and role 240 each, notes 2,500. Up to 12 ordered steps. Policy and exception claims still need review. |
| [checklist_generator](#checklist_generator) | ChecklistInput | ChecklistResult | 3,600 | 800 | 1 | Checklist type 240, context 800. 1–4 categories, at most 10 items per group and 12 overall. Strict required flags. |
| [workflow_optimizer](#workflow_optimizer) | WorkflowInput | WorkflowResult | 5,800 | 1,700 | 2 | Workflow, dependencies, resources, bottlenecks and outcome 2,500 each. Limits 800. Separate estimates, assumptions and manual steps. |
| [habit_planner](#habit_planner) | HabitInput | HabitResult | 4,700 | 1,200 | 1 | 1–7 distinct ISO weekdays. Exactly one slot per selected day within 1–720 available minutes. Progression 2–8 weeks and at most eight habit checks. |

## Shared behavior

- The existing gateway uses the configured server model. The local configuration inspected selected Gemini Flash Lite through the OpenAI-compatible adapter. The registry never selects a fallback. Flutter consumes the same tool IDs, prices and response models, with three extra limit fields in the catalog.
- Inputs are untrusted JSON. Each instruction is paired with category guidance, input bounds, a strict output schema and the selected English, Bengali or Hindi language. User text is separate from system instructions. Use plain text and preserve keys, enum codes, names and verbatim evidence. Do not invent dates, owners, facts or commitments. Label estimates and uncertainty. No autonomous actions.
- Character counts apply to Unicode code points. Task line limits count nonempty lines, not semantic tasks embedded within prose. Deadlines cannot precede the UTC reference date. Daily and weekly limits apply to the anchor date. The server validates before requesting a credit reservation. Pydantic rejects unexpected fields, coercion and invalid nulls. Missing meeting owners and deadlines require explicit JSON null keys. Evidence containment does not establish meaning or prove assignment.
- One request permits one provider call and zero automatic repairs or retries. The gateway HTTP timeout is 25 seconds and the service timeout is 30 seconds. Reject provider truncation, unexpected stop reasons, reported completion counts above the cap, duplicate keys, malformed JSON, extra prose, invalid contracts and invalid cross-field relationships. The service response limit is 12,000 characters. The shared gateway can mark longer text truncated at its configured character threshold first.
- Authenticated requests use the established owner and request UUID claim. The existing transaction commits the usage record and credit deduction only after validation. A duplicate committed claim is rejected. On failure before commit the reservation rolls back. A commit failure with uncertain outcome is recorded as unknown. Upstream work can cost money even when no app credit is charged.
- Existing AIUsageLog rows retain successful usage metadata. The operational productivity_generation event adds token counts when supplied, gateway estimate, model, tool, prompt version, attempt count, retry count, outcome and settlement. Validation, auth and rate-limit rejections before the service do not produce this event. No prompt, response, transcript or API key is included. The shared gateway applies a generic flat per-token heuristic to total_tokens. Missing usage can leave a zero ledger estimate and an unknown event estimate. This is not model-specific billing.
- Review real completion lengths by tool and language before adjusting limits. Track incomplete responses, schema failures, estimated cost and settlement outcomes. Human review remains necessary for unsupported claims, semantic completeness, translation quality and whether suggested estimates are realistic. No automatic escalation to a more expensive model is configured.

## Tool instructions

### daily_planner

Build a realistic daily schedule in HH:MM local time. Exclude busy intervals and reserve requested break_minutes in gaps. Never overlap. Warn about deferred tasks. Include actionable breaks. Use at most 12 work blocks. If a task cannot fit, name it in warnings.

- **Required input** `start`, `end`, `date`, `tasks`, `preferences`
- **Optional input** `break_minutes`, `busy`, `constraints`
- **Required provider output** `schedule`, `priorities`, `breaks`, `warnings`, `checklist`

### weekly_planner

Plan seven consecutive days from week. hours is net availability in date order. Respect commitments and rest days. Zero hours means zero minutes and empty priorities. Flag overload. Use ISO dates and at most three priorities per active day. Make review items observable.

- **Required input** `week`, `goals`, `hours`
- **Optional input** `commitments`, `constraints`
- **Required provider output** `days`, `milestones`, `review`, `warnings`

### goal_planner

State a realistic goal. Supply weekly or monthly actions through target, measurable metrics, paired risks and mitigations and one concrete first action. Avoid guarantees. Use proposed relative week or month ranges from now, with no invented calendar deadlines.

- **Required input** `goal`, `target`, `progress`, `resources`
- **Optional input** `constraints`
- **Required provider output** `statement`, `milestones`, `actions`, `metrics`, `mitigation`, `next_action`

### project_planner

Plan feasible phases through deadline. Assign roles for actual team size. One person owns all solo work. Provide ordered work, dependencies, effort ranges and risks within constraints. Use up to eight assignments. A dependency is a 1-based earlier work index. Label effort as an estimate.

- **Required input** `name`, `objective`, `scope`, `team`, `deadline`, `resources`
- **Optional input** `budget`, `constraints`
- **Required provider output** `phases`, `work`, `milestones`, `roles`, `risks`, `deliverables`

### task_breakdown

Break down the parent task at requested granularity with acceptance criteria and definition of done. Do not assume repository structure, files or completed work. Use 2 to 6 concise steps where feasible. Give one acceptance check per step. Dependencies are 1-based earlier indices. Effort is estimated.

- **Required input** `description`, `granularity`
- **Optional input** `stack`, `deadline`
- **Required provider output** `parent`, `subtasks`, `done`

### meeting_agenda

Create a proposed meeting agenda. Allocate whole minutes to each agenda item and separate closing actions. Their combined total must fit duration. Include discussion topics, preparation and expected decisions, never decisions already made. Use up to six agenda topics and one closing block. When no decision is proposed use an empty expected_decisions list.

- **Required input** `objective`, `participants`, `duration`, `topics`, `outcomes`
- **Optional input** None
- **Required provider output** `meeting_title`, `agenda`, `discussion`, `preparation`, `expected_decisions`, `closing`

### meeting_summary

Summarize only the supplied notes at the requested detail. No inferred attendees, commitments, dates, decisions or assignments. Distinguish discussion from final decisions. Include only supported unresolved questions and next topics. Use short exact evidence for discussion, decisions and each action. Prioritize decisions and actions over background.

- **Required input** `notes`, `detail`
- **Optional input** `meeting_title`, `meeting_date`
- **Required provider output** `action_items`, `executive`, `discussion`, `decisions`, `questions`, `next_topics`

### action_item_extractor

Extract only actual tasks explicitly raised in the text. Include only stated dependencies. Use unknown priority unless explicitly indicated. Return an empty action_items array if no tasks are stated. Keep evidence to the shortest exact span establishing the task and any owner or deadline. Never turn a question into an assignment.

- **Required input** `notes`
- **Optional input** None
- **Required provider output** `action_items`

### meeting_followup_planner

Propose a follow-up timeline with relative timing within any deadline. Use only explicitly assigned owners supported by evidence, otherwise null. Suggest reminders and review checkpoints. Distinguish open decisions. Never contact anyone, send messages or schedule events. Use null evidence for an unsupported suggested step and null owner. Keep pending decisions distinct from commitments.

- **Required input** `summary`
- **Optional input** `decisions`, `questions`, `actions`, `deadline`
- **Required provider output** `timeline`, `reminders`, `pending_decisions`, `checkpoints`

### decision_matrix

Compare alternatives under the supplied criteria. Return one advantage and one risk per alternative in input order. State assumptions. Never generate scores, weights, totals, numeric rankings or a winner. Suggest how to verify the decision. Identify missing evidence for the most important criterion. Leave all arithmetic to the caller.

- **Required input** `alternatives`, `objective`, `criteria`
- **Optional input** `weights`, `scores`
- **Required provider output** `advantages`, `risks`, `assumptions`, `next_action`

- **Server additions** `alternatives`, `criteria`, `weights`, `scores`, `totals`

### pros_cons_analyzer

Assess each option against priorities and constraints. For pros, cons, short_term and long_term return exactly one concise entry per alternative in input order. Describe possible implications, not certain outcomes. Separate near-term costs from longer-term effects. Record missing information explicitly.

- **Required input** `alternatives`, `situation`, `priorities`
- **Optional input** `constraints`
- **Required provider output** `pros`, `cons`, `short_term`, `long_term`, `tradeoffs`, `missing`, `next_action`

- **Server additions** `alternatives`

### swot_analyzer

Analyze internal strengths and weaknesses and external opportunities and threats. Return only inferred hypotheses in each quadrant, not repetitions of supplied notes. Use empty lists if unsupported. Never claim current market facts or research. Link strategic actions to assumptions. Limit each quadrant to three concise hypotheses. Propose a concrete validation step.

- **Required input** `subject`
- **Optional input** `strengths`, `weaknesses`, `opportunities`, `threats`, `market`
- **Required provider output** `strengths`, `weaknesses`, `opportunities`, `threats`, `strategy`, `assumptions`

- **Server additions** `supplied`

### root_cause_analyzer

Restate the problem. Provide exactly five sequential why questions, each with a possible explanation or an explicit unknown. Treat all causes as hypotheses. Do not invent evidence or claim confirmation. Suggest evidence to gather and distinguish corrective and preventive actions. For each hypothetical cause identify a check that could disprove it.

- **Required input** `problem`, `symptoms`, `facts`
- **Optional input** `incident`, `factors`
- **Required provider output** `statement`, `whys`, `hypotheses`, `gaps`, `corrective`, `preventive`

- **Server additions** `facts`

### priority_matrix

Classify 1-based task indices using deadlines, importance and effort. do_now is urgent and important; schedule important but not urgent; delegate urgent but lower value; defer means postpone or consider dropping. Include each index exactly once across quadrants. Return all indices again in ranked next-action order. Return integer IDs only. A missing deadline alone does not establish urgency.

- **Required input** `tasks`
- **Optional input** None
- **Required provider output** `do_now`, `schedule`, `delegate`, `defer`, `ranked`

- **Server additions** `tasks`

### time_block_planner

Plan ordered nonoverlapping same-day HH:MM blocks inside start and end. Never schedule over busy commitments. Include at least one focus_block aligned with energy. Allocate exactly break_minutes total pause minutes (default zero). Recommend how to handle overflow. Use concise labels. Prefer at most twelve concise blocks. Name tasks that cannot fit in overflow.

- **Required input** `start`, `end`, `tasks`, `energy`
- **Optional input** `break_minutes`, `busy`
- **Required provider output** `blocks`, `overflow`

### focus_session_planner

Give a practical preparation checklist, distraction management suggestions and observable completion criteria for this task. Timing is calculated separately. Do not prescribe times or claim medical or mental health benefits. Use at most three items per list. Do not emit interval or duration fields.

- **Required input** `task`, `duration`, `focus_minutes`, `rest_minutes`
- **Optional input** None
- **Required provider output** `preparation`, `distractions`, `completion`

- **Server additions** `intervals`, `duration`

### sop_generator

Draft an SOP from the process notes and resources. State the responsible role, operational scope and ordered steps without numbering. Include quality checks and exception handling. Never invent organization policies, approvals or regulations. Flag unknown requirements for verification. Use observable step outcomes. Identify stop conditions and where a human must verify an exception.

- **Required input** `process`, `objective`, `role`, `resources`, `notes`
- **Optional input** None
- **Required provider output** `purpose`, `scope`, `prerequisites`, `procedure`, `quality`, `exceptions`, `completion`

### checklist_generator

Create a concise categorized checklist matching the requested detail and type. Mark each item required or optional. Give verifiable completion criteria. Do not claim the work is done or invent policies. Use 1 to 4 groups with at most 12 items in total. Keep each item short and independently checkable.

- **Required input** `objective`, `checklist_type`, `detail`
- **Optional input** `context`
- **Required provider output** `groups`, `completion`

### workflow_optimizer

Review the existing workflow, resources, bottlenecks and constraints. Preserve dependencies and safeguards. Flag possible redundancies only when supported. Give ordered optimized steps, ordered rollout steps, risks, assumptions and manual next actions. Benefits are uncertain estimates; avoid invented numbers. Do not claim to integrate, execute or automate anything. Suggest manual steps only. Use at most five optimized steps and five rollout steps. Label benefits as estimates and explain the assumptions.

- **Required input** `workflow`, `dependencies`, `resources`, `bottlenecks`, `outcome`
- **Optional input** `limits`
- **Required provider output** `overview`, `obstacles`, `redundant`, `optimized`, `implementation`, `estimates`, `risks`, `assumptions`, `manual_actions`

### habit_planner

Design a gentle habit starting with one small action. Provide one schedule slot per supplied ISO weekday (Monday=1) within available_minutes per day. Include a routine cue, flexible weekly progression (one entry per week), suggested manual reminders, a simple checklist, review checkpoints and missed-day recovery. No streak pressure, guilt, catch-up quotas, guaranteed results, medical claims or actual notifications. Use short, supportive phrasing. Prefer two to four weeks of optional progression. Never invent a clock time or start date.

- **Required input** `objective`, `days`, `available_minutes`, `preferred`, `routine`
- **Optional input** `constraints`
- **Required provider output** `starting_action`, `habit_schedule`, `progression`, `reminders`, `habit_checks`, `checkpoints`, `recovery`
