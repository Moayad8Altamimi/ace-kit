#!/bin/bash
# config-doctor — deterministic health scoring, zero LLM tokens
set -euo pipefail

SCORE=100
ISSUES=""
CLAUDE_DIR="$HOME/.claude"

echo "=== CONFIG DOCTOR ==="
echo ""

# ── CLAUDE.md checks ──
echo "--- CLAUDE.md ---"
if [ -f "CLAUDE.md" ]; then
  echo "✓ CLAUDE.md found"
  LINES=$(wc -l < CLAUDE.md)
  TOKENS=$((LINES * 40))  # rough estimate: ~40 tokens per line
  echo "Lines: $LINES (target: <50)"
  echo "Est. tokens: ~$TOKENS (target: <2000)"
  
  if [ "$LINES" -gt 150 ]; then
    SCORE=$((SCORE - 20))
    ISSUES="$ISSUES\n✗ CLAUDE.md is $LINES lines — critically bloated (target: <50)"
  elif [ "$LINES" -gt 80 ]; then
    SCORE=$((SCORE - 10))
    ISSUES="$ISSUES\n⚠ CLAUDE.md is $LINES lines — getting bloated (target: <50)"
  else
    echo "✓ Size healthy"
  fi
  
  # Check for key sections
  grep -qi '## stack\|## tech\|## dependencies' CLAUDE.md 2>/dev/null && \
    echo "✓ Has stack section" || { SCORE=$((SCORE - 5)); ISSUES="$ISSUES\n⚠ Missing stack section"; }
  grep -qi '## decision\|## adr\|## constraint' CLAUDE.md 2>/dev/null && \
    echo "✓ Has decisions/constraints" || { SCORE=$((SCORE - 5)); ISSUES="$ISSUES\n⚠ Missing decisions section"; }
  grep -qi '## file map\|## entry\|## structure' CLAUDE.md 2>/dev/null && \
    echo "✓ Has file map/structure" || { SCORE=$((SCORE - 3)); ISSUES="$ISSUES\n⚠ Missing file map section"; }
  grep -qi '## compact\|compacting\|when compacting' CLAUDE.md 2>/dev/null && \
    echo "✓ Has compact instructions" || { SCORE=$((SCORE - 3)); ISSUES="$ISSUES\n⚠ Missing compact instructions (add: what to preserve during compaction)"; }
  
  # Check for stale file references
  while IFS= read -r ref; do
    [ -n "$ref" ] && [ ! -e "$ref" ] && {
      SCORE=$((SCORE - 3))
      ISSUES="$ISSUES\n⚠ CLAUDE.md references '$ref' which doesn't exist"
    }
  done < <(grep -oE '[a-zA-Z0-9_/.-]+\.(py|ts|js|rs|go|md)' CLAUDE.md 2>/dev/null | sort -u | head -20)
  
  # Duplicate lines
  DUPES=$(sort CLAUDE.md | uniq -d | wc -l)
  [ "$DUPES" -gt 0 ] && { SCORE=$((SCORE - 5)); ISSUES="$ISSUES\n⚠ $DUPES duplicate lines in CLAUDE.md"; }
else
  SCORE=$((SCORE - 25))
  ISSUES="$ISSUES\n✗ No CLAUDE.md found in project root (-25 points)"
  ISSUES="$ISSUES\n  → Fix: run /ace_bootstrap to generate one automatically"
fi

echo ""

# ── Skills checks ──
echo "--- Skills ---"
SKILL_COUNT=0
INVALID_SKILLS=""
if [ -d "$CLAUDE_DIR/skills" ]; then
  for skill_dir in "$CLAUDE_DIR/skills"/*/; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    SKILL_COUNT=$((SKILL_COUNT + 1))
    # Check YAML frontmatter
    head -1 "$skill_dir/SKILL.md" | grep -q '^---' || \
      INVALID_SKILLS="$INVALID_SKILLS $(basename "$skill_dir")"
  done
  echo "Installed: $SKILL_COUNT skills"
  [ -n "$INVALID_SKILLS" ] && {
    SCORE=$((SCORE - 5))
    ISSUES="$ISSUES\n⚠ Skills missing YAML frontmatter (not agentskills.io compatible):$INVALID_SKILLS"
  } || echo "✓ All skills have valid frontmatter"
else
  SCORE=$((SCORE - 10))
  ISSUES="$ISSUES\n✗ No skills directory at $CLAUDE_DIR/skills/"
  ISSUES="$ISSUES\n  → Fix: run bash install.sh from the ace-kit directory"
fi

echo ""

# ── Hooks checks ──
echo "--- Hooks ---"
HOOK_COUNT=0
if [ -d "$CLAUDE_DIR/hooks" ]; then
  for hook in "$CLAUDE_DIR/hooks"/*.sh; do
    [ -f "$hook" ] || continue
    HOOK_COUNT=$((HOOK_COUNT + 1))
    [ -x "$hook" ] || { SCORE=$((SCORE - 3)); ISSUES="$ISSUES\n⚠ Hook not executable: $(basename "$hook")"; }
  done
  echo "Installed: $HOOK_COUNT hooks"
else
  echo "No hooks directory"
fi

echo ""

# ── Project health ──
echo "--- Project ---"
[ -f ".claudeignore" ] && echo "✓ .claudeignore exists" || {
  SCORE=$((SCORE - 5)); ISSUES="$ISSUES\n⚠ No .claudeignore — build artifacts may bloat indexing\n  → Fix: run /ace_bootstrap to auto-generate one from .gitignore"; }

if [ -f ".checkpoint.md" ]; then
  CKPT_AGE=$(( ( $(date +%s) - $(stat -c %Y .checkpoint.md 2>/dev/null || stat -f %m .checkpoint.md 2>/dev/null || echo 0) ) / 86400 ))
  [ "$CKPT_AGE" -lt 7 ] && echo "✓ Checkpoint: ${CKPT_AGE}d old (fresh)" || {
    ISSUES="$ISSUES\n⚠ Checkpoint is ${CKPT_AGE} days old (stale)"; }
else
  echo "  No checkpoint file (optional)"
fi

[ -d "docs/adr" ] || [ -d "docs/architecture/decisions" ] && \
  echo "✓ ADR directory exists" || echo "  No ADR directory (recommended: docs/adr/)"

echo ""

# ── Fingerprint drift detection ──
echo "--- Drift check ---"
if [ -f "CLAUDE.md" ]; then
  CLAUDE_CONTENT=$(cat CLAUDE.md)
  DRIFT_FOUND=""

  # Check: dependencies mentioned in dep files but missing from CLAUDE.md
  for depfile in requirements.txt pyproject.toml package.json Cargo.toml go.mod; do
    [ -f "$depfile" ] || continue
    case "$depfile" in
      requirements.txt)
        # Check top-level packages (not pinned versions, not comments)
        while IFS= read -r pkg; do
          pkg_name=$(echo "$pkg" | sed 's/[>=<~!].*//' | sed 's/#.*//' | tr -d '[:space:]')
          [ -z "$pkg_name" ] && continue
          [[ "$pkg_name" == -* ]] && continue
          # Only flag major frameworks/databases, not every tiny package
          case "$pkg_name" in
            fastapi|django|flask|sqlalchemy|celery|redis|pydantic|numpy|pandas|torch|tensorflow)
              echo "$CLAUDE_CONTENT" | grep -qi "$pkg_name" || {
                DRIFT_FOUND="$DRIFT_FOUND\n⚠ DRIFT: $pkg_name in $depfile but not in CLAUDE.md"
                SCORE=$((SCORE - 2))
              }
              ;;
          esac
        done < "$depfile"
        ;;
      package.json)
        # Check key frameworks in dependencies
        for fw in react next vue angular express nestjs; do
          grep -q "\"$fw\"" "$depfile" 2>/dev/null && {
            echo "$CLAUDE_CONTENT" | grep -qi "$fw" || {
              DRIFT_FOUND="$DRIFT_FOUND\n⚠ DRIFT: $fw in $depfile but not in CLAUDE.md"
              SCORE=$((SCORE - 2))
            }
          }
        done
        ;;
    esac
  done

  # Check: docker/deployment config exists but CLAUDE.md doesn't mention deployment
  if [ -f "docker-compose.yml" ] || [ -f "Dockerfile" ] || [ -f ".github/workflows/"*.yml ] 2>/dev/null; then
    echo "$CLAUDE_CONTENT" | grep -qi 'docker\|deploy\|infrastructure\|aws\|gcp\|azure' || {
      DRIFT_FOUND="$DRIFT_FOUND\n⚠ DRIFT: deployment config found but CLAUDE.md has no infrastructure section"
      SCORE=$((SCORE - 2))
    }
  fi

  # Check: key directories exist but not in file map
  for dir in routes api models services lib migrations; do
    find . -maxdepth 3 -type d -name "$dir" 2>/dev/null | grep -q . && {
      echo "$CLAUDE_CONTENT" | grep -qi "$dir" || {
        DRIFT_FOUND="$DRIFT_FOUND\n⚠ DRIFT: $dir/ directory exists but not in CLAUDE.md file map"
        SCORE=$((SCORE - 1))
      }
    }
  done

  if [ -n "$DRIFT_FOUND" ]; then
    echo "Drift detected between codebase and CLAUDE.md:"
    echo -e "$DRIFT_FOUND"
    ISSUES="$ISSUES$DRIFT_FOUND"
  else
    echo "✓ CLAUDE.md matches codebase fingerprint"
  fi
else
  echo "  (skipped — no CLAUDE.md)"
fi

# ── Log score to history ──
python3 -c "
import json
from datetime import datetime, timezone
entry = {'type': 'doctor', 'score': $SCORE, 'timestamp': datetime.now(timezone.utc).isoformat()}
with open('.ace-history.jsonl', 'a') as f:
    f.write(json.dumps(entry) + '\n')
" 2>/dev/null || true

echo ""
echo "=== SCORE: $SCORE/100 ==="
if [ -n "$ISSUES" ]; then
  echo ""
  echo "Issues:"
  echo -e "$ISSUES"
fi
echo ""
if [ "$SCORE" -ge 90 ]; then
  echo "✓ Excellent — your context setup is clean and current."
elif [ "$SCORE" -ge 70 ]; then
  echo "Good, but some issues to fix. See the → Fix hints above."
elif [ "$SCORE" -ge 50 ]; then
  echo "Needs attention. Fix the issues above to get better AI results."
else
  echo "Setup incomplete. Run /ace_bootstrap to get started, or /ace_help for guidance."
fi
