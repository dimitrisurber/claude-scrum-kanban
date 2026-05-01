# Quickstart — read this first

Five minutes. No jargon. If you've never used a kanban board before, you'll still be fine.

## What this is

A list of work, in **columns**. Each card is one piece of work (one GitHub issue). Cards move from left to right as they get done.

```
Backlog → Ready → In Progress → In Review → Done
```

That's the whole picture. You'll see this board on GitHub under the **Projects** tab.

---

## The columns, in plain words

| Column | What it means | When does a card land here? |
|---|---|---|
| **Backlog** | "Someone wrote this down. Nobody has cleaned it up yet." | When an issue is opened. |
| **Ready** | "This is shaped, sized, and safe to start." | When the PO has run `/shape` and it passed. |
| **In Progress** | "A developer is actively working on this." | When a developer pulls it. |
| **In Review** | "The code is written. A pull request is open." | When the PR is opened. |
| **Done** | "It's merged. Ship it." | When the PR merges to main. |

---

## What every Ready card looks like

Every card in **Ready** has the same six sections. Always. If it doesn't, it's not Ready.

```markdown
## What we want
One sentence. Plain English.

## Why it matters
Who is helped, and how.

## Time box
small | medium | big   (1 day / 1 week / 2 weeks)

## Done when
- [ ] Something a non-coder can check.
- [ ] Another thing a non-coder can check.

## We will NOT
- Things we are skipping on purpose.

## Watch out for
- Risks or rabbit holes.
```

The "Done when" checkboxes are your **acceptance criteria**. When all the boxes are true, the card is done. No more, no less.

The "We will NOT" list is what you skip even if it looks easy or related. Trust it.

---

## How to do work (developer)

### 1. Pick a card

Open the board. Look at **Ready**. Pick the top one. Drag it to **In Progress**.

> Rule: **One card In Progress per developer.** Finish before pulling the next.

### 2. Make a branch

Use this naming pattern:

```
<type>/<issue-number>-<short-slug>
```

Examples:
- `feat/142-company-scoping`
- `fix/198-login-redirect`
- `chore/205-bump-deps`

### 3. Write the code

Read the "Done when" list. Check each box as you finish it. Stop when they're all checked. Don't do "We will NOT" items.

### 4. Open a PR

- **Title:** same shape as a commit. Example: `feat: scope users by company (#142)`
- **Body:** include the line `Closes #142` (use the real issue number). This auto-closes the card when the PR merges.
- **Move the card to "In Review"** when you open the PR.

### 5. Get it reviewed

One reviewer minimum. Two for anything in `auth/`, `billing/`, or `migrations/`.

### 6. Merge

The card moves to **Done** automatically because of the `Closes #N` line.

---

## What if something is wrong?

| Situation | What to do |
|---|---|
| The card is vague or looks wrong | Comment `@po` on the issue. Don't guess. |
| You're stuck (waiting on someone, broken tool, etc.) | Add the `blocked` label. Comment why. |
| It's going to take longer than the time box | Comment on the issue and tag `@po`. **Don't silently overrun.** |
| The card already exists somewhere else | Comment with a link. The PO will dedupe. |

---

## Daily rhythm

- **Morning:** open the board. See what's In Progress (yours and the team's).
- **Whenever:** if you finish a card, pull the next one from Ready.
- **End of day:** if anything is blocked, label it `blocked` so the PO sees it.
- **Standup digest:** the PO posts a short summary every morning. You don't have to attend a meeting.

---

## Sprints (if your team uses them)

- Sprints are **2 weeks** by default.
- **Monday week 1:** sprint planning. The PO comes with a proposed sprint. The team accepts, cuts, or pushes back.
- **Friday week 2:** sprint review. Demo what's in **Done**.

If your team is on continuous flow (no sprints), ignore this section.

---

## You'll see the PO running things like `/shape` or `/standup`

That's the AI co-pilot. It reads and writes the board through the GitHub CLI. **You don't need to install or learn it.** You just see the result on the board.

If you're curious what each command does, see [[Slash-Commands]].

---

## That's it

If you remember three things:

1. **Pull from Ready. Never from Backlog.**
2. **One card In Progress per dev.**
3. **The "Done when" list is the whole contract.**

You're done. Open the board and start.
