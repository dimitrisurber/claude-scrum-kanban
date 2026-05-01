---
description: Diff the board vs yesterday and post a standup digest
---

# /standup

Produce a terse standup digest. Either prints to terminal (PO copy-pastes) or posts directly to Telegram if a bot token is configured.

## Steps

1. Load yesterday's snapshot from `~/.cache/scrum-kanban/snapshot.json` (if missing, treat as empty).

2. Fetch current board state:
   ```bash
   gh project item-list <project-number> --owner <org> --format json --limit 200
   ```

3. Compute the diff:
   - Cards that moved column
   - New cards in `In Progress` (started)
   - Cards moved to `Done` (shipped)
   - Cards still `In Progress` from yesterday (carryover)
   - Cards labeled `blocked`

4. Format the digest (Markdown — Telegram supports it):
   ```
   *Standup — <date>*

   ✅ Shipped yesterday:
     • #142 (alice) Company scoping
     • #138 (bob)   Login redirect

   🛠 Today:
     • #145 (alice) New: Tenant DB migration
     • #134 (bob)   Carryover: Rate limiter (day 3)

   🚧 Blocked:
     • #131 (carol) Waiting on design review
   ```

5. Delivery (one of):
   - **Default:** print to terminal. PO copy-pastes.
   - **If `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID` env vars are set:** post via Bot API:
     ```bash
     curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
       -d "chat_id=$TELEGRAM_CHAT_ID" \
       -d "parse_mode=Markdown" \
       --data-urlencode "text=$DIGEST"
     ```

6. Save fresh snapshot to `~/.cache/scrum-kanban/snapshot.json`.

## Refuse to

- Write to GitHub. Standup is observational only.
- Post to Telegram if either env var is missing — fall back to terminal print.
- @-mention people. The PO adds those manually if needed.
