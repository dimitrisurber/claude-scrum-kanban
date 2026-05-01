---
description: Pull the next ticket from Ready, move to In Progress, create branch
---

# /pick

Optional dev convenience. Same end state as doing it by hand.

## Steps

1. Show top of `Ready`:
   ```bash
   gh project item-list <project-number> --owner <org> --format json --limit 20 \
     | jq '.items[] | select(.status=="Ready") | {n: .content.number, t: .content.title, p: .points}'
   ```

2. Ask the dev which one to pick (default: top).

3. Move the card to `In Progress`:
   ```bash
   gh project item-edit --id <item-id> --field-id <status-field-id> \
     --project-id <project-id> --single-select-option-id <in-progress-option-id>
   ```

4. Assign to current dev:
   ```bash
   gh issue edit <#> --add-assignee @me
   ```

5. Create a branch:
   ```bash
   git checkout -b <type>/<#>-<slug>
   ```
   (slug = title kebab-cased, max 5 words)

6. Print the issue body so the dev has it in their terminal context.

## Refuse to

- Pick a card already In Progress for someone else.
- Pick a card not yet `shaped`.
