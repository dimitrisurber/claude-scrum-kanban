# AI-Powered Scrum Kanban

A workflow for running scrum on a GitHub Projects v2 kanban board, where the Product Owner uses an AI agent (Claude Code, Gemini CLI, Antigravity, Cursor, or any agent that reads `AGENTS.md`) as a co-pilot. Developers see and use a normal kanban board in the browser. They can opt in to AI tooling or never touch it — the system works either way.

## Quick start

```bash
git clone https://github.com/<your-fork>/claude-scrum-kanban
cd claude-scrum-kanban
./setup.sh
```

The wizard:
1. Checks `gh` is installed and signed in (runs `gh auth login` for you if not).
2. Asks 8 questions (AI tool, sprint cadence, reading-level target, time-box style, standup destination, GitHub org/repo, project title).
3. Writes the right config files for your stack.
4. **Creates the GitHub repo** if it doesn't exist (you pick public / internal / private).
5. Creates the GitHub Project v2 with columns, fields, and labels.
6. **Seeds the GitHub wiki** with an idiot-proof Quickstart for the team — `https://github.com/<org>/<repo>/wiki/Quickstart`.

The wiki source lives in `wiki/` in this repo. Edit those files and re-run `./seed-wiki.sh <org> <repo>` to update the live wiki.

---

## Management summary (read this first — 60 seconds)

**What it is.** A scrum workflow on a normal GitHub kanban board. The Product Owner runs an AI agent in their terminal (Claude Code, Gemini CLI, Antigravity, Cursor — your pick); the agent keeps the board groomed, sprint-planned, and reported on by talking to GitHub through the `gh` CLI. Developers see and use the board in the browser, like always.

**Why it works.** Every ticket is rewritten in third-grade English using a fixed six-section template (Shape Up + Plain Language). A non-technical stakeholder can read any card and know exactly when it's done. The PO's AI eats the admin work; the team gets crisp tickets and a clean board.

**What you get.**
- A kanban board your team already knows how to use.
- Tickets that read like instructions, not novels.
- Sprint hygiene without the PO drowning in admin.
- Zero AI rollout pressure on engineers — they opt in or don't.

**What it costs.**
- One AI agent seat (the PO's). Works with Claude Code, Gemini CLI, Antigravity, Cursor, or any agent that reads `AGENTS.md`.
- ~10 minutes setup: run `./setup.sh`, answer 8 questions, done.
- A PO who can run a CLI.

**Where standup digests go.** Terminal (PO copy-pastes), or auto-posted to Telegram, Slack, or Discord — your choice during setup.

**When to use it.** Small-to-mid team (3–15 devs), GitHub-native, tired of vague tickets and ceremony overhead.

**When not to.** PO doesn't touch a terminal · team already on Linear/Jira · compliance forbids AI reading repo content · tickets need to stay in a non-English language Claude can't shape.

**Risks worth naming.**
- AI-driven sprint planning can sideline the team if the PO isn't careful — Claude proposes, team disposes.
- Field IDs in `gh project` are brittle; manual board edits can break commands.
- Auto-comments on stale tickets erode trust if overused. Use `/stale` sparingly.

---

# Agent-readable spec

<!-- Everything below is structured for ingestion by Claude Code or another agent.
     Section headings are stable. Fenced blocks are authoritative. -->

## 1. System model

```yaml
source_of_truth: github
state_holders:
  - github_project_v2   # board state, custom fields
  - github_issues       # ticket bodies, labels
  - github_pulls        # review state
  - git                 # code state
ai_surfaces:
  po:
    required: true
    tools_supported: [claude-code, gemini-cli, antigravity, cursor, portable]
    config: po-setup/.claude/   # rewritten by setup.sh to match chosen tool
  devs:
    required: false
    config: devs-optional/.claude/
messaging:
  default: terminal
  options: [terminal, telegram, slack, discord]
  config_via: env vars (TELEGRAM_BOT_TOKEN, SLACK_WEBHOOK_URL, etc.)
hard_rules:
  - agent_holds_no_state              # always read fresh from gh
  - agent_never_writes_without_diff   # show diff, then apply
  - all_mutations_via_gh              # auditable in github history
  - manual_board_edits_must_not_break # commands must tolerate drift
```

## 2. Roles and boundaries

| Actor | Reads | Writes | Tools |
|---|---|---|---|
| PO | board, issues, PRs, git log | issue bodies, labels, project fields, comments | Claude Code + `gh` |
| Dev (no AI) | board, issues | git, PRs, card status (drag) | Browser + git |
| Dev (with AI, optional) | same | same | Claude Code + `gh` |
| Stakeholder | board (filtered view) | nothing | Browser |

## 3. Ticket schema (Shape Up + Kid-Test)

Every issue body MUST match this template after `/shape` runs:

```markdown
## What we want
<one sentence. third-grade words.>

## Why it matters
<one sentence. who is helped and how.>

## Time box
<small | medium | big>   <!-- 1 day / 1 week / 2 weeks -->

## Done when
- [ ] <observable behavior, no code references>
- [ ] <observable behavior>
- [ ] <observable behavior>

## We will NOT
- <out-of-scope item>
- <out-of-scope item>

## Watch out for
- <known risk or rabbit hole>
```

**Validation rules** (all four required to pass `shaped` label):
1. Reading level ≤ Flesch–Kincaid grade 4.
2. All six headings present, in this order.
3. At least one item under "We will NOT".
4. Every "Done when" item is checkable without reading code.

See [`framework.md`](./framework.md) for full rules and worked examples.

## 4. Board configuration

```yaml
project_type: github_projects_v2
columns:
  - Backlog       # ungroomed
  - Ready         # shaped, sized, ready to pull
  - In Progress   # actively worked
  - In Review     # PR open
  - Done          # PR merged
custom_fields:
  - name: Sprint
    type: iteration
  - name: Points
    type: number
    values: [1, 2, 3, 5, 8, 13]
  - name: Type
    type: single_select
    values: [feature, bug, spike, chore]
  - name: Owner
    type: assignee
labels:
  - needs-shaping  # PO's grooming queue
  - shaped         # passed validation, ready for Points
  - blocked        # has open blocker
```

Field IDs are written to `po-setup/.claude/CLAUDE.md` by `bootstrap.sh`.

## 5. PO slash commands

Each command lives in `po-setup/.claude/commands/<name>.md` and is callable as `/<name>`. All commands are read-modify-write through `gh`.

| Command | Reads | Writes | File |
|---|---|---|---|
| `/shape <#>` | issue body | issue body, `shaped` label | [shape.md](./po-setup/.claude/commands/shape.md) |
| `/shape-backlog` | issues with `needs-shaping` | bodies, labels, summary comment | [shape-backlog.md](./po-setup/.claude/commands/shape-backlog.md) |
| `/sprint-plan` | velocity, Ready column | Sprint field, sprint-goal comment | [sprint-plan.md](./po-setup/.claude/commands/sprint-plan.md) |
| `/standup` | board diff vs yesterday | terminal output (PO pastes to Slack) | [standup.md](./po-setup/.claude/commands/standup.md) |
| `/triage` | issues opened in last 24h | labels, dedupe comments, sprint assignment | [triage.md](./po-setup/.claude/commands/triage.md) |
| `/stale` | In Progress with no commits >3d | one comment per stale issue | [stale.md](./po-setup/.claude/commands/stale.md) |
| `/report` | sprint state, closed PRs | terminal markdown | [report.md](./po-setup/.claude/commands/report.md) |
| `/release-notes` | merged PRs since last tag | draft release notes | [release-notes.md](./po-setup/.claude/commands/release-notes.md) |

## 6. Dev slash commands (optional)

| Command | What it does |
|---|---|
| `/pick` | Pulls top of `Ready`, moves to `In Progress`, creates branch |
| `/ship` | Runs tests, pushes, opens PR with `Closes #<issue>`, moves card |

Files in [`devs-optional/.claude/commands/`](./devs-optional/.claude/commands/).

## 7. Hooks

`po-setup/.claude/settings.example.json` defines:
- `SessionStart` → preload current sprint context
- `PostToolUse` on `git commit` → comment commit summary on linked issue (PO's own commits only)
- `Stop` → if board mutation pending, prompt before exit

## 8. Bootstrap

```bash
./bootstrap.sh <org> <repo> <project_title>
```

The script:
1. Creates the Project v2 with the columns and fields above.
2. Writes field IDs into `po-setup/.claude/CLAUDE.md`.
3. Creates labels.
4. Adds a GitHub Action that auto-applies `needs-shaping` to newly opened issues.

## 9. Files in this repo

```
.
├── README.md                              # this file
├── framework.md                           # Shape Up + Kid-Test full spec
├── team-conventions.md                    # one-pager for devs (no AI assumed)
├── gh-cheatsheet.md                       # every gh call Claude makes
├── bootstrap.sh                           # creates Project, fields, labels
├── LICENSE
├── po-setup/
│   └── .claude/
│       ├── CLAUDE.md                      # PO's project context
│       ├── settings.example.json          # hooks
│       └── commands/
│           ├── shape.md
│           ├── shape-backlog.md
│           ├── sprint-plan.md
│           ├── standup.md
│           ├── triage.md
│           ├── stale.md
│           ├── report.md
│           └── release-notes.md
└── devs-optional/
    └── .claude/
        └── commands/
            ├── pick.md
            └── ship.md
```

## 10. License

MIT. See [LICENSE](./LICENSE).
