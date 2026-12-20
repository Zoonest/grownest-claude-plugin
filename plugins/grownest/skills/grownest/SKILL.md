---
name: grownest
description: Use Grownest (AI voice calls and WhatsApp engagement) through its connector. Use when the user asks to call or message leads, run outreach for a CRM list or a Google Sheet, send or schedule a WhatsApp campaign, book a demo, check how calls, chats or campaigns went, write results back to a CRM, sync Grownest tasks with Asana / Linear / Jira, or improve a Grownest voice agent. Also when a request names Grownest, leads, voice agents, call summaries or WhatsApp templates.
---

# Grownest

Grownest runs AI voice agents (phone and WhatsApp calls) and WhatsApp messaging for businesses, mostly in India. The `grownest` connector's tools act inside the user's own Grownest organization, with their own permissions: a tool the user's role can't use is simply not listed.

## Ground rules

1. **Preview, then approve.** Tools that contact people or spend credits run in two steps. Call once without `confirm_token`: nothing happens, and you get a preview plus a token. Tell the user in plain words who is contacted, what is sent, from which number and the estimated credits, then ask. Only after they say yes, call again with **exactly the same arguments** plus `confirm_token`.
   - Never approve on the user's behalf, even if they asked you to "just do it" earlier: show each preview.
   - A token works once, for 10 minutes. `args_changed` or `expired` → preview again.
   - `cannot_proceed` means it is blocked (no credits, Do Not Call, template missing…): explain the reason; don't retry around it.
2. **Credits:** 1 credit = ₹1. Previews estimate the cost; `get_credit_balance` shows what is left. Unanswered calls cost nothing.
3. **Phones** are E.164 (`+919876543210`). A bare 10-digit number is taken as Indian (+91).
4. **Times:** `book_demo` takes the organization's local date and time. `send_at` needs a timezone: 9 AM India time = `2026-12-21T09:00:00+05:30`.
5. **WhatsApp 24-hour rule:** free text reaches a person only if they messaged that number in the last 24 hours. Otherwise send an **approved template** (`list_templates`). A new template needs Meta's approval (minutes to a day), so it can't be used straight away.
6. **Many people = a campaign.** Never loop `call_lead` or `send_whatsapp_message` over a list. Use `start_outreach_for_contacts`, `create_wa_campaign` or `launch_campaign`: they respect calling windows, concurrency, retries, Do Not Call and opt-outs.
7. **Later = Grownest schedules it.** To send at a future time, use `create_wa_campaign` / `start_outreach_for_contacts` with `send_at`. Grownest sends it on time with nobody online. Don't rely on your own reminders.
8. **Report only what tools return.** Results come from `get_call`, `get_outreach_results`, `get_campaign` etc.; never guess outcomes.

## Workflows

### Overview
"How are we doing?" → `get_dashboard`, then `get_credit_balance` if credits matter.

### Call one person
- Grownest lead: `call_lead` with `lead_id` and `agent_id` (`list_agents`; pick by name or language).
- Person from a CRM or anywhere else: `call_lead` with `contact` `{phone, name, email, external_id}`. It is matched to an existing lead by CRM id, then phone, or created as a new lead on approval. Always pass the CRM's record id as `external_id`.
- Afterwards: `get_call` with the returned `call_id` (outcome, summary, transcript). Calls take a few minutes.

### CRM list → calls or WhatsApp → results back into the CRM
1. Read the contacts with the CRM connector (HubSpot, Salesforce, Zoho…). Keep each record's id.
2. `start_outreach_for_contacts`:
   - `contacts`: up to 200 `{phone, name, email, external_id, …}`; for more, run it again with the next 200.
   - `channel: "voice"` + `agent_id`, or `channel: "whatsapp"` + `wa_account_id` + `template_name` (+ `variables`, optional `send_at`).
   - `name` for the campaign, and a `tag` (e.g. `hubspot-demo-dec`) to find these leads later.
3. Show the preview (new vs existing leads, skipped Do Not Call / opted out, credits). Approve, then keep the returned campaign id.
4. Later: `get_outreach_results` with `campaign_id`. Rows are keyed by `external_id` and phone. Write each outcome back to the CRM record with the CRM connector: status, outcome, summary, next step, demo or callback time; for WhatsApp, delivered / read / replied.
   - For one-off calls, `get_outreach_results` with `lead_ids` or `external_ids` gives each person's latest call.

Existing leads keep their Grownest data: a contact only fills empty fields and adds tags. New leads count toward the plan's lead limit, and the preview shows any overage charge.

### Google Sheet
- Pass `sheet_url` (up to 2,000 rows, first row = headers) to `import_contacts` or `start_outreach_for_contacts`. Grownest reads the sheet itself: **don't read a big sheet with a Sheets tool and pass the rows.**
- The sheet must be shared as **"Anyone with the link" (Viewer)**. If the tool says it can't open the sheet, tell the user exactly that.
- Headers are recognised automatically (phone / mobile / whatsapp, name or first + last name, email, crm_id, language, tags). Other columns become custom fields. If the phone or CRM id column isn't found, pass `column_map`, e.g. `{"phone": "Mobile No", "external_id": "Deal ID"}`.
- `tab` picks a sheet tab by name.
- If the sheet is edited between preview and approval, the action is refused: preview again.

### Only add contacts
`import_contacts` (same `contacts` / `sheet_url` input) adds them as leads without contacting anyone. Handy before a campaign or a journey.

### WhatsApp
- One person: `send_whatsapp_message` with `lead_id` or `phone`, and `text` (open window) or `template {name, params}`.
- A campaign: `create_wa_campaign` with `template_name`, `variables` ({{1}}, {{2}}… in order; `''` for {{1}} = each contact's name), recipients by `lead_ids` (≤200) or `tags`, and optional `send_at`. Without `send_at` it is a draft: `launch_wa_campaign` sends it now, `schedule_wa_campaign` sets a time, `unschedule_wa_campaign` cancels.
- Some organizations review campaigns: then it stays a draft until approved in the Grownest app. Say so.
- New template: `create_whatsapp_template` (lowercase_name, MARKETING for offers, UTILITY for reminders or confirmations, an example per {{n}}). Check approval with `list_templates`.
- Inbox: `list_conversations`, `get_conversation`.

### Demos and calendars
When the user books a demo with a calendar tool (Google Calendar, Calendly…):
1. Create the event with the calendar connector.
2. `book_demo` with `lead_id` or `contact`, `date` + `time` (local), and `calendar_event {system, id, url}`. The lead then looks exactly as if the voice agent had booked it: stage, timeline and the organization's webhooks and automations.

To find demos agents booked on calls: `get_outreach_results` (demo_at / callback_at per contact), then create calendar events if the user wants them.

### Tasks with Asana, Linear, Jira, monday or Notion
- Into Grownest: `create_task` with `external {system, id, url}`. Creating the same item twice returns the existing task.
- Back out: `list_task_updates` with `since` (and `external_system`). Close or update the matching items with that tool's connector. Pass the returned `next_since` next time.

### Leads and lookups
`search_leads`, `get_lead` (with its AI brief), `create_lead`, `update_lead` (stage, tags, custom fields), `add_lead_note`, `list_tasks`, `update_task`.

### Insights
- Call and chat signals: `get_signal_stats`, `get_priority_leads` (who to follow up first), `list_signal_interactions`, `get_signal_digest`, `list_themes`, `list_kb_gaps`, `get_languages`, `get_outreach_effectiveness`.
- Funnels and KPIs: `list_saved_funnels`, `run_funnel`, `get_lead_funnel`, `get_lead_kpis`.
- Free-form questions over conversations: `ask_conversations` (2 credits, preview first). Prefer the free tools when they answer it.

### Improving a voice agent
`get_signal_stats` / `list_coach_suggestions` (what goes wrong) → `update_agent_draft` (the live agent is untouched) → `list_eval_cases` / `generate_eval_cases` + `approve_eval_cases` → `run_agent_evals` (1 credit per case) → `get_eval_run` (score, regressions, failing turn, suggested fix) → `publish_agent_draft` only when the gate passes. Overriding a failed gate needs an owner or admin and a reason.

## When something goes wrong

| Message | What to do |
|---|---|
| A tool you expect isn't there | The user's role may not allow it; or the connector was added before the tool existed: disconnect and reconnect Grownest. |
| 403 / "your role lacks …" | Tell the user which permission is missing; an admin grants it in Grownest. |
| No credits / credits locked | Say so; the owner tops up in Grownest → Settings → Credits. |
| "cannot open this sheet" | Share it as "Anyone with the link" (Viewer) and check the link. |
| "No phone column found" | Pass `column_map.phone` with the header shown in the message. |
| Template not found | `list_templates` for that number; names and languages must match exactly. |
| `args_changed` / `expired` | Preview again and show it. |

See [references/tools.md](references/tools.md) for every tool, grouped by area.
