#!/bin/bash
# doc-sync-guard — PreToolUse hook
# BLOCKS code edits when /tmp/doc-sync-needed exists.
# Only allows edits to doc files (CLAUDE.md, docs/, adr/) to pass through.
# This forces documentation to be updated before more code is written.
#
# How it works:
#   1. doc-sync-detect.sh (PostToolUse) detects structural changes and
#      writes the trigger to /tmp/doc-sync-needed
#   2. This hook (PreToolUse) blocks further code edits until a doc file
#      is edited — then doc-sync-detect.sh clears the flag
#
# The result: you can't keep coding without updating docs first.
set -euo pipefail

# If no sync needed, allow everything
if [ ! -f /tmp/doc-sync-needed ]; then
  exit 0
fi

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null || echo "")

# Allow read-only tools — you need to read files to update docs
if [[ "$TOOL_NAME" == "Read" || "$TOOL_NAME" == "Grep" || "$TOOL_NAME" == "Glob" ]]; then
  exit 0
fi

# For Edit/Write — allow if targeting a doc file
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
ti = d.get('tool_input', {})
print(ti.get('file_path', ''))
" 2>/dev/null || echo "")

if [[ -n "$FILE_PATH" ]]; then
  case "$FILE_PATH" in
    */CLAUDE.md|*/docs/*|*/adr/*|*/.claude/hooks/*|*/.claude/settings*)
      # Doc, hook, or settings file — allow
      exit 0
      ;;
  esac
fi

# For Bash — allow git, read-only, and test commands
if [[ "$TOOL_NAME" == "Bash" ]]; then
  COMMAND=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
ti = d.get('tool_input', {})
print(ti.get('command', ''))
" 2>/dev/null || echo "")

  case "$COMMAND" in
    git*|ls*|cat*|head*|tail*|rm*doc-sync*|echo*|which*|python3\ -m\ pytest*|pytest*|npm\ test*)
      exit 0
      ;;
  esac
fi

TRIGGERS=$(cat /tmp/doc-sync-needed)
echo "BLOCKED: Structural changes detected ($TRIGGERS) — update docs first." >&2
echo "" >&2
echo "  Edit one of these to unblock:" >&2
echo "    - CLAUDE.md (update stack/file map/decisions)" >&2
echo "    - docs/ files (architecture, ADRs, etc.)" >&2
echo "    - /ace_adr if an architecture decision was made" >&2
echo "" >&2
echo "  The block clears automatically when you edit a doc file." >&2
exit 2
