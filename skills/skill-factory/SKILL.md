---
name: skill-factory
version: 1.0.0
description: Generate new skills interactively without manually editing SKILL.md files
triggers: [build skill, create skill, new skill, make a skill]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Skill factory

Generate a new skill by answering questions. Outputs an agentskills.io-compatible
SKILL.md with proper YAML frontmatter, ready to use.

## Process

### Step 1: Ask these questions (all at once)

```
Building a new skill. Please answer:

1. Skill name? (lowercase-with-dashes, e.g. "data-pipeline")
2. What does it do? (one sentence)
3. When should it activate? (list 5-10 trigger words)
4. Is it a recipe (step-by-step) or a ruleset (constraints)?
5. Where should it live? (global ~/.claude/skills/ or project .claude/skills/)
```

### Step 2: Generate SKILL.md

Use this template:

```markdown
---
name: [answer-1]
version: 1.0.0
description: [answer-2]
triggers: [answer-3 as yaml array]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# [answer-1]

## When active
[Describe when this skill should load — derived from triggers]

## [Recipe / Rules]
[If recipe: numbered steps with clear stop conditions]
[If ruleset: bullet points with explicit constraints]

## What NOT to do
- [Anti-patterns specific to this skill's domain]
```

### Step 3: Write and confirm

Write the file to the chosen location. Show the user the result.
Ask: "Want to adjust triggers, add rules, or add a bash script?"

### Guidelines for good skills

- Triggers: 5-10 words. Too few = skill never activates. Too many = activates when irrelevant.
- Recipe steps: maximum 6. If more, the skill is too broad — split it.
- Rules: maximum 10. Each rule must be falsifiable — Claude can check if it violated the rule.
- Every skill needs a "What NOT to do" section — this prevents the most common mistakes.
- Include the `platforms` array in frontmatter for agentskills.io compatibility.
- If the skill needs a bash script, create it in a `scripts/` subdirectory.

### Adding bash scripts to a skill

If the user says the skill needs a deterministic operation (zero tokens):

```
skills/[name]/
├── SKILL.md
└── scripts/
    └── [operation].sh
```

The SKILL.md should reference the script:
"Run `bash ~/.claude/skills/[name]/scripts/[operation].sh` for the deterministic check."
