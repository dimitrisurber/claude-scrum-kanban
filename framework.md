# Framework: Shape Up + Kid-Test

A two-layer system for writing tickets that anyone — engineer, PO, designer, exec, or actual third-grader — can read and act on.

## Layer 1: Shape Up (structure)

From Ryan Singer's *Shape Up* (Basecamp). The pitch has five fixed slots. We use a slightly adapted six-section variant for kanban tickets.

| Section | Purpose |
|---|---|
| What we want | The deliverable, in one plain sentence. |
| Why it matters | The user/business value, in one plain sentence. |
| Time box | small (1d) / medium (1w) / big (2w). Fixed before scope. |
| Done when | Checkable behaviors. The acceptance criteria. |
| We will NOT | The no-go list. Out-of-scope, deferred, separate ticket. |
| Watch out for | Known rabbit holes, risks, dependencies. |

The non-negotiable parts are **Time box** and **We will NOT**. Tickets without these two fields drift forever.

## Layer 2: Kid-Test (writing rules)

Inspired by the US Plain Language Act and Randall Munroe's *Up-Goer Five* — make the writing readable by an 8-year-old.

**Rules:**
- Sentences ≤ 15 words.
- Active voice. ("The login page shows...", not "Is shown by...".)
- One idea per sentence.
- Common words. Replace: `leverage` → `use`, `facilitate` → `help`, `orchestrate` → `run`.
- No acronyms without expansion on first use.
- No code references in "Done when". Behavior only.

**Target:** Flesch–Kincaid grade level ≤ 4.

**Test:** Read the ticket aloud. If a third-grader could repeat back what "done" means, it passes.

## The four pass/fail checks

A ticket gets the `shaped` label when **all four** are true:

1. **Kid-readable.** Grade level ≤ 4.
2. **Six headings present.** In order. No extras.
3. **At least one "We will NOT".** Empty no-go = fake scope.
4. **"Done when" is non-technical.** Each box describes observable behavior.

`/shape` refuses to apply the label until all four pass. It comments on the issue listing which check failed and how to fix it.

## Worked example

### Before (raw stakeholder ask)

> We need to refactor the auth middleware to support multi-tenant routing in preparation for the enterprise tier. Should also touch the rate-limiter to be tenant-aware. May need DB schema changes — TBD. Ideally done before the design partner demo.

### After (Claude reshapes via `/shape`)

```markdown
## What we want
The login code should know which company a user belongs to.

## Why it matters
Big customers want their own private space. Today we mix everyone together.

## Time box
Big — 2 weeks.

## Done when
- [ ] A user from Company A cannot see anything from Company B.
- [ ] The login page shows the company name after sign-in.
- [ ] Two test companies work side by side without errors.

## We will NOT
- Change the rate limiter (separate ticket).
- Build a company sign-up page (separate ticket).
- Touch billing.

## Watch out for
- The user table may need a new column. Check before coding.
- Design partner demo is in 16 days. Cut scope before missing the date.
```

A non-engineer can read this and know what they're getting.
A dev can pull it and know what to build.
A QA can verify it without asking the PO.

## Why not just SMART, INVEST, or Job Stories

| Framework | Strength | Why not enough |
|---|---|---|
| SMART goals | Measurable outcomes | No scope-cutting mechanism |
| INVEST | Good checklist | No template; teams interpret 12 ways |
| Job Stories | Strong user framing | Doesn't bound scope or define done |
| Gherkin (Given/When/Then) | Testable | Often unreadable to non-engineers |

Shape Up is the only common framework that forces a No-Gos list. The Kid-Test layer fixes the readability gap none of the others address.

## Sources

- Singer, Ryan. *Shape Up: Stop Running in Circles and Ship Work that Matters.* Basecamp, 2019. <https://basecamp.com/shapeup>
- US Plain Language Act / plainlanguage.gov.
- Munroe, Randall. *Thing Explainer: Complicated Stuff in Simple Words.* 2015.
