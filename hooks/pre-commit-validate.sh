#!/bin/bash
# pre-commit-validate — runs type checker and tests before commit
# Blocks the commit if either fails. Zero LLM tokens.
set -euo pipefail

ERRORS=""

# Detect project type and run appropriate checks
if [ -f "pyproject.toml" ] || [ -f "requirements.txt" ] || [ -f "setup.py" ]; then
  # Python project
  if command -v mypy &>/dev/null; then
    echo "Running mypy..."
    mypy . --ignore-missing-imports 2>/dev/null || ERRORS="$ERRORS\nmypy: type errors found"
  elif command -v pyright &>/dev/null; then
    echo "Running pyright..."
    pyright 2>/dev/null || ERRORS="$ERRORS\npyright: type errors found"
  fi

  if command -v pytest &>/dev/null; then
    echo "Running pytest..."
    pytest --tb=short -q 2>/dev/null || ERRORS="$ERRORS\npytest: test failures"
  fi
fi

if [ -f "package.json" ]; then
  # Node/TypeScript project
  if [ -f "tsconfig.json" ] && command -v npx &>/dev/null; then
    echo "Running tsc..."
    npx tsc --noEmit 2>/dev/null || ERRORS="$ERRORS\ntsc: type errors found"
  fi

  if command -v npx &>/dev/null; then
    if grep -q '"test"' package.json 2>/dev/null; then
      echo "Running tests..."
      npm test 2>/dev/null || ERRORS="$ERRORS\nnpm test: test failures"
    fi
  fi
fi

if [ -f "Cargo.toml" ]; then
  echo "Running cargo check..."
  cargo check 2>/dev/null || ERRORS="$ERRORS\ncargo check: errors found"
  echo "Running cargo test..."
  cargo test 2>/dev/null || ERRORS="$ERRORS\ncargo test: test failures"
fi

if [ -n "$ERRORS" ]; then
  echo ""
  echo "╭─ Pre-commit blocked ─────────────────────╮"
  echo -e "$ERRORS" | while read -r line; do
    [ -n "$line" ] && echo "│ ✗ $line"
  done
  echo "╰───────────────────────────────────────────╯"
  echo ""
  echo "Fix the errors above, then commit again."
  exit 1
fi

echo "✓ Pre-commit checks passed"
