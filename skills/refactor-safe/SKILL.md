---
name: refactor-safe
version: 1.0.0
description: Safe refactoring that preserves behavior and catches blast radius
triggers: [refactor, rename, move, extract, reorganize, restructure, clean up, simplify]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Refactor safe

## Pre-flight checks — before touching any code

1. Run existing tests — confirm they pass BEFORE the refactor
2. Check CLAUDE.md decisions — is this pattern intentional? (look for ADRs)
3. Grep for all usages of the symbol being changed

## Recipe

### Step 1: Scope
List every file that will be affected. If more than 5 files,
break the refactor into smaller commits.

### Step 2: Tests first
If test coverage for the affected code is low, write tests
for current behavior BEFORE refactoring. These become your safety net.

### Step 3: Mechanical changes
Rename/move/extract. Keep each change atomic — one rename per commit
if touching many files.

### Step 4: Verify
Run the full test suite. If any test fails, the refactor introduced
a behavior change — that's a bug, not a "test that needs updating."

### Step 5: Update docs
If the refactor changed file locations, entry points, or public APIs,
update CLAUDE.md file map and any affected docs.

## Rules
- NEVER change behavior during a refactor — separate commits for behavior changes
- NEVER delete a test because it fails after refactoring — fix the refactor
- If CLAUDE.md has an ADR for the pattern you're refactoring, STOP and ask
- Renames must update: imports, tests, docs, CLAUDE.md file map, config files
