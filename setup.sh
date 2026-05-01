#!/usr/bin/env bash
# Interactive setup wizard for the Claude-Powered Scrum Kanban concept.
# Asks the user a handful of questions and generates the right config files
# for their chosen AI tool, sprint cadence, and writing style.
#
# Usage:
#   ./setup.sh
#
# Idempotent: re-run to reconfigure. Existing files get backed up to .bak.

set -euo pipefail

# -------- helpers --------
bold()   { printf '\033[1m%s\033[0m\n' "$*"; }
dim()    { printf '\033[2m%s\033[0m\n' "$*"; }
green()  { printf '\033[32m%s\033[0m\n' "$*"; }
yellow() { printf '\033[33m%s\033[0m\n' "$*"; }
red()    { printf '\033[31m%s\033[0m\n' "$*" >&2; }

ask() {
  local q="$1" def="${2:-}" a
  if [ -n "$def" ]; then
    read -r -p "$q [$def]: " a
    printf '%s' "${a:-$def}"
  else
    read -r -p "$q: " a
    printf '%s' "$a"
  fi
}

choose() {
  local q="$1"; shift
  local opts=("$@")
  printf '%s\n' "$q" >&2
  local i=1
  for o in "${opts[@]}"; do printf '  %d) %s\n' "$i" "$o" >&2; i=$((i+1)); done
  local n
  while :; do
    read -r -p "  > " n
    if [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#opts[@]} )); then
      printf '%s' "${opts[$((n-1))]}"
      return
    fi
    red "  pick a number between 1 and ${#opts[@]}"
  done
}

backup() { [ -f "$1" ] && mv "$1" "$1.bak.$(date +%s)" || true; }

# -------- preflight --------
if ! command -v gh >/dev/null 2>&1; then
  red "gh CLI not found."
  echo
  echo "Install it first:"
  echo "  macOS:   brew install gh"
  echo "  Linux:   https://github.com/cli/cli/blob/trunk/docs/install_linux.md"
  echo "  Windows: winget install --id GitHub.cli"
  exit 1
fi
command -v jq >/dev/null 2>&1 || { red "jq not found. macOS: brew install jq  ·  Debian/Ubuntu: apt install jq"; exit 1; }
command -v git >/dev/null 2>&1 || { red "git not found."; exit 1; }

if ! gh auth status >/dev/null 2>&1; then
  yellow "gh is not authenticated. Launching 'gh auth login' now..."
  echo "  Tip: pick HTTPS, log in with a browser, and grant 'workflow' + 'project' scopes."
  echo
  if ! gh auth login; then
    red "gh auth login failed. Re-run this script after you've signed in."
    exit 1
  fi
  echo
fi

# Make sure the token has the scopes we need (project, workflow). Refresh if not.
if ! gh auth status 2>&1 | grep -qE '\bproject\b'; then
  yellow "gh token is missing the 'project' scope. Refreshing..."
  gh auth refresh -h github.com -s project,workflow,repo,read:org || {
    red "Could not refresh token. Run: gh auth refresh -s project,workflow,repo"
    exit 1
  }
fi

# -------- prompts --------
clear
bold "Claude-Powered Scrum Kanban — Setup"
dim  "Answer 7 questions. We'll generate your config and create the GitHub Project."
echo

TOOL=$(choose "1/7  Which AI tool will the PO use?" \
  "claude-code" \
  "gemini-cli" \
  "antigravity" \
  "cursor" \
  "portable (AGENTS.md only — works with any agent)")

DEV_AI=$(choose "2/7  Will developers also use AI?" \
  "no — PO only (recommended for first rollout)" \
  "optional — some devs may opt in" \
  "yes — everyone has the same toolkit")

SPRINT=$(choose "3/7  Sprint cadence?" \
  "1 week" \
  "2 weeks" \
  "continuous (no sprints, pure kanban with WIP limits)")

GRADE=$(choose "4/7  Reading-level target for tickets?" \
  "grade 3 — strict (recommended; anyone can read it)" \
  "grade 6 — moderate" \
  "grade 9 — Hemingway default")

TIMEBOX=$(choose "5/8  Time-box vocabulary?" \
  "small / medium / big (1d / 1w / 2w)" \
  "days / weeks (literal)" \
  "story points (1, 2, 3, 5, 8, 13)")

MSG=$(choose "6/8  Where should standup digests go?" \
  "terminal only (PO copy-pastes)" \
  "telegram (set TELEGRAM_BOT_TOKEN + TELEGRAM_CHAT_ID)" \
  "slack (set SLACK_WEBHOOK_URL)" \
  "discord (set DISCORD_WEBHOOK_URL)")

ORG=$(ask "7/8  GitHub org or user (e.g. acme-co or your-username)")
REPO=$(ask "      Repo name")
PROJECT_TITLE=$(ask "8/8  Project title" "Team Kanban")

echo
bold "Summary"
echo "  Tool:           $TOOL"
echo "  Dev AI:         $DEV_AI"
echo "  Sprint:         $SPRINT"
echo "  Reading level:  $GRADE"
echo "  Time-box style: $TIMEBOX"
echo "  Messaging:      $MSG"
echo "  GitHub:         $ORG/$REPO"
echo "  Project:        $PROJECT_TITLE"
echo
read -r -p "Proceed? [Y/n]: " confirm
[[ "${confirm:-Y}" =~ ^[Yy]$ ]] || { yellow "Aborted."; exit 0; }

# -------- derive config --------
case "$TOOL" in
  "claude-code") CTX_DIR=".claude"; CTX_FILE="CLAUDE.md"; CMD_DIR=".claude/commands" ;;
  "gemini-cli")  CTX_DIR=".gemini"; CTX_FILE="GEMINI.md"; CMD_DIR=".gemini/commands" ;;
  "antigravity") CTX_DIR="."; CTX_FILE="AGENTS.md";       CMD_DIR=".agents/tasks" ;;
  "cursor")      CTX_DIR=".cursor"; CTX_FILE="rules.md";   CMD_DIR=".cursor/commands" ;;
  *)             CTX_DIR="."; CTX_FILE="AGENTS.md";       CMD_DIR="agent-tasks" ;;
esac

case "$SPRINT" in
  "1 week") SPRINT_DAYS=7 ;;
  "2 weeks") SPRINT_DAYS=14 ;;
  *) SPRINT_DAYS=0 ;;
esac

case "$GRADE" in
  "grade 3"*) GRADE_NUM=3 ;;
  "grade 6"*) GRADE_NUM=6 ;;
  *) GRADE_NUM=9 ;;
esac

# -------- write context file --------
mkdir -p "$CTX_DIR"
backup "$CTX_DIR/$CTX_FILE"
cat > "$CTX_DIR/$CTX_FILE" <<EOF
# PO co-pilot context

You are the Product Owner's AI co-pilot for a kanban-scrum workflow.
You drive a GitHub Projects v2 board through the \`gh\` CLI.
You never hold state; you always read fresh from \`gh\` and write through \`gh\`.

## Project

- org:           $ORG
- repo:          $REPO
- project_title: $PROJECT_TITLE
- sprint_days:   $SPRINT_DAYS  $([ "$SPRINT_DAYS" = 0 ] && echo "# continuous flow, no sprint field")

## Field IDs (filled in by bootstrap.sh)

(placeholders — run \`./bootstrap.sh\` to populate)

## Style rules

- Reading-level target: Flesch–Kincaid grade $GRADE_NUM or below.
- Time-box vocabulary: $TIMEBOX
- Sentences ≤ 15 words. Active voice. One idea per sentence.
- No code references in "Done when". Behavior only.

## Messaging

Standup and reports go to: $MSG

For automated posting, set the appropriate env vars:
- telegram: TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID
- slack:    SLACK_WEBHOOK_URL
- discord:  DISCORD_WEBHOOK_URL

If env vars are missing, /standup falls back to terminal print.

## Hard rules

1. Never hold state. Always re-fetch from gh.
2. Always show the diff before writing. For batch ops, write a single summary comment.
3. Tolerate manual board edits. Adapt; don't fail.
4. Refuse outside scope. Don't write code or merge PRs — that's the dev's job.
5. Preserve original asks. When /shape rewrites a body, save the original as a comment.

## Commands

See $CMD_DIR/ for slash command definitions.
See ../framework.md for the ticket template and pass/fail rules.
EOF
green "  ✓ wrote $CTX_DIR/$CTX_FILE"

# -------- copy slash commands --------
mkdir -p "$CMD_DIR"
if [ -d "po-setup/.claude/commands" ]; then
  cp po-setup/.claude/commands/*.md "$CMD_DIR/"
  green "  ✓ copied PO slash commands to $CMD_DIR/"
fi

# -------- dev AI setup --------
case "$DEV_AI" in
  "optional"*|"yes"*)
    mkdir -p "devs/$CMD_DIR"
    if [ -d "devs-optional/.claude/commands" ]; then
      cp devs-optional/.claude/commands/*.md "devs/$CMD_DIR/"
      green "  ✓ copied dev slash commands to devs/$CMD_DIR/"
    fi
    ;;
  *) dim "  · skipping dev AI setup (PO only)" ;;
esac

# -------- ensure the GitHub repo exists --------
echo
bold "Checking GitHub repo..."
if gh repo view "$ORG/$REPO" >/dev/null 2>&1; then
  green "  ✓ $ORG/$REPO already exists"
else
  yellow "  $ORG/$REPO does not exist."
  read -r -p "  Create it now? [Y/n]: " mkrepo
  if [[ "${mkrepo:-Y}" =~ ^[Yy]$ ]]; then
    VIS=$(choose "  Visibility?" "private" "internal" "public")
    # gh repo create accepts <owner>/<name>; works for both users and orgs.
    if gh repo create "$ORG/$REPO" \
        --"$VIS" \
        --description "Tickets and wiki for $PROJECT_TITLE" \
        --add-readme \
        --enable-wiki=true \
        --enable-issues=true >/dev/null; then
      green "  ✓ created $ORG/$REPO ($VIS)"
    else
      red "  could not create $ORG/$REPO."
      echo "  Common causes: org name typo, no permission to create in this org,"
      echo "  or the name is taken. Fix and re-run setup.sh."
      exit 1
    fi
  else
    red "  Cannot continue without a repo. Aborting."
    exit 1
  fi
fi

# Make sure wikis + issues are on (in case the repo pre-existed with them off)
gh repo edit "$ORG/$REPO" --enable-wiki=true --enable-issues=true >/dev/null 2>&1 || true

# -------- bootstrap GitHub project --------
echo
bold "Creating GitHub Project..."
if [ -x "./bootstrap.sh" ]; then
  ./bootstrap.sh "$ORG" "$REPO" "$PROJECT_TITLE" "$SPRINT_DAYS" "$CTX_DIR/$CTX_FILE"
else
  yellow "  bootstrap.sh not executable. Run: chmod +x bootstrap.sh && ./bootstrap.sh $ORG $REPO \"$PROJECT_TITLE\""
fi

# -------- seed the wiki with the quickstart tutorial --------
echo
bold "Seeding wiki with quickstart..."
if [ -x "./seed-wiki.sh" ] && [ -d "wiki" ]; then
  if ./seed-wiki.sh "$ORG" "$REPO" "wiki"; then
    :
  else
    yellow "  wiki seed failed. You can re-run later: ./seed-wiki.sh $ORG $REPO"
    yellow "  If the wiki was never initialized, open https://github.com/$ORG/$REPO/wiki"
    yellow "  and click 'Create the first page' once, then re-run."
  fi
else
  yellow "  seed-wiki.sh or wiki/ missing — skipping wiki seed."
fi

echo
green "Setup complete."
bold "Next steps:"
echo "  1. Open your terminal in this directory."
echo "  2. Start your AI tool (e.g. \`claude\` or \`gemini\`)."
echo "  3. Try: /shape <issue-number> on a real ticket."
echo "  4. Send the team this link → https://github.com/$ORG/$REPO/wiki/Quickstart"
echo
dim "Re-run ./setup.sh anytime to reconfigure."
