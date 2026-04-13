---
name: project-init
version: 1.1.0
description: Initialize a project with adaptive doc scaffolding — scans first, asks only what it can't detect
triggers: [init, initialize, start new project, set up new project]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Project init

Works for both new and existing projects. Scans first, proposes
assumptions, asks the user to confirm or correct.

## Process

### Step 1: Scan what exists

Run `bash ~/.claude/skills/project-bootstrap/scripts/scan.sh`
Even a "new" project may have package.json, a few files, or a README.

### Step 2: Propose assumptions OR ask minimal questions

**If the scan found something** (dependency files, source files, config):
Surface assumptions just like project-bootstrap. The user confirms
or corrects:

```
Based on what's here so far:

Purpose:      [inferred from README or directory name]
Stack:        [from package.json / requirements.txt / etc.]
Regulated:    No (no compliance docs found)
Has models:   No (no model docs found)
Deployed:     No (no docker/k8s/CI config found)
Multi-user:   No (no auth patterns found)
Sensitive:    No (no encryption or PII references found)
Team/solo:    Solo (single committer or no git history)

Correct anything, or say "looks good" to proceed.
```

**If the scan found nothing** (truly empty project):
Ask only 3 essential questions:

```
Empty project. I need three things:
1. What does this project do? (one sentence)
2. Tech stack? (languages, frameworks)
3. Any special requirements? (regulated/sensitive/team/deployed)
   Or say "none" for a minimal setup.
```

DO NOT ask 9 questions. 3 is the maximum for an empty project.

### Step 3: Generate CLAUDE.md

Build a lean CLAUDE.md from confirmed assumptions:

```markdown
# [Project name]

## Purpose
[one sentence]

## Stack
[detected or stated]

## Decisions
(none yet — add with: "create an ADR for [decision]")

## Constraints
[propose 2-3 common constraints for this stack]
[user adds more with the # key as they work]

## Compact instructions
When compacting, preserve: decisions, file map, active task.
Discard: completed task details, exploratory reads.
```

Target: 15-25 lines for new projects. It will grow via doc-sync.

### Step 4: Generate docs based on traits

| Trait     | Creates                                          |
|-----------|--------------------------------------------------|
| ALWAYS    | docs/adr/template.md, .claudeignore              |
| regulated | docs/compliance/regulatory-framework.md           |
|           | docs/compliance/audit-trail-spec.md               |
| models    | docs/models/template.md                           |
| deployed  | docs/operations/runbook.md                        |
| multi_user| docs/compliance/access-control-matrix.md          |
| sensitive | docs/compliance/data-retention.md                 |
| team      | CONTRIBUTING.md, docs/rfcs/template.md            |

### Step 5: Confirm

Show the user what was created. Let them review before committing.
If they say "skip [X]", don't create that doc — they can add it later.

### Defaults

If the user says "defaults" or "minimal":
- Not regulated, no models, local, single user, not sensitive, solo
- Creates only: CLAUDE.md + .claudeignore + docs/adr/template.md
- 3 files. Clean. Expand later via doc-sync.
