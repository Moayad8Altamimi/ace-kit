---
name: config-doctor
version: 1.0.0
description: Score CLAUDE.md health and detect stale or bloated configuration — zero LLM tokens
triggers: [doctor, health check, check config, diagnose, score]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Config doctor

Run the bash script for a zero-token health check:
`bash ~/.claude/skills/config-doctor/scripts/ace_doctor.sh`

The script scores the configuration deterministically.
Claude reads the output and suggests fixes for any issues found.

## What the script checks

### CLAUDE.md health
- Line count (target: under 50, warning at 80, critical at 150)
- Estimated token count (target: under 2000)
- Has stack section? Has decisions section? Has constraints section?
- Duplicate lines or near-duplicates
- Stale references (files mentioned in CLAUDE.md that don't exist)

### Skills health
- Number of skills installed
- Any SKILL.md missing the YAML frontmatter (not agentskills.io compatible)
- Skills with overly broad triggers (more than 15 trigger words)

### Hooks health
- Hooks are executable (chmod +x)
- Hooks reference files that exist

### Project health
- .claudeignore exists
- .checkpoint.md freshness (older than 7 days = stale)
- ADR directory exists

## Scoring

```
Score: 85/100

  CLAUDE.md:  42 lines (~1,680 tokens)     ✓ healthy
  Skills:     8 installed, all valid         ✓ healthy
  Hooks:      3 installed, all executable    ✓ healthy
  .claudeignore: exists                      ✓ present
  Checkpoint: 2 days old                     ✓ fresh
  ADRs:       docs/adr/ exists, 5 ADRs      ✓ good

  Issues:
  ⚠ CLAUDE.md references src/old-module.py which doesn't exist (line 18)
  ⚠ Skill "debug-flow" has 14 triggers (close to limit of 15)
```
