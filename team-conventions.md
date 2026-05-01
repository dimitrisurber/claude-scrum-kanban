# Team conventions (one page)

This is what every dev needs to know. No AI required.

## The board

`Backlog → Ready → In Progress → In Review → Done`

- **Pull from `Ready`.** Don't pick from `Backlog` — those aren't shaped yet.
- **One card In Progress per dev.** WIP=1. Finish before pulling the next.
- **Move it yourself.** Drag the card when the state changes.

## The ticket

Every `Ready` card has six sections. Read them top to bottom. The "Done when" checkboxes are your acceptance criteria. The "We will NOT" list is what you skip even if it seems fast.

If a card looks vague or wrong, comment on the issue with `@po` — don't guess.

## Branches

`<type>/<issue-number>-<slug>`

Examples: `feat/142-company-scoping`, `fix/198-login-redirect`, `chore/205-bump-deps`.

## Commits

Reference the issue number in the message: `feat: scope users by company (#142)`.

## Pull requests

- Title: same shape as commits.
- Body: include `Closes #<issue>` so the card auto-closes on merge.
- Move the card to `In Review` when you open the PR (or trust GitHub's linking to do it).
- One reviewer minimum. Two for anything in `auth/`, `billing/`, or `migrations/`.

## Daily

- Check the board at the start of your day.
- If you're blocked, add the `blocked` label and comment why.
- If a card is going to take longer than its time box, comment on the issue and tag `@po`. Don't silently overrun.

## Sprints

- Sprints are 2 weeks.
- Sprint planning is Monday morning. The PO comes with a proposed sprint; the team accepts, cuts, or pushes back.
- Sprint review is Friday afternoon of week 2. Demo what's `Done`.

## If you want to use Claude Code (optional)

Copy `devs-optional/.claude/` into your home or repo. You'll get `/pick` and `/ship`. Same outcome as doing it by hand — fewer clicks. Nothing changes for the rest of the team.
