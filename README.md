# Weekly Update Skill for Claude Code

A Claude Code skill that generates structured weekly updates by pulling activity from Jira, Google Drive, Compass, shipped emails, and team context — then synthesizes it into a scored report with reflection questions and action items.

## What It Does

Every week, run `/weekly-update` in Claude Code and get:

1. **Focus areas & wins** — where you spent time, what shipped
2. **Kudos** — collaborators who helped make it happen
3. **Flags** — blockers, risks, stale tickets to surface to your manager
4. **Learnings** — patterns worth repeating
5. **Productivity score** — 1-10 across 6 dimensions with evidence
6. **Reflection questions** — answered based on your actual activity data
7. **Next week action items** — concrete carry-forwards

Output is printed to the terminal and saved as a Google Doc.

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) with MCP tools configured:
  - Toolshed (Jira, Sourcegraph, internal search, incidents)
  - Google Drive (docs, search)
  - Org info (team details, person lookup)
- Access to your company's Jira, Google Drive, Compass, and Home/internal search

## Installation

```bash
git clone https://github.com/YOUR-USERNAME/weekly-update-skill.git
cd weekly-update-skill
./install.sh
```

This symlinks the skill into `~/.claude/skills/weekly-update` so updates to the repo are reflected immediately.

### Manual Installation

```bash
cp -r . ~/.claude/skills/weekly-update
cp config.example.yaml ~/.claude/skills/weekly-update/config.yaml
# Edit config.yaml with your details
```

## Configuration

Copy `config.example.yaml` to `config.yaml` and fill in:

| Field | Description | Example |
|-------|-------------|---------|
| `username` | Your LDAP username | `jsmith` |
| `team_slug` | Your team's slug in Home | `payments-core` |
| `manager` | Manager's LDAP username | `mjones` |
| `jira_projects` | Jira project keys you work in | `[PAYMENTS, RUN_PAY]` |
| `compass_projects` | Compass project slugs | `[payment-methods, checkout-v2]` |
| `search_terms` | Keywords for Drive/email searches | `["payments core", "checkout"]` |
| `one_on_one_patterns` | Patterns to identify 1:1 docs | `["MJ/JS", "Jones/Smith"]` |

## Usage

In Claude Code:

```
/weekly-update
```

The skill will:
1. Load your config
2. Query all sources in parallel
3. Deep-read the most relevant docs
4. Synthesize a 7-section report
5. Print to terminal + create a Google Doc

## Customization

### Adding sections

Edit `SKILL.md` to add new synthesis sections. The data-gathering phase pulls broadly — you can slice it differently in synthesis.

### Changing the scoring rubric

The productivity score dimensions in Section 5 can be edited to match what matters to your role (e.g., replace "Design quality" with "Code quality" for engineers).

### Adjusting data sources

Add or remove queries in the Data Gathering section of `SKILL.md`. The parallel execution model means more queries don't significantly slow things down.

## How It Works

The skill is a structured prompt in `SKILL.md` that tells Claude Code:
1. What data to gather (and in parallel)
2. How to classify and prioritize documents
3. What to synthesize and in what format
4. How to score and reflect

Claude Code's MCP tools handle the actual API calls to Jira, Google Drive, etc.

## Updating

If installed via symlink (`./install.sh`):
```bash
cd ~/weekly-update-skill  # or wherever you cloned
git pull
```

## License

MIT
