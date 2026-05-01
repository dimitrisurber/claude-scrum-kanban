# Slash commands (PO reference)

These are the AI commands the Product Owner runs. **Developers don't need them** — they exist so the PO doesn't drown in admin work. This page is here so you know what's happening when you see a flurry of board edits or comments.

Each command is a fresh read-modify-write through the GitHub CLI. The PO's AI never holds state between runs.

## PO commands

| Command | What you'll see on the board |
|---|---|
| `/shape <#>` | A messy issue gets rewritten into the six-section template. Original ask is preserved as a comment. The card gets the `shaped` label. |
| `/shape-backlog` | Every issue with the `needs-shaping` label gets shaped at once. One summary comment goes on each. |
| `/sprint-plan` | Cards get a Sprint value. A "sprint goal" comment goes on the project. |
| `/standup` | Posts a daily digest (Telegram / Slack / Discord / terminal). No board changes. |
| `/triage` | Newly opened issues get labels, dedupe links, and a sprint hint. |
| `/stale` | Cards In Progress with no commits in 3+ days get one nudge comment. Used sparingly. |
| `/report` | Sprint summary in the PO's terminal. No board changes. |
| `/release-notes` | A draft release is created from merged PRs since the last tag. |

## Hard rules the AI follows

1. **Always reads fresh.** It re-fetches the board before every command.
2. **Always shows a diff before writing.** The PO sees what's about to change and confirms.
3. **Tolerates manual edits.** If you dragged a card or changed a label, the AI adapts.
4. **Stays in scope.** It will refuse to write code or merge PRs.
5. **Preserves your original ask.** When `/shape` rewrites a body, your original wording is saved as the first comment.

## Optional dev commands

If a developer wants to use the same AI tooling, two extra commands are available (opt-in, not required):

| Command | What it does |
|---|---|
| `/pick` | Pulls top of Ready, moves to In Progress, creates the branch. |
| `/ship` | Runs tests, pushes, opens a PR with `Closes #<issue>`, moves the card. |

Same outcome as doing it by hand. Fewer clicks. Nothing changes for the rest of the team.
