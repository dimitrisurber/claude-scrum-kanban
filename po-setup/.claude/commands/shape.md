---
description: Rewrite an issue into the Shape Up + Kid-Test template
argument-hint: <issue-number>
---

# /shape

Reshape issue **#$ARGUMENTS** into the canonical six-section template.

## Steps

1. Fetch the issue:
   ```bash
   gh issue view $ARGUMENTS --json number,title,body,labels,comments
   ```

2. Read the current body. Note any context from comments.

3. Draft a new body matching this exact structure:
   ```markdown
   ## What we want
   ## Why it matters
   ## Time box
   ## Done when
   ## We will NOT
   ## Watch out for
   ```

4. Run the four pass/fail checks from `framework.md`:
   - Reading level ≤ Flesch–Kincaid grade 4
   - All six headings present, in order
   - At least one item under "We will NOT"
   - Every "Done when" item is checkable without code

5. Show the diff to the PO. Wait for approval.

6. On approval:
   ```bash
   # Save original body as a preservation comment
   gh issue comment $ARGUMENTS --body "Original ask (before /shape):

   <quoted original body>"

   # Replace body
   gh issue edit $ARGUMENTS --body-file <new-body>

   # Update labels
   gh issue edit $ARGUMENTS --remove-label needs-shaping --add-label shaped
   ```

7. Print a one-line confirmation.

## Refuse to apply if

- Any of the four checks fail. Comment on the issue listing which check failed and what to fix. Do not apply the `shaped` label.
- The original body has insufficient information to fill all six sections. Comment with the specific questions the PO needs to answer first.
