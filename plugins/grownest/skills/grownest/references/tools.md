# Grownest tools

**Preview** = runs in two steps (preview, then the user approves). Tools a user's role can't use are not listed for them.

## Overview
| Tool | What it does |
|---|---|
| `get_dashboard` | Today and recent totals: calls, WhatsApp, leads, campaigns, tasks |
| `get_credit_balance` | Usable credits, plan, usage by feature |

## Leads
| Tool | What it does |
|---|---|
| `search_leads` | Find leads by text, stage, tag, source |
| `get_lead` | One lead: fields, activity, AI brief |
| `create_lead` | Add a lead (E.164 phone; optional `external_id` = CRM id) |
| `update_lead` | Stage, tags, custom fields, name, email, language |
| `add_lead_note` | Note on the lead's timeline |
| `import_contacts` | **Preview.** Contacts (≤200) or a Google Sheet (≤2,000 rows) → leads; matched by CRM id, then phone |

## Calls and outreach
| Tool | What it does |
|---|---|
| `call_lead` | **Preview.** AI call to one lead, or to a `contact` (matched or created) |
| `book_demo` | **Preview.** Record a demo booking as the voice agent would; optional `calendar_event` |
| `start_outreach_for_contacts` | **Preview.** Contacts or a sheet → leads → a voice or WhatsApp campaign, launched |
| `get_outreach_results` | Per-contact results of a campaign, or the latest call of given leads, keyed by CRM id and phone |
| `list_calls` | Call logs with filters and totals |
| `get_call` | One call: outcome, AI summary, transcript, timeline |

## WhatsApp
| Tool | What it does |
|---|---|
| `list_wa_numbers` | The organization's WhatsApp numbers |
| `list_templates` | Templates per number (approved; `include_pending` for the rest) |
| `create_whatsapp_template` | Create a template and submit it to Meta |
| `send_whatsapp_message` | **Preview.** One message: free text (24-hour window) or a template |
| `list_conversations` | Inbox chats |
| `get_conversation` | Messages of one chat |
| `create_wa_campaign` | **Preview.** Template to leads (ids or tags), now as a draft or at `send_at` |
| `schedule_wa_campaign` | **Preview.** Set or move a campaign's send time |
| `unschedule_wa_campaign` | Cancel a scheduled send (back to draft) |
| `list_wa_campaigns` | WhatsApp campaigns with delivery counts |
| `launch_wa_campaign` | **Preview.** Send a draft or scheduled campaign now |
| `pause_wa_campaign` / `resume_wa_campaign` | Pause a sending campaign / resume it (**Preview**) |

## Voice campaigns and journeys
| Tool | What it does |
|---|---|
| `list_campaigns` / `get_campaign` | Voice campaigns and their stats |
| `launch_campaign` | **Preview.** Start a voice campaign |
| `pause_campaign` | Pause a live voice campaign |
| `list_journeys` / `get_journey_stats` | Multi-step journeys and per-step counts |
| `activate_journey` | **Preview.** Publish a journey |
| `pause_journey` | Pause a journey |
| `enrol_lead_in_journey` | **Preview.** Put a lead (or a `contact`) into a journey now |

## Tasks
| Tool | What it does |
|---|---|
| `list_tasks` | Tasks by view (needs me, overdue, today…) |
| `create_task` | New task; `external {system, id, url}` links it to Asana / Linear / Jira… |
| `update_task` | Complete, reassign, reschedule |
| `list_task_updates` | Tasks changed since a time, with their external links |

## Agents and knowledge base
| Tool | What it does |
|---|---|
| `list_agents` / `get_agent` | Voice agents, instructions, draft and eval status |
| `search_knowledge_base` | Search the organization's knowledge base |
| `update_agent_draft` | Edit draft instructions (live agent unchanged) |
| `list_eval_cases` / `approve_eval_cases` | Test cases for an agent |
| `generate_eval_cases` | **Preview.** AI-generated test cases |
| `run_agent_evals` | **Preview.** Simulated calls, 1 credit per case |
| `get_eval_run` | Score, regressions, failing turn, suggested fix |
| `publish_agent_draft` | **Preview.** Draft → live, when the eval gate passes |

## Signals and funnels
| Tool | What it does |
|---|---|
| `get_signal_stats` | Outcomes and signals across calls and chats |
| `get_priority_leads` | Leads to follow up first |
| `list_signal_interactions` | Analysed calls and chats, filterable |
| `get_signal_digest` | Weekly AI digest |
| `list_themes` | Recurring objections, questions, issues |
| `list_kb_gaps` | Questions the knowledge base can't answer |
| `get_languages` | Languages leads speak |
| `get_outreach_effectiveness` | Which outreach moves leads forward |
| `list_coach_suggestions` | Suggested instruction changes |
| `ask_conversations` | **Preview.** Free-form question over conversations, 2 credits |
| `list_saved_funnels` / `run_funnel` | Engagement funnels |
| `get_lead_funnel` / `get_lead_kpis` | Lead stage funnel and KPI cards |

## Flows (journeys and bot flows)
Build automation from chat. New journeys and bot flows are always drafts and come back with the validation that going live applies (errors block it).

| Tool | What it does |
|---|---|
| `whoami` | Signed-in user, organization, role, permissions, plan features, active journeys out of the maximum |
| `describe_flow_schema` | Journey node types (category, branches, config fields) and bot flow steps (handles, default data, plan); `part` = `journey` or `bot_flow` |
| `get_journey` | One journey's design (`dag`), status, version, unpublished changes |
| `create_journey` | Draft journey from a DAG; missing category, label, position and branch handles are filled in |
| `update_journey` | Change name, description, category or the whole design (an active journey changes on the next `activate_journey`) |
| `list_bot_flows` / `get_bot_flow` | WhatsApp bot flows: trigger, status, counts; one flow's draft graph |
| `create_bot_flow` | Draft bot flow from steps (`nodes`, `edges`), trigger and settings |
| `update_bot_flow` | Change a draft; `nodes` and `edges` go together |
| `publish_bot_flow` | **Preview.** Draft → live; blocked while it has errors; submitted for approval when the org reviews bot flows |
| `simulate_bot_flow` | Dry run: trigger message, starting variables and replies; what the bot would send at each turn |
| `get_bot_flow_stats` | Sessions started, completed, failed; per step reached, errors, waiting now |
| `pause_bot_flow` | Stop a live bot flow starting new conversations (keywords, journeys); people already in it can finish; `publish_bot_flow` makes it live again |
| `send_bot_flow_test` | **Preview.** Run the draft for real on one WhatsApp number (your own phone), without publishing; message the business number from that phone first (WhatsApp 24-hour rule) |
| `create_agent` | New AI voice agent from a type (sales, support, reception, followup, enquiry, custom) with your instructions |
| `ensure_custom_fields` | Create the lead custom fields that are missing; existing keys are left alone |
| `set_org_secret` | Owners and admins. Save an API key for bot API steps (`{{secret.NAME}}`); the value is never shown or logged |
| `create_inbound_webhook` | Owners and admins. URL other systems POST to, creating or updating leads via `field_map` |
