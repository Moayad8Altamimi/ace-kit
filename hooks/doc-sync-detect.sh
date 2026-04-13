#!/bin/bash
# doc-sync-detect — fires after tool use, checks if structural files changed
# If a structural change is detected, injects a message into Claude's context
# triggering the doc-sync skill. Zero tokens for the detection itself.
set -euo pipefail

# Read the tool result from stdin (Claude Code hook protocol)
INPUT=$(cat)

# Only check after Write, Edit, or Bash tool calls
TOOL_NAME=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null || echo "")

if [[ "$TOOL_NAME" != "Write" && "$TOOL_NAME" != "Edit" && "$TOOL_NAME" != "Bash" ]]; then
  exit 0
fi

# Extract the file path from tool input (works with or without git)
FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
ti = d.get('tool_input', {})
print(ti.get('file_path', ''))
" 2>/dev/null || echo "")

# If a doc file was just edited, clear the sync-needed flag and exit
if [[ -n "$FILE_PATH" ]]; then
  case "$FILE_PATH" in
    */CLAUDE.md|*/docs/*|*/adr/*)
      # Log correction if we're clearing a block
      if [ -f /tmp/doc-sync-needed ]; then
        BLOCKED_TRIGGERS=$(cat /tmp/doc-sync-needed 2>/dev/null || echo "")
        BLOCKED_AT=$(stat -f %Sm -t '%Y-%m-%dT%H:%M:%S' /tmp/doc-sync-needed 2>/dev/null || \
                     stat -c %y /tmp/doc-sync-needed 2>/dev/null | cut -d. -f1 || echo "")
        python3 -c "
import json
from datetime import datetime, timezone
entry = {'type': 'correction', 'triggers': '''$BLOCKED_TRIGGERS'''.strip(), 'blocked_at': '$BLOCKED_AT', 'file': '$FILE_PATH', 'timestamp': datetime.now(timezone.utc).isoformat()}
with open('.ace-history.jsonl', 'a') as f:
    f.write(json.dumps(entry) + '\n')
" 2>/dev/null || true
      fi
      rm -f /tmp/doc-sync-needed
      exit 0
      ;;
  esac
fi

TRIGGERS=""

# ── Direct check: does the file path itself match a trigger pattern? ──
# This works even without git.
if [[ -n "$FILE_PATH" ]]; then
  FNAME=$(basename "$FILE_PATH")
  FDIR="$FILE_PATH"

  # Dependency files
  case "$FNAME" in
    requirements.txt|pyproject.toml|package.json|Cargo.toml|go.mod|Pipfile|Pipfile.lock)
      TRIGGERS="$TRIGGERS dependency-changed" ;;
  esac

  # New files in key directories
  case "$FDIR" in
    *routes/*|*api/*|*models/*|*services/*|*lib/*)
      TRIGGERS="$TRIGGERS new-module-added" ;;
  esac

  # Migration files
  case "$FDIR" in
    *migrations/*|*alembic/*)
      TRIGGERS="$TRIGGERS migration-created" ;;
  esac

  # Config files
  case "$FNAME" in
    .env.example|docker-compose.yml|docker-compose.yaml)
      TRIGGERS="$TRIGGERS config-changed" ;;
  esac
  case "$FDIR" in
    *config.*|*settings.*)
      TRIGGERS="$TRIGGERS config-changed" ;;
  esac
fi

# ── Git check: also scan for broader changes (catches Bash tool edits) ──
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  EMPTY_TREE="4b825dc642cb6eb9a060e54bf899d15d4a18e519"
  if git rev-parse HEAD >/dev/null 2>&1; then
    DIFF_REF="HEAD"
  else
    DIFF_REF="$EMPTY_TREE"
  fi

  CHANGED=$(git diff --name-only "$DIFF_REF" 2>/dev/null || echo "")
  STAGED=$(git diff --cached --name-only 2>/dev/null || echo "")
  UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null || echo "")
  ALL_CHANGES="$CHANGED $STAGED $UNTRACKED"

  # Only check patterns not already triggered by direct check
  [[ "$TRIGGERS" != *"dependency-changed"* ]] && \
    echo "$ALL_CHANGES" | grep -qE '(requirements\.txt|pyproject\.toml|package\.json|Cargo\.toml|go\.mod|Pipfile)' && \
    TRIGGERS="$TRIGGERS dependency-changed"

  [[ "$TRIGGERS" != *"new-module-added"* ]] && {
    NEW_FILES=$(git diff --name-only --diff-filter=A "$DIFF_REF" 2>/dev/null || echo "")
    NEW_FILES="$NEW_FILES $UNTRACKED"
    echo "$NEW_FILES" | grep -qE '(routes/|api/|models/|services/|lib/)' && \
      TRIGGERS="$TRIGGERS new-module-added"
  }

  [[ "$TRIGGERS" != *"migration-created"* ]] && \
    echo "$ALL_CHANGES" | grep -qE '(migrations/|alembic/)' && \
    TRIGGERS="$TRIGGERS migration-created"

  [[ "$TRIGGERS" != *"config-changed"* ]] && \
    echo "$ALL_CHANGES" | grep -qE '(\.env\.example|config\.|settings\.|docker-compose)' && \
    TRIGGERS="$TRIGGERS config-changed"
fi

# If any triggers fired, create the sync-needed flag, log, and notify
if [ -n "$TRIGGERS" ]; then
  echo "$TRIGGERS" > /tmp/doc-sync-needed
  # Log drift event to history
  python3 -c "
import json
from datetime import datetime, timezone
entry = {'type': 'drift', 'triggers': '''$TRIGGERS'''.strip(), 'timestamp': datetime.now(timezone.utc).isoformat()}
with open('.ace-history.jsonl', 'a') as f:
    f.write(json.dumps(entry) + '\n')
" 2>/dev/null || true
  echo "doc-sync-triggered:$TRIGGERS"
fi
