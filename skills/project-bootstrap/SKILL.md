---
name: project-bootstrap
version: 1.1.0
description: Scan an existing project, surface assumptions, and generate a lean CLAUDE.md with adaptive doc scaffolding
triggers: [bootstrap, bootstrap this project, set up the kit, onboard this project]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Project bootstrap

For existing projects with code already written. Scans the codebase,
proposes assumptions, and generates a lean CLAUDE.md after user confirmation.

## Process

### Step 0: Check prerequisites
Before scanning, check if git is initialized:

```bash
git rev-parse --is-inside-work-tree 2>/dev/null
```

If this fails, tell the user:
```
This project has no git repository. ace-kit works best with git — 
it's used for change detection, doc-sync, checkpoints, and drift tracking.

Want me to run `git init` and make an initial commit? (yes/no)
```

If the user says yes, run `git init`, create a `.gitignore` with sensible
defaults for the detected stack, `git add -A`, and commit with message
"initial commit (ace-kit bootstrap)". Then proceed to Step 1.

If the user says no, proceed anyway — everything still works, but
doc-sync, checkpoints, and drift detection will be limited.

### Step 1: Run the scanner
Execute `bash ~/.claude/skills/project-bootstrap/scripts/scan.sh`
This outputs structured data about the project (zero LLM tokens).

### Step 2: Surface assumptions (NOT questions)

DO NOT ask blank questions. Instead, read the scan output and
PROPOSE what you believe about the project. Present it as a
structured assumptions block the user can correct:

```
Based on scanning this project, here's what I found:

Stack:        FastAPI 0.104 + SQLAlchemy 2.0 + Pydantic 2.5
              PostgreSQL (asyncpg) + Redis 5.0 + Celery 5.3
              Next.js 14 frontend. Docker deployment.
Regulated:    Yes (found compliance/ directory + SAMA references)
Has models:   Yes (found docs/models/ with ASOP 56 structure)
Deployed:     Yes (found docker-compose.yml + AWS references)
Multi-user:   Yes (found access-control-matrix.md, 4 roles detected)
Sensitive:    Yes (found audit-trail-spec.md, encryption references)
Team/solo:    Solo (no CONTRIBUTING.md, single committer in git log)
ADRs found:   10 (in docs/architecture/decisions/)

Correct anything that's wrong, or say "looks good" to proceed.
```

The user says "looks good" or "change X to Y". This is faster than
answering questions from scratch and catches things the user would
forget to mention.

FALLBACK: If the project is empty or the scan returns almost nothing,
fall back to asking the 6 trait questions directly:
1. Regulated? 2. Models? 3. Deployed? 4. Multi-user? 5. Sensitive? 6. Team?

### Step 3: Generate CLAUDE.md
Using scan results + confirmed assumptions, generate a lean CLAUDE.md:
- Stack section from detected dependencies
- File map from directory structure
- Decisions section from any existing ADRs (extract one-liners)
- Constraints section — propose common constraints for the detected
  stack and ask: "Any additional 'never do' rules?"

Target: under 50 lines. Every line must earn its place.

### Step 4: Generate adaptive docs
Based on confirmed traits, create only the docs this project needs:

| Trait     | Creates                                          |
|-----------|--------------------------------------------------|
| ALWAYS    | docs/adr/template.md                             |
| regulated | docs/compliance/regulatory-framework.md           |
|           | docs/compliance/audit-trail-spec.md               |
| models    | docs/models/template.md                           |
| deployed  | docs/operations/runbook.md                        |
| multi_user| docs/compliance/access-control-matrix.md          |
| sensitive | docs/compliance/data-retention.md                 |
| team      | CONTRIBUTING.md, docs/rfcs/template.md            |

Skip docs that already exist — don't overwrite existing documentation.

### Step 5: Create .claudeignore
Generate from .gitignore patterns + detected build directories.

### Step 6: Show what was created
List every file generated. Show the proposed CLAUDE.md in full.
Let the user review before committing.

### Step 7: Backup existing CLAUDE.md
If CLAUDE.md exists, rename to CLAUDE.md.backup before writing new one.
Never overwrite without backup.
