---
description: Process new issues from the last 24h
---

# /triage

Walk through issues opened since yesterday. For each: label, dedupe-check, and decide where it goes.

## Steps

1. Fetch new issues:
   ```bash
   gh issue list --repo <org>/<repo> --state open \
     --search "created:>=$(date -d 'yesterday' +%Y-%m-%d)" \
     --json number,title,body,author
   ```

2. For each issue:
   - **Dedupe.** Search for similar titles/bodies among open issues. If a near-duplicate exists, comment with a link and close as duplicate.
   - **Label.** Apply `needs-shaping`. Apply `bug`, `feature`, etc. based on body content.
   - **Triage.** Decide one of:
     - `Backlog` (no urgency) — add to Project, no Sprint set
     - `Ready` (after `/shape` runs) — but never directly here
     - `Icebox` — close with a "won't do" comment

3. Print a one-line summary per issue showing decision + reasoning.

4. Show the diff. Wait for PO approval before applying.

## Refuse to

- Auto-shape during triage. Triage = sort. Shaping = a separate step.
- Close issues without a comment explaining why.
- Apply Sprint field. That's `/sprint-plan`'s job.
