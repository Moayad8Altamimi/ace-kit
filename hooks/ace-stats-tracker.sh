#!/bin/bash
# ace-stats-tracker — updates .ace-stats.json on relevant events
# Triggered by PostToolUse hook. Tracks bash ops and skill activations.
# Cost: 0 tokens (pure file I/O)
set -euo pipefail

ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
STATS="$ROOT/.ace-stats.json"

# Initialize stats file if it doesn't exist
if [ ! -f "$STATS" ]; then
  cat > "$STATS" << 'INIT'
{
  "session_start": "",
  "bash_ops": 0,
  "bash_ops_detail": [],
  "skills_loaded": 0,
  "skills_available": 11,
  "doc_syncs": 0,
  "corrections": 0,
  "doctor_score": null
}
INIT
  # Set session start time
  python3 -c "
import json
from datetime import datetime, timezone
d = json.load(open('$STATS'))
d['session_start'] = datetime.now(timezone.utc).isoformat()
json.dump(d, open('$STATS', 'w'), indent=2)
" 2>/dev/null
fi

# Read hook input to determine what happened
INPUT=$(cat 2>/dev/null || echo "")
TOOL_NAME=$(echo "$INPUT" | python3 -c "
import sys, json
try:
  d = json.load(sys.stdin)
  print(d.get('tool_name', ''))
except:
  print('')
" 2>/dev/null || echo "")

# Track bash tool invocations that match ace-kit commands
if [ "$TOOL_NAME" = "Bash" ]; then
  COMMAND=$(echo "$INPUT" | python3 -c "
import sys, json
try:
  d = json.load(sys.stdin)
  cmd = d.get('tool_input', {}).get('command', '')
  print(cmd[:80])
except:
  print('')
" 2>/dev/null || echo "")

  # Check if this bash call is an ace-kit operation
  IS_ACE_OP=false
  case "$COMMAND" in
    *scan.sh*|*doctor.sh*|*checkpoint.sh*|*statusline-segment*) IS_ACE_OP=true ;;
    *"grep -rn"*TODO*|*"grep -rn"*FIXME*) IS_ACE_OP=true ;;
    *mypy*|*pytest*|*pyright*|*"cargo check"*|*"cargo test"*|*"npm test"*|*"npx tsc"*) IS_ACE_OP=true ;;
  esac

  if [ "$IS_ACE_OP" = true ]; then
    python3 -c "
import json
d = json.load(open('$STATS'))
d['bash_ops'] = d.get('bash_ops', 0) + 1
detail = d.get('bash_ops_detail', [])
cmd = '''$COMMAND'''[:60]
detail.append(cmd)
d['bash_ops_detail'] = detail[-20:]  # keep last 20
json.dump(d, open('$STATS', 'w'), indent=2)
" 2>/dev/null
  fi
fi
