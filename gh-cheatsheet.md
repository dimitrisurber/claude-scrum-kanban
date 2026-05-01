# `gh` cheatsheet

Every GitHub mutation Claude makes goes through one of these calls. Copy-pasteable. Auditable.

## Discover the project's field IDs (run once at setup)

```bash
gh project field-list <project-number> --owner <org> --format json
```

Save the output. The numeric/option IDs go into `po-setup/.claude/CLAUDE.md`.

## Read state

```bash
# All issues in the project
gh project item-list <project-number> --owner <org> --format json --limit 200

# One issue (full body + comments)
gh issue view <#> --json number,title,body,labels,assignees,comments,state

# Open PRs
gh pr list --json number,title,headRefName,author,reviews,mergeable

# Recent commits on a branch
gh api repos/<org>/<repo>/commits?sha=<branch>&per_page=20

# Issues with a label
gh issue list --label needs-shaping --json number,title,body
```

## Mutate ticket content

```bash
# Replace issue body (used by /shape)
gh issue edit <#> --body-file new-body.md

# Add a label
gh issue edit <#> --add-label shaped

# Remove a label
gh issue edit <#> --remove-label needs-shaping

# Comment
gh issue comment <#> --body "..."
```

## Mutate project fields

```bash
# Set a single-select field (e.g. Status, Type)
gh project item-edit \
  --id <item-id> \
  --field-id <field-id> \
  --project-id <project-id> \
  --single-select-option-id <option-id>

# Set a number field (e.g. Points)
gh project item-edit \
  --id <item-id> \
  --field-id <field-id> \
  --project-id <project-id> \
  --number <value>

# Set an iteration field (e.g. Sprint)
gh project item-edit \
  --id <item-id> \
  --field-id <field-id> \
  --project-id <project-id> \
  --iteration-id <iteration-id>
```

## Velocity / reporting

```bash
# Closed issues from the last sprint, with Points
gh project item-list <project-number> --owner <org> --format json \
  | jq '.items[] | select(.status=="Done") | {n: .content.number, p: .points, sprint: .sprint}'

# PR review latency
gh pr list --state merged --json number,createdAt,mergedAt,reviews --limit 50
```

## Releases

```bash
# Last tag
gh release list --limit 1

# PRs merged since last tag
gh pr list --state merged --search "merged:>=<date>" --json number,title,labels,author

# Create draft release
gh release create v<x.y.z> --draft --notes-file notes.md
```

## Tips

- Always pipe to `jq` for parsing — never grep on JSON.
- Cache the project ID and field IDs in `CLAUDE.md`. Don't look them up on every call.
- Use `--limit` aggressively. The default cap is low; the max is 1000.
- For batch operations, fetch once, then loop locally — don't re-query per item.
