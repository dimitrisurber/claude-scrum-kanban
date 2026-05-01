#!/usr/bin/env bash
# Push the local wiki/ directory into the GitHub wiki of <org>/<repo>.
# Idempotent: re-running overwrites the wiki pages with the local copy.
#
# Usage:
#   ./seed-wiki.sh <org> <repo> [wiki_dir]
#
# Requires: git, gh (authenticated)
# The repo must exist and have wikis enabled (gh repo create does this by default).

set -euo pipefail

ORG="${1:?org required}"
REPO="${2:?repo required}"
WIKI_DIR="${3:-wiki}"

if [ ! -d "$WIKI_DIR" ]; then
  echo "wiki source directory '$WIKI_DIR' not found" >&2
  exit 1
fi

# Resolve to an absolute path so the later `cd` doesn't break it.
WIKI_DIR_ABS="$(cd "$WIKI_DIR" && pwd)"

command -v git >/dev/null || { echo "git required" >&2; exit 1; }
command -v gh  >/dev/null || { echo "gh required" >&2; exit 1; }

# Make sure wikis are enabled on the repo
gh repo edit "$ORG/$REPO" --enable-wiki=true >/dev/null 2>&1 || true

# GitHub creates the wiki repo on first push, but it has to be initialized
# from the web UI OR via `git push` to .wiki.git. We init locally and force-push.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

WIKI_REMOTE="https://github.com/$ORG/$REPO.wiki.git"

echo "Seeding wiki at $WIKI_REMOTE..."

# Use gh's auth token for HTTPS push
TOKEN="$(gh auth token 2>/dev/null || true)"
if [ -z "$TOKEN" ]; then
  echo "  could not read gh auth token; run: gh auth login" >&2
  exit 1
fi

AUTH_REMOTE="https://x-access-token:${TOKEN}@github.com/${ORG}/${REPO}.wiki.git"

cd "$TMP"
git init -q -b master
git config user.email "po-copilot@local"
git config user.name  "PO co-pilot"

# Copy local wiki content in
cp "$WIKI_DIR_ABS"/*.md .

git add .
git commit -q -m "Seed wiki with quickstart tutorial"

# First push may need to create the wiki. GitHub auto-creates on first push to master.
if ! git push -q "$AUTH_REMOTE" master 2>/dev/null; then
  # Some wikis default to 'main'; try that
  git branch -m master main
  if ! git push -q "$AUTH_REMOTE" main 2>/dev/null; then
    echo "  push failed. The wiki may not be initialized yet." >&2
    echo "  Open https://github.com/$ORG/$REPO/wiki and click 'Create the first page'," >&2
    echo "  save any placeholder, then re-run this script." >&2
    exit 1
  fi
fi

cd "$OLDPWD"

echo "  ✓ wiki seeded: https://github.com/$ORG/$REPO/wiki"
