#!/usr/bin/env bash
# Creates the GitHub Project v2, custom fields, labels, and writes IDs back
# to the AI context file. Called by setup.sh, but you can run it directly:
#
#   ./bootstrap.sh <org> <repo> "<project-title>" [sprint_days] [context_file]
#
# Requires: gh, jq

set -euo pipefail

ORG="${1:?org required}"
REPO="${2:?repo required}"
TITLE="${3:?project title required}"
SPRINT_DAYS="${4:-14}"
CTX_FILE="${5:-.claude/CLAUDE.md}"

command -v gh >/dev/null || { echo "gh required"; exit 1; }
command -v jq >/dev/null || { echo "jq required"; exit 1; }

if ! gh auth status >/dev/null 2>&1; then
  echo "gh not authenticated. Run: gh auth login" >&2
  exit 1
fi

# If the repo doesn't exist yet, create it so labels + wiki can be attached.
if ! gh repo view "$ORG/$REPO" >/dev/null 2>&1; then
  echo "Repo $ORG/$REPO not found — creating private repo with wiki + issues enabled..."
  gh repo create "$ORG/$REPO" \
    --private \
    --description "Tickets and wiki for $TITLE" \
    --add-readme \
    --enable-wiki=true \
    --enable-issues=true >/dev/null
fi

echo "Creating Project v2 '$TITLE' under $ORG..."
PROJECT_NUMBER=$(gh project create --owner "$ORG" --title "$TITLE" --format json | jq -r '.number')
PROJECT_ID=$(gh project view "$PROJECT_NUMBER" --owner "$ORG" --format json | jq -r '.id')
echo "  project #$PROJECT_NUMBER  id=$PROJECT_ID"

echo "Adding custom fields..."
# Sprint (iteration) — only if sprint_days > 0
if [ "$SPRINT_DAYS" -gt 0 ]; then
  gh project field-create "$PROJECT_NUMBER" --owner "$ORG" \
    --name "Sprint" --data-type "ITERATION" >/dev/null
fi

# Points (number)
gh project field-create "$PROJECT_NUMBER" --owner "$ORG" \
  --name "Points" --data-type "NUMBER" >/dev/null

# Type (single select)
gh project field-create "$PROJECT_NUMBER" --owner "$ORG" \
  --name "Type" --data-type "SINGLE_SELECT" \
  --single-select-options "feature,bug,spike,chore" >/dev/null

echo "Creating labels in $ORG/$REPO..."
for label in "needs-shaping:#fbca04:Needs the PO to run /shape" \
             "shaped:#0e8a16:Passed Shape Up + Kid-Test validation" \
             "blocked:#b60205:Has an open blocker"; do
  IFS=':' read -r name color desc <<< "$label"
  gh label create "$name" --repo "$ORG/$REPO" --color "${color#\#}" --description "$desc" 2>/dev/null || \
    gh label edit "$name" --repo "$ORG/$REPO" --color "${color#\#}" --description "$desc"
done

echo "Fetching field IDs..."
FIELDS_JSON=$(gh project field-list "$PROJECT_NUMBER" --owner "$ORG" --format json)

extract_field_id() {
  echo "$FIELDS_JSON" | jq -r --arg n "$1" '.fields[] | select(.name==$n) | .id'
}
extract_option_id() {
  echo "$FIELDS_JSON" | jq -r --arg n "$1" --arg o "$2" \
    '.fields[] | select(.name==$n) | .options[] | select(.name==$o) | .id'
}

STATUS_FIELD=$(extract_field_id "Status")
POINTS_FIELD=$(extract_field_id "Points")
TYPE_FIELD=$(extract_field_id "Type")
SPRINT_FIELD=$(extract_field_id "Sprint" || true)

echo "Writing IDs to $CTX_FILE..."
cat >> "$CTX_FILE" <<EOF

## Field IDs (auto-populated $(date -u +%Y-%m-%dT%H:%M:%SZ))

\`\`\`yaml
project_id:    $PROJECT_ID
project_number: $PROJECT_NUMBER

fields:
  status:
    field_id: $STATUS_FIELD
    options:
      backlog:     $(extract_option_id "Status" "Backlog")
      ready:       $(extract_option_id "Status" "Ready")
      in_progress: $(extract_option_id "Status" "In Progress")
      in_review:   $(extract_option_id "Status" "In Review")
      done:        $(extract_option_id "Status" "Done")
  points:
    field_id: $POINTS_FIELD
  type:
    field_id: $TYPE_FIELD
    options:
      feature: $(extract_option_id "Type" "feature")
      bug:     $(extract_option_id "Type" "bug")
      spike:   $(extract_option_id "Type" "spike")
      chore:   $(extract_option_id "Type" "chore")
  sprint:
    field_id: ${SPRINT_FIELD:-null}
\`\`\`
EOF

echo
echo "Done."
echo "  Project: https://github.com/orgs/$ORG/projects/$PROJECT_NUMBER"
echo "  Repo:    https://github.com/$ORG/$REPO"
