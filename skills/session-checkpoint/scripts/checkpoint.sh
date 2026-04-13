#!/bin/bash
# Session checkpoint — captures project state mechanically
set -euo pipefail

echo "## Last session: $(date '+%Y-%m-%d %H:%M')"
echo ""

HAS_GIT=false
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && HAS_GIT=true

echo "### Recent changes"
if [ "$HAS_GIT" = true ]; then
  git log --oneline -5 2>/dev/null || echo "- (no commits yet)"
else
  echo "- (no git repo — run 'git init' to enable change tracking)"
fi
echo ""

echo "### Modified files (uncommitted)"
if [ "$HAS_GIT" = true ]; then
  DIRTY=$(git diff --name-only 2>/dev/null)
  [ -n "$DIRTY" ] && echo "$DIRTY" || echo "- (clean)"
else
  echo "- (no git repo — cannot detect changes)"
fi
echo ""

echo "### Staged files"
if [ "$HAS_GIT" = true ]; then
  STAGED=$(git diff --cached --name-only 2>/dev/null)
  [ -n "$STAGED" ] && echo "$STAGED" || echo "- (none)"
else
  echo "- (no git repo)"
fi
echo ""

echo "### TODOs in codebase"
grep -rn 'TODO\|FIXME\|HACK\|XXX' \
  --include='*.py' --include='*.ts' --include='*.js' --include='*.tsx' --include='*.jsx' \
  --include='*.rs' --include='*.go' --include='*.java' --include='*.rb' --include='*.sh' \
  . 2>/dev/null | \
  grep -v node_modules | grep -v __pycache__ | grep -v '.git/' | head -10 || echo "- (none found)"
echo ""

echo "### Done"
echo "- (fill in: what was completed this session)"
echo ""
echo "### In progress"
echo "- (fill in: what's unfinished)"
echo ""
echo "### Pending"
echo "- (fill in: what's next)"
