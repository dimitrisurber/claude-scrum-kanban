---
description: Run /shape on every issue labeled needs-shaping
---

# /shape-backlog

Batch-shape the backlog. Same logic as `/shape`, applied across all `needs-shaping` issues, with a single summary comment so the PO can spot-check.

## Steps

1. Fetch the queue:
   ```bash
   gh issue list --label needs-shaping --json number,title,body,comments --limit 50
   ```

2. For each issue, run the same draft-and-validate logic as `/shape`. Build a list:
   - Passed all four checks → ready to apply
   - Failed checks → list which checks, attach to a comment

3. Show the PO a table:
   ```
   #142  ✓ ready    Company scoping
   #143  ✗ failed   Login redirect (grade 6.2 — too complex; "Done when" mentions API endpoints)
   #144  ✓ ready    Settings page
   ...
   ```

4. Wait for PO approval ("apply all" / "apply just 142,144" / "skip").

5. On approval, apply each in sequence with rate limiting (1 per 2 seconds to avoid GitHub abuse limits).

6. Post a single summary comment to a pinned "Backlog grooming log" issue:
   ```markdown
   Grooming pass: <date>
   Shaped: #142, #144 (2)
   Skipped (failed checks): #143 (see issue for details)
   ```

## Refuse to

- Process more than 20 issues per run. Slow down. Quality > throughput.
- Apply without per-issue PO approval if any issue's draft involves cutting >50% of the original body.
