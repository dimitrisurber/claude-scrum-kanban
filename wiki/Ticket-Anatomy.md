# Ticket anatomy

Every card in **Ready** has the same six sections. If a card is missing one, it's not Ready — comment `@po` on the issue.

## The template

```markdown
## What we want
<one sentence. third-grade words.>

## Why it matters
<one sentence. who is helped and how.>

## Time box
<small | medium | big>   <!-- 1 day / 1 week / 2 weeks -->

## Done when
- [ ] <observable behavior, no code references>
- [ ] <observable behavior>
- [ ] <observable behavior>

## We will NOT
- <out-of-scope item>
- <out-of-scope item>

## Watch out for
- <known risk or rabbit hole>
```

## Section-by-section

### What we want
One sentence. The kind of sentence a non-coder could read out loud and understand.

✅ "Users see only data from their own company."
❌ "Implement company-scoped row-level security via Postgres RLS policies."

### Why it matters
Who benefits, in plain words. Not "for compliance reasons." Tell us *who* and *how*.

✅ "Customers stop seeing each other's data. Trust goes up."
❌ "Aligns with our SOC2 roadmap."

### Time box
One word: `small`, `medium`, or `big`. That maps to roughly 1 day, 1 week, or 2 weeks. If you can't fit it in `big`, the card is too big — split it.

### Done when
A checklist of **observable behavior**. Each box must be true or false without reading code.

✅ "Logging in as user A only shows company A's invoices."
❌ "Add `where company_id = $1` to the invoices query."

If you find yourself writing code in this section, stop. The card is wrong.

### We will NOT
Things that *look* in scope but aren't. This is the most-skipped section and the most useful one.

✅ "We will NOT add a per-user permission UI yet."
✅ "We will NOT migrate historical data — only new rows."

### Watch out for
Risks, rabbit holes, gotchas. Stuff someone might trip on.

✅ "The reports endpoint joins three tables — easy to miss one."
✅ "Existing users have NULL company_id; needs a backfill plan."

## Validation rules

A card is **Ready** only if all four are true:

1. Reading level is grade 3 or simpler (set in setup).
2. All six headings are present, in this order.
3. At least one item under "We will NOT".
4. Every "Done when" item is checkable without reading code.

The PO's `/shape` command checks all four before applying the `shaped` label.

## When you read a Ready card

- Top to bottom. Don't skip "We will NOT" — that's where most surprises live.
- The "Done when" boxes are your whole contract. Tick them as you go.
- If something seems missing, comment `@po`. Don't add it yourself.
