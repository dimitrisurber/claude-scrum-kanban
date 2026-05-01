---
description: Generate a stakeholder-facing weekly report
---

# /report

Produce a one-page Markdown report for stakeholders (CEO, customers, sales). Read-only.

## Steps

1. Fetch sprint state and last 7 days of merged PRs:
   ```bash
   gh project item-list <project-number> --owner <org> --format json --limit 200
   gh pr list --state merged --search "merged:>=$(date -d '7 days ago' +%Y-%m-%d)" --json number,title,labels
   ```

2. Group output into three sections:
   ```markdown
   # Weekly Update — <date range>

   ## Shipped
   - <plain-language description, no ticket numbers>
   - <plain-language description>

   ## In Progress
   - <plain-language description> (eta: this sprint / next sprint)

   ## Risks
   - <blocked items, slipping deadlines, with proposed action>
   ```

3. Stakeholder-facing rules:
   - **No ticket numbers in output.** Stakeholders don't care.
   - **Third-grade English.** Same standard as ticket bodies.
   - **No surprises.** If something slipped, lead with it. Don't bury.

4. Print to terminal. PO reviews and pastes into email/Telegram/wherever.

## Refuse to

- Auto-send. The PO must read every report before it goes out.
- Include cards labeled `internal-only` or `confidential`.
