#!/bin/bash
# list.sh — List all ADRs with number, title, and status
# Zero LLM tokens: purely deterministic
set -euo pipefail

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
  echo "Run /ace_bootstrap or create docs/adr/ manually"
  exit 0
fi

echo "=== ADRs in $ADR_DIR ==="
echo ""

COUNT=0
for adr_file in "$ADR_DIR"/[0-9]*.md; do
  [ -f "$adr_file" ] || continue
  COUNT=$((COUNT + 1))

  # Extract title from first heading
  title=$(grep -m1 "^# " "$adr_file" | sed 's/^# //')

  # Extract status
  status=$(grep -i "^## Status" -A 1 "$adr_file" | tail -1 | sed 's/^[[:space:]]*//')

  # Format: number padded, title, status
  printf "  %-50s  [%s]\n" "$title" "$status"
done

if [ "$COUNT" -eq 0 ]; then
  echo "  (no ADRs found)"
fi

echo ""
echo "Total: $COUNT ADRs"
