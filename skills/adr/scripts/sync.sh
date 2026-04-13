#!/bin/bash
# sync.sh — Sync ADR one-liners into CLAUDE.md Decisions section
# Zero LLM tokens: purely deterministic
set -euo pipefail

CLAUDE_MD="CLAUDE.md"

if [ ! -f "$CLAUDE_MD" ]; then
  echo "No CLAUDE.md found — cannot sync ADR summaries"
  exit 1
fi

# Find ADR directory
ADR_DIR=""
for candidate in docs/adr docs/architecture/decisions docs/decisions; do
  if [ -d "$candidate" ]; then
    ADR_DIR="$candidate"
    break
  fi
done

if [ -z "$ADR_DIR" ]; then
  echo "No ADR directory found"
  exit 1
fi

# Collect one-liners from all non-superseded ADRs
SUMMARIES=""
for adr_file in "$ADR_DIR"/[0-9]*.md; do
  [ -f "$adr_file" ] || continue

  # Skip superseded ADRs
  status=$(grep -i "^## Status" -A 1 "$adr_file" | tail -1 | tr -d '[:space:]')
  if echo "$status" | grep -qi "superseded"; then
    continue
  fi

  # Extract the CLAUDE.md summary line
  summary=$(sed -n '/^## CLAUDE.md summary/,/^## /{ /^## /d; /^$/d; p; }' "$adr_file" | head -1)
  # Strip backtick wrapping if present
  summary=$(echo "$summary" | sed 's/^`//; s/`$//')

  if [ -n "$summary" ]; then
    SUMMARIES="$SUMMARIES
$summary"
  fi
done

if [ -z "$SUMMARIES" ]; then
  echo "No ADR summaries to sync"
  exit 0
fi

# Check if Decisions section exists
if grep -q "^## Decisions" "$CLAUDE_MD"; then
  # Find the line range of the Decisions section
  START=$(grep -n "^## Decisions" "$CLAUDE_MD" | head -1 | cut -d: -f1)
  # Find the next section header after Decisions
  END=$(awk "NR>$START && /^## /{print NR; exit}" "$CLAUDE_MD")

  if [ -z "$END" ]; then
    # Decisions is the last section — replace from START to EOF
    END=$(($(wc -l < "$CLAUDE_MD") + 1))
  fi

  # Build the new Decisions section
  NEW_SECTION="## Decisions"
  while IFS= read -r line; do
    [ -n "$line" ] && NEW_SECTION="$NEW_SECTION
$line"
  done <<< "$SUMMARIES"

  # Replace the section: keep everything before START, insert new section, keep everything from END
  {
    head -n "$((START - 1))" "$CLAUDE_MD"
    echo "$NEW_SECTION"
    echo ""
    tail -n "+$END" "$CLAUDE_MD"
  } > "$CLAUDE_MD.tmp"
  mv "$CLAUDE_MD.tmp" "$CLAUDE_MD"
else
  # Append Decisions section before Constraints or at end
  if grep -q "^## Constraints" "$CLAUDE_MD"; then
    LINE=$(grep -n "^## Constraints" "$CLAUDE_MD" | head -1 | cut -d: -f1)
    {
      head -n "$((LINE - 1))" "$CLAUDE_MD"
      echo "## Decisions"
      echo "$SUMMARIES" | while IFS= read -r line; do [ -n "$line" ] && echo "$line"; done
      echo ""
      tail -n "+$LINE" "$CLAUDE_MD"
    } > "$CLAUDE_MD.tmp"
    mv "$CLAUDE_MD.tmp" "$CLAUDE_MD"
  else
    {
      echo ""
      echo "## Decisions"
      echo "$SUMMARIES" | while IFS= read -r line; do [ -n "$line" ] && echo "$line"; done
    } >> "$CLAUDE_MD"
  fi
fi

echo "Synced ADR summaries to CLAUDE.md"
