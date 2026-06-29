# Weekly Update

Generate a structured weekly update by gathering data from multiple Stripe internal sources, synthesizing it, and outputting both markdown and a Google Doc.

## Setup

Before first use, ensure `config.yaml` exists in this skill's directory. If it doesn't, copy `config.example.yaml` and fill in your details:

```bash
cp config.example.yaml config.yaml
# Edit config.yaml with your information
```

## Configuration Loading

**First:** Read `config.yaml` from this skill's base directory. Extract these values for use throughout:

- `{USERNAME}` — Stripe LDAP username
- `{TEAM_SLUG}` — team slug in Home
- `{MANAGER}` — manager's LDAP username
- `{JIRA_PROJECTS}` — list of Jira project keys
- `{COMPASS_PROJECTS}` — list of Compass project slugs
- `{SEARCH_TERMS}` — keywords for Drive/shipped email searches
- `{ONE_ON_ONE_PATTERNS}` — patterns to identify 1:1 docs
- `{DOCS_TO_DEEP_READ}` — number of docs to read in full (default: 5)

If `config.yaml` is missing, tell the user to create it from `config.example.yaml` and stop.

## Data Gathering

Run ALL of these queries in parallel to collect the raw material. Calculate `{7_DAYS_AGO_ISO}` from today's date (format: `YYYY-MM-DDT00:00:00`).

### 1. Jira Activity

Run both queries — one for personal activity, one for team project activity:

```
JQL: (assignee = {USERNAME} OR reporter = {USERNAME}) AND updated >= -7d ORDER BY updated DESC
```

```
JQL: project in ({JIRA_PROJECTS joined by comma}) AND updated >= -7d ORDER BY updated DESC
```

For each ticket, note: key, summary, status, and comments from the last 7 days. Flag tickets with repeated jirabot staleness pings — those need attention.

### 2. Google Drive Activity

Run two searches to capture both team-specific and broader work:

**Team-focused (one search per search term):**
```
query: "{SEARCH_TERM}"
filter_query: "'me' in writers AND modifiedTime > '{7_DAYS_AGO_ISO}'"
limit: 20
```

**All recent docs:**
```
query: ""
filter_query: "'me' in writers AND modifiedTime > '{7_DAYS_AGO_ISO}'"
limit: 20
```

**Classify each doc** into categories:
- **1:1 notes** (pattern: matches `{ONE_ON_ONE_PATTERNS}`) — read content for discussion topics, decisions, action items
- **RAPIDs / Design specs** — read content for decisions made, status changes
- **Roadmaps / Trackers** — read for progress updates
- **Design crits / Feedback docs** — read for design work done
- **Meeting notes** — read for key decisions

**IMPORTANT:** Read the full content of at least the top `{DOCS_TO_DEEP_READ}` most relevant docs (RAPIDs, design crits, 1:1 with manager). These contain the richest signal for the update.

### 3. Compass Projects

Search for each project in `{COMPASS_PROJECTS}` using `execute_internal_search` with `filter_types: ["compass_project"]`.

For each project found, use `fetch_internal_search_result` with the `document_reference` to get full project details including status, milestones, and blockers.

### 4. Shipped Emails & Broader Context

Run searches for each `{SEARCH_TERM}` plus the username:

```
query: "{SEARCH_TERM} shipped"
filter_types: ["shipped_email"]
limit: 5
```

```
query: "{USERNAME}"
filter_types: ["shipped_email", "confluence_page"]
limit: 10
```

### 5. Team Context

Fetch team details for current priorities and incidents:

```
org_info_get_team_details(token_or_slug: "{TEAM_SLUG}")
```

Also check for recent incidents involving the team:

```
brb_search_incidents(involved_team: ["{TEAM_SLUG}"], after: "{7_DAYS_AGO_DATE}")
```

## Synthesis

After gathering all data, synthesize into the sections below. **Be specific** — cite ticket numbers, doc names, teammate names, and dates. Never be generic.

### Section 1: Focus Areas & What Went Well

Based on the gathered activity, identify:

- **Focus areas:** Where was the most time spent? Group by theme.
- **What went well:** What shipped? What milestones were hit? What positive outcomes stand out?
- **Key wins:** Concrete deliverables, design approvals, launches, decisions made.

Use the 1:1 docs and design crits as primary signal for focus areas. Use shipped emails and Jira resolutions for wins.

### Section 2: Kudos

Look through the gathered data for collaborators:

- Co-editors on Google Docs (check doc authors and recent editors)
- People mentioned in Jira ticket comments
- Collaborators on Compass projects
- 1:1 partners (from 1:1 doc names)
- Anyone who unblocked work or provided key reviews

Format: **[Name]** — [what they did] — [why it mattered]

### Section 3: Flags

Identify anything to flag to the team and manager (`{MANAGER}`):

- Jira tickets blocked or receiving repeated staleness pings
- Compass projects with risks or missed milestones
- Dependencies on other teams
- Overdue tickets (check `due_date` vs. today)
- Incidents involving the team
- Anything that changed scope or priority

### Section 4: Learnings / What Should We Continue Doing

Based on patterns in the week's activity:

- What practices or habits seem to be working well?
- Any process improvements that paid off?
- Collaboration patterns worth repeating?
- Key takeaways for the team?

### Section 5: Productivity Score

Rate 1-10 across these dimensions with evidence. Be honest — a 7 is a solid week, 9-10 means exceptional.

| Dimension | Score | Evidence |
|-----------|-------|----------|
| Shipping velocity | /10 | Tickets resolved, designs delivered |
| Collaboration | /10 | Cross-functional work, reviews given/received |
| Strategic alignment | /10 | Work mapped to team/company priorities |
| Design quality | /10 | Depth of design work, iteration quality |
| Communication | /10 | Docs written, updates shared, clarity |
| Blocker resolution | /10 | Blockers cleared, dependencies managed |
| **Overall** | **/10** | **Weighted average** |

### Section 6: Reflection Questions (Answered)

Answer each of these reflection questions based on the gathered data. Be honest, specific, and cite evidence. If the data doesn't clearly support an answer, say so and offer your best inference. Write in first person ("I").

1. **What was the single most impactful thing I did this week?** — Identify the single activity with the highest leverage based on what shipped, what was unblocked, or what strategic decision was made.
2. **What should I have said no to?** — Look for low-leverage meetings, stale tickets that consumed attention, or coordination work that could have been delegated.
3. **Where did I lose the most time, and was it worth it?** — Identify time sinks from the 1:1 count, meeting notes, and ticket activity. Assess ROI.
4. **Who did I not talk to that I should have?** — Cross-reference blockers and dependencies with the list of 1:1s. Who owns the blocked work that wasn't synced with?
5. **What's the one thing that, if I did it next week, would make everything else easier?** — Look at the flags and action items for the highest-leverage single action.
6. **Am I spending enough time on high-leverage work vs. coordination?** — Count deliverables vs. meetings/syncs. Assess the ratio.
7. **What decision am I avoiding?** — Look for overdue tickets, repeated jirabot pings, or items discussed in multiple 1:1s without resolution.
8. **Is there something my manager should know that I haven't shared?** — Check for risks, scope changes, or team dynamics that appeared in the data but weren't in the manager 1:1 doc.

### Section 7: Next Week Action Items

Suggest 3-5 concrete action items:

- Carry-forward from blocked/stale tickets
- Follow-ups from this week's 1:1s and design crits
- Proactive items based on Compass project timelines and due dates

## Output

### 1. Markdown

Print the full update to the terminal with clean headers for each section.

### 2. Google Doc

Create a Google Doc titled: `Weekly Update — {DISPLAY_NAME} — Week of {MONDAY_DATE}` (e.g., "Week of May 11, 2026").

Look up `{DISPLAY_NAME}` from `org_info_get_person_details` using `{USERNAME}`.

Use `create_google_drive_doc` with the full markdown content. If `share_with_editors` is set in config, share the doc.

## Execution Order

```dot
digraph weekly_update {
    rankdir=TB;
    config [label="0. Load config.yaml" shape=box];
    gather [label="1. Gather data\n(all 5 sources in parallel)" shape=box];
    read [label="2. Read top docs\nfor deep context" shape=box];
    synthesize [label="3. Synthesize\n7 sections" shape=box];
    markdown [label="4. Print markdown\nto terminal" shape=box];
    gdoc [label="5. Create Google Doc\nand share link" shape=box];

    config -> gather -> read -> synthesize -> markdown -> gdoc;
}
```
