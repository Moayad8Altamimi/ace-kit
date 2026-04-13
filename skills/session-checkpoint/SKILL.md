---
name: session-checkpoint
version: 1.0.0
description: Save session state for continuity across sessions
triggers: [checkpoint, save progress, end session, wrap up, where did we leave off]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Session checkpoint

## When saving (end of session)

Write `.checkpoint.md` in the project root with this structure:

```markdown
## Last session: [date] [time]

### Done
- [completed task 1]
- [completed task 2]

### In progress
- [unfinished task — describe what's done and what remains]

### Pending
- [next task 1]
- [next task 2]

### Notes
- [anything the next session needs to know — gotchas, blockers, ideas]
```

Keep each item to one line. This file is for machine consumption (next session's Claude), not a human report.

## When resuming (start of session)

If `.checkpoint.md` exists, read it and summarize:
"Last session: [what was done]. In progress: [what's unfinished]. Ready to continue?"

Do NOT re-read all the files mentioned in the checkpoint. Trust the checkpoint.
Only read files when the user asks you to work on them.

## Bash shortcut

The checkpoint command can also run the bash script for a quick state dump:
`bash ~/.claude/skills/session-checkpoint/scripts/checkpoint.sh`

This reads git status + recent commits and formats a skeleton checkpoint.
Claude then fills in the semantic details (what was the intent, what's pending).
