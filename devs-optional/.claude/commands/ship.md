---
description: Run tests, push, open PR linked to the current ticket
---

# /ship

Optional dev convenience. Same end state as doing it by hand.

## Steps

1. Detect the issue number from the current branch name (`<type>/<#>-<slug>`). If not found, ask.

2. Run the local test command (from project conventions, e.g. `npm test`, `pytest`, `cargo test`). If failing, stop and surface the failures.

3. Push:
   ```bash
   git push -u origin HEAD
   ```

4. Open the PR:
   ```bash
   gh pr create --fill --body "Closes #<issue-number>

   <one-line summary in third-grade English>"
   ```

5. Move the card to `In Review` (if it didn't already auto-link):
   ```bash
   gh project item-edit --id <item-id> --field-id <status-field-id> \
     --project-id <project-id> --single-select-option-id <in-review-option-id>
   ```

6. Print the PR URL.

## Refuse to

- Push if tests fail.
- Push directly to `main` or any protected branch.
- `--no-verify` past a failing pre-commit hook.
