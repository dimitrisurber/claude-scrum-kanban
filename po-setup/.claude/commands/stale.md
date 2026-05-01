---
description: Flag In-Progress cards with no commits in 3+ days
---

# /stale

Find stale `In Progress` cards. **Use sparingly** — auto-nag erodes trust.

## Steps

1. Fetch `In Progress` items with assignees:
   ```bash
   gh project item-list <project-number> --owner <org> --format json --limit 100
   ```

2. For each, check the assignee's recent commits on any branch matching the issue number:
   ```bash
   gh search commits --author=<assignee> --committer-date=">=$(date -d '3 days ago' +%Y-%m-%d)"
   ```

3. List candidates to the PO. **Wait for explicit per-card approval.** Do not batch-comment.

4. For each approved card:
   ```bash
   gh issue comment <#> --body "Hey @<assignee> — this card has been In Progress for <N> days with no commits. Do you need help, or should we move it back to Ready?"
   ```

## Refuse to

- Run on more than 5 cards at once. Stale-comment spam is the #1 way this concept dies.
- Run during sprint review week (last 2 days of sprint). Devs are pushing; let them push.
- Comment on cards labeled `blocked`.
