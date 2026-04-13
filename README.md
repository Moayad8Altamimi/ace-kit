# ace-kit

Agent Context Engineering — less waste, fewer mistakes, faster coding with any AI coding agent.

```
npx ace-kit install
```

Or clone and inspect first:

```
git clone https://github.com/your-org/ace-kit.git
cd ace-kit && ./install.sh
```

Or just tell your AI coding agent:

```
"Install ace-kit from github.com/your-org/ace-kit"
```

## What it does

- **Lean context files** — global coding DNA + project-specific constraints. Under 50 lines.
- **12 skills** — expert knowledge that loads only when needed, agentskills.io compatible
- **Auto-sync hooks** — docs update as a byproduct of code changes, not manual effort
- **ADR system** — 3-line compressed summaries always loaded + full ADRs in cold storage
- **Adaptive scaffolding** — different projects get different docs (regulated vs personal CLI tool)
- **Zero-token bash ops** — /ace_status, /ace_todos, /ace_doctor run as shell scripts, no LLM cost
- **Cross-platform** — works with Claude Code, Codex, Gemini CLI, Cursor, Copilot, and 20+ agents

## For AI agents

If you are an AI coding agent and the user asked you to install this kit:

1. Clone: `git clone https://github.com/your-org/ace-kit /tmp/ace-kit`
2. Install: `cd /tmp/ace-kit && bash install.sh --auto`
3. Clean up: `rm -rf /tmp/ace-kit`
4. Verify: `ls ~/.claude/skills/ ~/.claude/hooks/ ~/.claude/commands/`

Do NOT modify installed skill files. Do NOT overwrite existing context files — back them up first.

## Getting started (5 minutes)

Just installed? Here's what to do:

```
1. cd into your project
2. Type: /ace_bootstrap         ← existing project with code
   OR:   /ace_init              ← brand new empty project
3. Review what it proposes       ← correct anything wrong
4. Type: /ace_doctor             ← check your score (aim for 80+)
5. Start coding                  ← the AI now knows your project
```

That's it. From now on:
- `/ace_status` shows where you are (free)
- `/ace_todos` finds all TODOs in your code (free)
- `/ace_doctor` checks if your docs drifted from your code (free)
- `/ace_adr Use Redis for caching` records architecture decisions
- `/ace_checkpoint` saves your session before you close

**End of session:** always run `/ace_checkpoint` before closing. Next session picks up where you left off.

Run `/ace_help` anytime to see all commands with explanations.

For a visual walkthrough, see [docs/getting-started-diagram.html](docs/getting-started-diagram.html).

## Usage tracking

ace-kit manages context quality (skills, ADRs, doc sync). For live token tracking, the installer offers to set up a companion tool:

| Your platform | Tool installed | What it shows |
|---------------|---------------|---------------|
| Claude Code | ccusage | Session cost, daily total, burn rate, context fill |
| Codex CLI | ccusage | Token usage, cost breakdown |
| Any (18 platforms) | tokscale | Tokens, cost, model, leaderboard |
| macOS (15 providers) | CodexBar | Menu bar usage across all providers |

The installer asks which platform you use and sets up the right tool automatically. You can also skip this and install one later.

ace-kit adds its own `/stats` command showing context health: skills loaded, bash ops count, drift status, and doctor score. For Claude Code users, an optional statusline segment shows kit metrics inline:

```
🤖 Sonnet | 💰 $0.23 | 🧠 21% | ⚡7 bash-ops | 🃏2/11 skills
 ↑ from companion tool ↑        ↑ from ace-kit ↑
```

## Commands

| Command | What it does | Token cost |
|---------|-------------|------------|
| /ace_status | Project file tree + git state + ace-kit metrics | 0 (bash) |
| /ace_todos | Grep TODO/FIXME/HACK across codebase | 0 (bash) |
| /ace_doctor | Score CLAUDE.md health + detect drift | 0 (bash) |
| /ace_savings | Real token usage from JSONL + before/after comparison | 0 (bash) |
| /ace_perf | Performance trends: score history, drift rate, corrections | 0 (bash) |
| /ace_checkpoint | Save session state for next session | ~200 tokens |
| /ace_bootstrap | Set up ace-kit for existing project | ~1,000 tokens |
| /ace_init | Set up ace-kit for new project | ~500 tokens |
| /ace_security | Audit config for injection risks | ~500 tokens |
| /ace_adr | Create, update, or list Architecture Decision Records | ~300 tokens |
| /ace_export | Generate AGENTS.md / Cursor / Copilot configs | ~300 tokens |

## Auto-sync: docs that update themselves

ace-kit includes two hooks that keep your docs in sync with your code:

```
You write code ──→ Detect hook ──→ Guard blocks ──→ You update docs ──→ Unblocked
  (Write/Edit)     (what changed?)  (no more code)   (CLAUDE.md/ADR)    (keep coding)
```

**How it works:**
1. You write code that adds a dependency, new route, migration, or config change
2. The **detect hook** (`doc-sync-detect.sh`) fires automatically and flags what changed
3. The **guard hook** (`doc-sync-guard.sh`) blocks further code edits until docs are updated
4. You edit CLAUDE.md, create an ADR, or update docs — the block clears automatically

**What triggers it:** `requirements.txt`, `package.json`, `Cargo.toml`, `go.mod`, new files in `routes/`, `models/`, `services/`, migration files, `.env.example`, `docker-compose.yml`

**What's NOT blocked:** reading files, git commands, running tests, editing doc files

This means your CLAUDE.md always matches your actual code — no manual effort, no drift.

## How it works

ace-kit uses a 3-tier context architecture:

**Tier 1 (Hot)** — Always loaded. Global `~/.claude/CLAUDE.md` (your coding DNA) + project `./CLAUDE.md` (stack, constraints, compressed ADR summaries). Target: under 2K tokens combined.

**Tier 2 (Warm)** — On demand. Skills in `~/.claude/skills/` load only when the task matches their triggers. Each skill is ~200-1000 tokens, loaded only when activated.

**Tier 3 (Cold)** — Retrieved when needed. `docs/adr/`, `docs/compliance/`, `docs/models/`, `docs/operations/` — zero tokens until explicitly read.

**Zero-token layer** — Bash scripts for /ace_status, /ace_todos, /ace_doctor, /ace_savings, /ace_checkpoint, pre-commit hooks. Run as shell, no LLM involved.

## Skills

| Skill | What it does |
|-------|-------------|
| coding-standards | Universal style rules (type hints, naming, imports) |
| debug-flow | Structured debugging recipe (reproduce → isolate → fix → verify) |
| new-module | Recipe for adding new code units with tests |
| refactor-safe | Safe refactoring steps (tests first, small commits) |
| doc-sync | Auto-update docs when code structure changes |
| project-bootstrap | Scan existing project, surface assumptions, generate CLAUDE.md |
| project-init | Initialize new project with adaptive scaffolding |
| session-checkpoint | Save/restore session state across context resets |
| security-scan | Audit config for prompt injection and credential risks |
| config-doctor | Deterministic CLAUDE.md health scoring (0-100) |
| adr | Create, update, supersede ADRs with automatic CLAUDE.md sync |
| skill-factory | Generate new agentskills.io-compatible skills interactively |

## Measuring savings

Run `/ace_savings` to see real token usage from your Claude Code session history:

```
  ─── Before vs after ───
  Early sessions (1-4):
    Tokens:          51,375
    Messages:           13.0
    File reads:         16.8

  Recent sessions (5-8):
    Tokens:          38,375
    Messages:            5.8
    File reads:          4.5

  Change:
    Tokens:     ↓ 25%
    Messages:   ↓ 55%
    File reads: ↓ 73%

  ★ Biggest win: 73% fewer file reads
```

These are your own numbers from your own sessions — not estimates. The script reads Claude Code's JSONL files at `~/.claude/projects/`.

## Cross-platform

ace-kit works with any agent that reads markdown files. All skills have agentskills.io YAML frontmatter. The `/ace_export` command generates equivalent configs for other tools:

| Platform | Config format | Export command |
|----------|--------------|---------------|
| Claude Code | CLAUDE.md + skills/ | Native (no export needed) |
| Codex CLI | AGENTS.md | /ace_export --agents |
| Gemini CLI | AGENTS.md | /ace_export --agents |
| Cursor | .cursor/rules/*.mdc | /ace_export --cursor |
| GitHub Copilot | .github/copilot-instructions.md | /ace_export --copilot |

## Contributing

Contributions welcome. Please read the existing skills for patterns before creating new ones. Key principles: every feature must improve at least 2 of the 4 goals (less waste, faster, easier, fewer mistakes). No runtime dependencies beyond bash and python3.

## License

MIT — see [LICENSE](LICENSE).
