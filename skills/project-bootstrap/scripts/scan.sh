#!/bin/bash
# project-bootstrap scanner — reads project structure, zero LLM tokens
# Outputs structured data for Claude to generate CLAUDE.md
set -euo pipefail

echo "=== STACK ==="
[ -f requirements.txt ] && echo "PYTHON_DEPS:" && head -40 requirements.txt
[ -f pyproject.toml ] && echo "PYPROJECT:" && head -50 pyproject.toml
[ -f Pipfile ] && echo "PIPFILE:" && head -30 Pipfile
[ -f package.json ] && echo "NODE_DEPS:" && python3 -c "
import json,sys
try:
  d=json.load(open('package.json'))
  for k in ['dependencies','devDependencies']:
    if k in d: print(f'{k}:',json.dumps(d[k],indent=2))
except: pass
" 2>/dev/null
[ -f Cargo.toml ] && echo "RUST_DEPS:" && head -30 Cargo.toml
[ -f go.mod ] && echo "GO_DEPS:" && head -20 go.mod
[ -f docker-compose.yml ] || [ -f docker-compose.yaml ] && echo "DOCKER: yes"
[ -f Dockerfile ] && echo "DOCKERFILE: yes"

echo ""
echo "=== STRUCTURE ==="
find . -maxdepth 3 -type f -name '*.py' -o -name '*.ts' -o -name '*.js' \
  -o -name '*.rs' -o -name '*.go' -o -name '*.java' 2>/dev/null | \
  grep -vE '(node_modules|\.git|dist|build|__pycache__|venv|\.env)' | \
  sort | head -80

echo ""
echo "=== KEY DIRECTORIES ==="
for dir in src/ app/ lib/ routes/ api/ models/ services/ tests/ docs/ migrations/; do
  [ -d "$dir" ] && echo "$dir — $(find "$dir" -maxdepth 2 -type f | wc -l | tr -d ' ') files"
done
# Also check common nested structures
for dir in backend/src/ frontend/src/ server/src/; do
  [ -d "$dir" ] && echo "$dir — $(find "$dir" -maxdepth 2 -type f | wc -l | tr -d ' ') files"
done

echo ""
echo "=== EXISTING DOCS ==="
[ -f CLAUDE.md ] && echo "CLAUDE.md: $(wc -l < CLAUDE.md) lines"
[ -f README.md ] && echo "README.md: $(wc -l < README.md) lines"
[ -f CONTRIBUTING.md ] && echo "CONTRIBUTING.md: exists"
[ -f CHANGELOG.md ] && echo "CHANGELOG.md: exists"
[ -f AGENTS.md ] && echo "AGENTS.md: exists"
[ -d docs ] && echo "DOCS_DIR:" && find docs -name '*.md' -maxdepth 3 | sort | head -30

echo ""
echo "=== ADRs ==="
find . -maxdepth 4 -name '*.md' -path '*/decisions/*' 2>/dev/null | sort | head -20
find . -maxdepth 4 -name '*.md' -path '*/adr/*' 2>/dev/null | sort | head -20

echo ""
echo "=== CONFIG ==="
[ -f .env.example ] && echo "ENV_VARS:" && grep -E '^[A-Z_]+=' .env.example 2>/dev/null | head -20
[ -f .claudeignore ] && echo "CLAUDEIGNORE: exists"
[ -f .gitignore ] && echo "GITIGNORE: exists"

echo ""
echo "=== GIT ==="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git log --oneline -5 2>/dev/null || echo "(no commits yet)"
  git remote -v 2>/dev/null | head -2 || true
else
  echo "WARNING: No git repository found."
  echo "Run 'git init' to enable: doc-sync hooks, drift detection, checkpoints."
fi

echo ""
echo "=== TEST FRAMEWORK ==="
[ -f pytest.ini ] || [ -f setup.cfg ] || [ -f pyproject.toml ] && \
  grep -l 'pytest\|unittest' pytest.ini setup.cfg pyproject.toml 2>/dev/null | head -3
[ -f jest.config.js ] || [ -f jest.config.ts ] && echo "JEST: detected"
[ -f vitest.config.ts ] && echo "VITEST: detected"

echo ""
echo "=== SCAN COMPLETE ==="
