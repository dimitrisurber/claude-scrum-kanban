---
description: Draft the next sprint based on velocity and Ready column
---

# /sprint-plan

Propose a sprint for the team to accept, cut, or push back on. **Never commit unilaterally.**

## Steps

1. Compute velocity from the last 3 closed sprints:
   ```bash
   gh project item-list <project-number> --owner <org> --format json --limit 500 \
     | jq '[.items[] | select(.status=="Done") | {sprint, points}] | group_by(.sprint) | map({sprint: .[0].sprint, total: map(.points) | add})'
   ```
   Take the median of the last 3 sprints' totals.

2. Fetch the `Ready` column, sorted by board position:
   ```bash
   gh project item-list <project-number> --owner <org> --format json --limit 200 \
     | jq '.items[] | select(.status=="Ready") | {n: .content.number, t: .content.title, p: .points}'
   ```

3. Walk down the list, summing points until you hit median velocity. Stop.

4. Print the proposed sprint to the terminal:
   - Sprint goal (one sentence, third-grade English)
   - List of tickets with points, total
   - Headroom remaining vs velocity

5. **Wait for PO confirmation.** Do not write to GitHub.

6. On confirmation:
   ```bash
   # Set Sprint field on each chosen ticket
   gh project item-edit --id <item-id> --field-id <sprint-field-id> --project-id <project-id> --iteration-id <iteration-id>
   ```

7. Open one comment on a pinned "Sprint <N>" issue (or create it) with the sprint goal and ticket list. The team reviews and pushes back via comments before sprint planning meeting.

## Refuse to

- Auto-commit the sprint without PO confirmation.
- Pull tickets that are not `shaped`.
- Exceed median velocity by more than 10%.
