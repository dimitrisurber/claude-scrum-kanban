# Daily workflow

A normal day on this board, for a developer. No AI required.

## Start of day (2 minutes)

1. Open the board (Projects tab on GitHub).
2. Look at **In Progress**. If your card is there from yesterday, keep going.
3. If you finished yesterday and have nothing In Progress, pick the top card from **Ready**.

## While working

- Tick the "Done when" checkboxes as you complete each one. The PO and your teammates can see progress without asking.
- If you discover a new piece of work, **don't bolt it on**. Open a new issue. Keep this card focused.
- If you hit a blocker:
  - Add the `blocked` label.
  - Comment on the issue explaining what you're waiting on.
  - **Move on to the next card** only if waiting will take more than half a day. Otherwise wait.

## Opening a PR

- Title matches the commit shape: `feat: short summary (#142)`.
- **Body must include** `Closes #142` so the card auto-closes on merge.
- Move the card to **In Review** when the PR is open (or trust GitHub's auto-link).
- One reviewer minimum. Two for `auth/`, `billing/`, `migrations/`.

## End of day

- If something is blocked, make sure it's labeled `blocked` and has a comment.
- If a card will overrun its time box, comment on the issue and tag `@po`. **Don't silently overrun.**

## Things you don't do

- ❌ Pull from Backlog. (Those aren't shaped yet.)
- ❌ Have two cards In Progress.
- ❌ Quietly extend scope. (Comment first.)
- ❌ Edit the ticket body to "fix" what's missing. (Comment instead — the PO will reshape.)

## Things the PO does (so you don't have to)

- Shapes raw issues into the six-section format.
- Sizes them (Points + Time box).
- Plans the sprint.
- Posts the standup digest.
- Writes release notes.

You only see the result: a clean Ready column and a clear card.
