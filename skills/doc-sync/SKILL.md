---
name: doc-sync
version: 1.0.0
description: Proposes CLAUDE.md and doc updates when structural code changes are detected
triggers: [doc-sync-triggered]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Doc sync

This skill is triggered by the doc-sync-detect hook, not by user prompts.
When activated, read the git diff and propose minimal doc updates.

## What to check

### If dependency files changed
- Read the diff for added/removed packages
- Check if CLAUDE.md "Stack" section lists the old/new dependency
- If major library added/removed: propose updating the stack line
- If a framework was added (e.g., Redis, Celery): suggest creating an ADR

### If new files created in key directories
- Check directories matching: routes/, api/, models/, services/, lib/, src/
- If new file: propose adding to CLAUDE.md "File map" section
- If new route file: verify it follows the project's API patterns

### If migration created
- Check if migration adds/removes/renames tables or columns
- If table added: propose updating CLAUDE.md data model summary
- If column renamed: grep docs/ for old name, flag stale references

### If config changed
- Check for new env vars in .env.example or config files
- Propose adding them to CLAUDE.md setup section if missing

## How to update
- Make the MINIMUM edit to the affected doc section
- Show the diff to the user before committing
- Include the doc change in the SAME commit as the code change
- One-line additions preferred — don't rewrite entire sections

## What NOT to do
- Never rewrite CLAUDE.md from scratch
- Never update docs for changes to test files only
- Never create an ADR without asking — suggest it, let the user decide
- Never trigger on changes to node_modules, dist, build, or .git
