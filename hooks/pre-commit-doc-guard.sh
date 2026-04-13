#!/bin/bash
# pre-commit-doc-guard — nudge (not blocker) when large commits have no doc updates
# Zero tokens. Just a reminder message.
set -euo pipefail

STAGED=$(git diff --cached --name-only 2>/dev/null || echo "")
FILE_COUNT=$(echo "$STAGED" | grep -c . 2>/dev/null || echo "0")

# Only trigger on commits touching 5+ files
if [ "$FILE_COUNT" -lt 5 ]; then
  exit 0
fi

# Check if any doc files are in the commit
DOC_CHANGED=$(echo "$STAGED" | grep -cE '(CLAUDE\.md|docs/|\.md$)' 2>/dev/null || echo "0")

if [ "$DOC_CHANGED" -eq 0 ]; then
  echo ""
  echo "  ℹ Large commit ($FILE_COUNT files) with no doc updates."
  echo "  Consider: does CLAUDE.md or an ADR need updating?"
  echo "  (This is a reminder, not a blocker.)"
  echo ""
fi

# Always exit 0 — this is a nudge, never blocks
exit 0
