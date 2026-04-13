#!/bin/bash
# ace-kit statusline segment — appends kit metrics to existing statusline
# Shows: bash ops count + skills loaded ratio
# Cost: 0 tokens (reads local JSON file)
set -euo pipefail

STATS=".ace-stats.json"

# If no stats file in current dir, check project root via git
if [ ! -f "$STATS" ]; then
  ROOT=$(git rev-parse --show-toplevel 2>/dev/null || echo "")
  [ -n "$ROOT" ] && [ -f "$ROOT/$STATS" ] && STATS="$ROOT/$STATS"
fi

if [ -f "$STATS" ]; then
  # Parse with python3 (available on macOS/Linux) — no pip deps
  read -r BASH_OPS SKILLS_LOADED SKILLS_AVAIL < <(python3 -c "
import json, sys
try:
  d = json.load(open('$STATS'))
  print(d.get('bash_ops', 0), d.get('skills_loaded', 0), d.get('skills_available', 11))
except:
  print(0, 0, 11)
" 2>/dev/null || echo "0 0 11")

  echo "⚡${BASH_OPS} 🃏${SKILLS_LOADED}/${SKILLS_AVAIL}"
fi
