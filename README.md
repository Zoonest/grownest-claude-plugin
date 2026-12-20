# Grownest for Claude

Run Grownest from Claude: call leads with AI voice agents, send WhatsApp messages and campaigns, start outreach for a CRM list or a Google Sheet, book demos, and read how calls, chats and campaigns went.

This repository has two parts:

- **The Grownest connector** (MCP server `https://app.grownesthq.com/api/mcp`): the tools Claude uses. You sign in with your Grownest account, and Claude acts with your role and permissions.
- **The Grownest skill**: tells Claude how to use those tools well. For example, it shows you a preview before anyone is contacted, uses a campaign for lists, and writes results back to your CRM.

## Claude Code

```
/plugin marketplace add Zoonest/grownest-claude-plugin
/plugin install grownest@grownest
```

Then run `/mcp`, choose **grownest** and sign in to Grownest. The plugin adds both the connector and the skill.

## claude.ai and Claude Desktop

1. **Connector:** Settings → Connectors → Add custom connector. Name it `Grownest` with the URL `https://app.grownesthq.com/api/mcp`, then Connect and sign in.
2. **Skill:** download `grownest-skill.zip` from this repository's Releases, or build it with `./scripts/build-skill-zip.sh`. Then go to Settings → Capabilities → Skills → Upload skill.
   On Team and Enterprise plans, an owner can add the skill for the whole organization.

## Try it

- "How did yesterday's calls go?"
- "Call the HubSpot contacts in the 'Demo requested' stage with our Sales agent, then log the outcomes back in HubSpot."
- "Send our diwali_offer template to the people in this sheet tomorrow at 9 AM: <Google Sheets link>"
- "Book a demo for Priya on Friday 11:00 and put it in my Google Calendar."
- "Which Asana-linked tasks were completed this week?"

Before Grownest calls or messages anyone, or spends credits, Claude shows you a preview and waits for your approval.

## Notes

- Google Sheets must be shared as "Anyone with the link" (Viewer). A sheet can have up to 2,000 rows at a time.
- Grownest tools that your role can't use don't appear.
- When Grownest adds new tools, disconnect and reconnect the connector to see them.
