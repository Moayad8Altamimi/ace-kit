Run this bash script and show me the output. Do not interpret or expand — just display the results.

```bash
echo "=== PROJECT STATUS ==="
echo ""

echo "--- Structure ---"
# Show directory tree (2 levels, ignore noise)
if command -v tree &>/dev/null; then
  tree -L 2 -d --noreport -I 'node_modules|.git|dist|__pycache__|venv|.venv|.tox|.mypy_cache|.pytest_cache|build|target|.next' 2>/dev/null || true
else
  find . -maxdepth 2 -type d \
    -not -path '*/node_modules*' -not -path '*/.git*' -not -path '*/dist*' \
    -not -path '*/__pycache__*' -not -path '*/venv*' -not -path '*/.venv*' \
    -not -path '*/build*' -not -path '*/target*' -not -path '*/.next*' \
    2>/dev/null | sort | head -30
fi
echo ""

echo "--- Files ---"
TOTAL=$(find . -type f \
  -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/dist/*' \
  -not -path '*/__pycache__/*' -not -path '*/venv/*' -not -path '*/.venv/*' \
  -not -path '*/build/*' -not -path '*/target/*' -not -path '*/.next/*' \
  2>/dev/null | wc -l | tr -d ' ')
echo "Total files:  $TOTAL"

# Count by extension (top 5)
find . -type f \
  -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/dist/*' \
  -not -path '*/__pycache__/*' -not -path '*/venv/*' -not -path '*/.venv/*' \
  -not -path '*/build/*' -not -path '*/target/*' -not -path '*/.next/*' \
  2>/dev/null | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -5 | \
  while read count ext; do
    printf "  .%-10s %s\n" "$ext" "$count"
  done
echo ""

echo "--- Git ---"
if git rev-parse --is-inside-work-tree &>/dev/null; then
  BRANCH=$(git branch --show-current 2>/dev/null || echo "detached")
  COMMITS=$(git rev-list --count HEAD 2>/dev/null || echo "0")
  echo "Branch:       $BRANCH ($COMMITS commits)"
  echo ""
  git log --oneline -5 2>/dev/null || echo "(no commits)"
  echo ""
  DIRTY=$(git diff --stat 2>/dev/null | tail -1)
  STAGED=$(git diff --cached --stat 2>/dev/null | tail -1)
  UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')
  [ -n "$DIRTY" ] && echo "Unstaged:     $DIRTY"
  [ -n "$STAGED" ] && echo "Staged:       $STAGED"
  [ "$UNTRACKED" -gt 0 ] && echo "Untracked:    $UNTRACKED files"
  [ -z "$DIRTY" ] && [ -z "$STAGED" ] && [ "$UNTRACKED" -eq 0 ] && echo "Working tree:  clean"
else
  echo "(not a git repository)"
fi
echo ""

echo "--- Tests ---"
if [ -f pyproject.toml ] || [ -f pytest.ini ] || [ -f setup.cfg ] || [ -f tox.ini ]; then
  TEST_COUNT=$(find . -name 'test_*.py' -o -name '*_test.py' 2>/dev/null | wc -l | tr -d ' ')
  echo "Framework:    pytest"
  echo "Test files:   $TEST_COUNT"
elif [ -f package.json ]; then
  TEST_COUNT=$(find . -path '*/node_modules' -prune -o \( -name '*.test.*' -o -name '*.spec.*' \) -print 2>/dev/null | wc -l | tr -d ' ')
  RUNNER=$(python3 -c "import json; d=json.load(open('package.json')); print(next((k for k in ['jest','vitest','mocha','ava'] if k in d.get('devDependencies',{})), 'npm test'))" 2>/dev/null || echo "npm test")
  echo "Framework:    $RUNNER"
  echo "Test files:   $TEST_COUNT"
elif [ -f Cargo.toml ]; then
  TEST_COUNT=$(grep -r '#\[test\]' src/ tests/ 2>/dev/null | wc -l | tr -d ' ')
  echo "Framework:    cargo test"
  echo "Test fns:     $TEST_COUNT"
elif [ -f go.mod ]; then
  TEST_COUNT=$(find . -name '*_test.go' 2>/dev/null | wc -l | tr -d ' ')
  echo "Framework:    go test"
  echo "Test files:   $TEST_COUNT"
else
  echo "(no test framework detected)"
fi
echo ""

echo "--- ace-kit ---"
if [ -f .ace-stats.json ]; then
  python3 -c "
import json
d = json.load(open('.ace-stats.json'))
print(f\"Bash ops:      {d.get('bash_ops', 0)} (zero-token operations)\")
detail = d.get('bash_ops_detail', [])
if detail:
  for item in detail[-5:]:
    print(f'  · {item}')
print(f\"Skills loaded: {d.get('skills_loaded', 0)}/{d.get('skills_available', '?')}\")
print(f\"Doc syncs:     {d.get('doc_syncs', 0)}\")
print(f\"Doctor score:  {d.get('doctor_score', '—')}\")
" 2>/dev/null || echo "(stats file unreadable)"
else
  echo "(no .ace-stats.json — run /ace_bootstrap or /ace_init first)"
fi
echo ""

if [ -f CLAUDE.md ]; then
  CL_LINES=$(wc -l < CLAUDE.md | tr -d ' ')
  CL_TOKENS=$((CL_LINES * 40))
  echo "CLAUDE.md:     $CL_LINES lines (~${CL_TOKENS} tokens)"
else
  echo "CLAUDE.md:     not found"
fi

SKILLS_DIR="$HOME/.claude/skills"
if [ -d "$SKILLS_DIR" ]; then
  SKILL_COUNT=$(find "$SKILLS_DIR" -maxdepth 2 -name 'SKILL.md' 2>/dev/null | wc -l | tr -d ' ')
  echo "Skills:        $SKILL_COUNT installed"
fi

ADR_DIR=""
for d in docs/adr docs/architecture/decisions docs/decisions; do
  [ -d "$d" ] && ADR_DIR="$d" && break
done
if [ -n "$ADR_DIR" ]; then
  ADR_COUNT=$(find "$ADR_DIR" -name '[0-9]*.md' 2>/dev/null | wc -l | tr -d ' ')
  echo "ADRs:          $ADR_COUNT in $ADR_DIR"
fi
echo ""

echo "--- Checkpoint ---"
if [ -f .checkpoint.md ]; then
  head -5 .checkpoint.md
  CK_LINES=$(wc -l < .checkpoint.md | tr -d ' ')
  [ "$CK_LINES" -gt 5 ] && echo "  ... ($CK_LINES lines total)"
else
  echo "(no checkpoint)"
fi

# ── First-run guidance ──
if [ ! -f CLAUDE.md ] && [ ! -f .ace-stats.json ]; then
  echo ""
  echo "╭─────────────────────────────────────────────╮"
  echo "│  Looks like ace-kit isn't set up here yet.   │"
  echo "│                                              │"
  echo "│  Next steps:                                 │"
  echo "│    /ace_bootstrap  (existing project)        │"
  echo "│    /ace_init       (new project)             │"
  echo "│    /ace_help       (learn more)              │"
  echo "╰─────────────────────────────────────────────╯"
fi
```
