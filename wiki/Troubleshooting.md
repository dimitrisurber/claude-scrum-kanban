# Troubleshooting

Common "the board did a weird thing" answers.

## "I dragged a card and it bounced back"

You probably moved a card from **Backlog** to **In Progress** without going through Ready. The system tolerates manual edits but the PO will reshape it before it's truly Ready.

**Fix:** Pull from Ready instead. If you really need to start something in Backlog, comment `@po` and ask them to shape it.

---

## "The PR I opened didn't move my card to In Review"

GitHub usually auto-links a PR to an issue if the PR body has `Closes #<issue>` or `Fixes #<issue>`. If the link didn't fire:

- Check the PR body. Is `Closes #142` literally there?
- Is the issue number right?
- Drag the card to **In Review** manually — that always works.

---

## "The card auto-closed but the PR isn't merged yet"

Someone probably checked all the "Done when" boxes and someone else clicked "close" on the issue. Re-open the issue and move the card back to **In Review**.

---

## "I see a card in Ready that doesn't have the six sections"

That's a bug in the shaping flow. Comment `@po` on the issue. Don't pull it. Don't try to fix the body yourself — the PO will reshape and preserve the original ask.

---

## "The `blocked` label is on something but it doesn't look blocked"

Anyone can add `blocked`. Look for a comment explaining why. If there's no comment, ask the previous assignee what's up. If still unclear, remove the label.

---

## "I want to use Claude Code (or another AI) like the PO does"

Optional. Copy `devs-optional/.claude/` from the repo into your home directory or your local clone. You'll get `/pick` and `/ship`. Nothing changes for the rest of the team.

---

## "The standup digest didn't post"

Check that the right env var is set on the machine that runs `/standup`:

- Telegram: `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID`
- Slack: `SLACK_WEBHOOK_URL`
- Discord: `DISCORD_WEBHOOK_URL`

If none are set, the digest just prints to the terminal — the PO copy-pastes it.

---

## "Someone edited my ticket body and the original ask is gone"

It isn't gone. Look at the issue comments — `/shape` saves the original wording as the first comment before rewriting the body.

---

## Still stuck?

Comment on the issue and tag `@po`. That's always the right move.
