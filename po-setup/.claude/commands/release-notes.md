---
description: Draft release notes from merged PRs since last tag
---

# /release-notes

Generate human-readable release notes. Output is a draft GitHub release.

## Steps

1. Find the last release tag:
   ```bash
   LAST_TAG=$(gh release list --limit 1 --json tagName --jq '.[0].tagName')
   ```

2. List merged PRs since then:
   ```bash
   gh pr list --state merged --search "merged:>=$(gh release view $LAST_TAG --json publishedAt --jq '.publishedAt' | cut -d'T' -f1)" \
     --json number,title,labels,author --limit 200
   ```

3. Group by `Type` label:
   ```markdown
   # v<x.y.z>

   ## What's new
   - <plain description from PR title — third-grade English>
   - <plain description>

   ## Fixes
   - <plain description>

   ## Under the hood
   - <chores, refactors — one-liner only>

   ---
   Thanks to: @alice, @bob, @carol
   ```

4. Suggest a version number based on conventional commit prefixes (feat → minor, fix → patch, BREAKING → major).

5. Show the PO. On approval:
   ```bash
   gh release create v<x.y.z> --draft --notes-file release-notes.md
   ```

## Refuse to

- Publish (always `--draft`). PO reviews on GitHub before publishing.
- Bump to a major version without explicit confirmation.
