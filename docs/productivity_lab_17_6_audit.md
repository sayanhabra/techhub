# Phase 17.6 · Productivity Lab source audit

This is a source inspection. No automated tests or provider calls were performed. A mapped workspace is a tool-specific form and result configuration inside the shared Flutter route. It is not an independent screen class or a runtime pass.

## Coverage

The Flutter enum, labels, category, input mapping, response parser, rendering branch and corresponding server contract were inspected for 20 tools. There are five planning, four meeting, four decision and seven execution workflows. All use the same authenticated Dio client and shared provider gateway. The backend has three HTTP routes, one generation service and four category-specific contract maps (planning, meetings, decisions and execution).

| Tool | Input → final API data | Workspace / source coverage | Credits | Token ceiling |
|---|---|---|---:|---:|
| daily_planner | DailyInput → DailyPlan | Time picker, commitments, schedule and daily checklist | 1 | 2000 |
| weekly_planner | WeeklyInput → WeeklyPlan | Seven capacities, seven dated rows, milestones and review | 2 | 2600 |
| goal_planner | GoalInput → GoalPlan | Progress, target, resources, milestones and risk actions | 1 | 2000 |
| project_planner | ProjectInput → ProjectPlan | Solo/team form, work, dependencies, roles and effort | 2 | 2600 |
| task_breakdown | BreakdownInput → BreakdownPlan | Granularity, ordered subtasks, criteria and dependencies | 1 | 2000 |
| meeting_agenda | AgendaInput → Agenda | Duration control, timed agenda and closing | 1 | 1600 |
| meeting_summary | SummaryInput → Summary | Detail, language, notes, findings and actions | 2 | 2500 |
| action_item_extractor | NotesInput → Extraction | Notes, nullable assignments, source excerpts | 1 | 2000 |
| meeting_followup_planner | FollowupInput → Followup | Timeline, suggested reminders and review | 1 | 1800 |
| decision_matrix | MatrixInput → MatrixResult | Score grid and independently calculated means | 2 | 2000 |
| pros_cons_analyzer | OptionsInput → OptionsResult | Option-linked implications and trade-offs | 1 | 2000 |
| swot_analyzer | SwotInput → SwotResult | Four quadrants separating supplied and inferred content | 1 | 2000 |
| root_cause_analyzer | IncidentInput → IncidentResult | Supplied facts, five whys and unconfirmed hypotheses | 2 | 2000 |
| priority_matrix | PriorityInput → PriorityResult | Structured task list, movable quadrants and reorderable ranks | 1 | 1300 |
| time_block_planner | TimeInput → TimeResult | Availability, commitment validation and bounded block editing | 2 | 2300 |
| focus_session_planner | FocusInput → FocusResult | Preferences, deterministic interval allocation and guidance | 1 | 1300 |
| sop_generator | SopInput → SopResult | Process inputs and editable numbered procedure | 2 | 2100 |
| checklist_generator | ChecklistInput → ChecklistResult | Editable groups, required flags and completion markers | 1 | 1800 |
| workflow_optimizer | WorkflowInput → WorkflowResult | Constraints, ordered changes, estimated benefits and manual actions | 2 | 2100 |
| habit_planner | HabitInput → HabitResult | Weekday selector, validated cues, progression, recovery and local log | 1 | 1500 |

## Shared paths and limits

- GET /api/v1/ai/productivity/features exposes prices and availability. GET /recent and POST /generate under the same prefix require authentication. The latter dispatches by tool_id. The request envelope contains a UUID v4 request_id, language, expected_credits and inputs. The response contains tool_id, data, credits_used and remaining_credits.
- Server inputs are capped at the smaller of 6,000 serialized characters and the configured input limit. The response text cap is 12,000 characters. Provider JSON is validated before committing the usage record and debit. Decision, priority and focus contracts add deterministic fields to model output. The credit reservation uses a user-scoped request key. An explicit regeneration is a new charge. Local edits, favorites, history and exports do not invoke generation.
- Flutter uses /ai-productivity-lab/:tool and the shared workspace, Riverpod controller, owner-scoped result store, favorite tool IDs and copy/share/TXT/DOCX paths. User-saved snapshots are distinct from the five most recent backend usage records. No cross-device history, encrypted storage or draft restoration is implemented. The most recent 20 saved entries across tools are retained. Manual Save is required after edits.
- English, Bengali and Hindi resources are generated. Earlier execution strings with damaged encoding were repaired. Light and dark appearance uses Material theme colors. Rendering and native sharing remain unverified.
- Daily and weekly planning checklists are textual. Planning and meeting results generally use input editing and regeneration. Decision and execution results support local edits. A model cannot confirm semantic accuracy, realistic estimates, evidence interpretation or safe personal advice. Check these before relying on outputs. No live quota, deployment, device, billing concurrency or model quality validation was performed.
