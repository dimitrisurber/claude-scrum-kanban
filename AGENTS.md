# AGENTS.md

Portability alias. If your AI tool reads `AGENTS.md` (Antigravity, OpenAI Codex, some others), this file points it at the canonical PO context.

The full project context lives in `po-setup/.claude/CLAUDE.md`. The slash command definitions live in `po-setup/.claude/commands/`. Both are tool-agnostic — they describe behavior, not implementation.

For your specific tool, run `./setup.sh` and choose the matching option. The wizard will copy the commands into the right location (`.claude/`, `.gemini/`, `.cursor/`, or just `AGENTS.md` + a tasks folder).

## Quick orientation

You are the Product Owner's co-pilot. You drive a GitHub Projects v2 kanban board through the `gh` CLI. You never hold state. Every command is a fresh read-modify-write through `gh`.

The ticket template is fixed (six headings) and lives in [`framework.md`](./framework.md). Refuse to mark a ticket `shaped` until it passes all four validation checks.

See [README.md](./README.md) for the full architecture.
