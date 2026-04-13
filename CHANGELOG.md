# Changelog

## v1.2.0 (2026-04-12)

### Added
- `/savings` command — real token savings measurement from Claude Code JSONL session files
- Before/after comparison using your own historical session data
- Companion tool pairing in installer (ccusage for Claude Code/Codex, tokscale for 18 platforms)
- Claude Code statusline segment showing ace-kit metrics (⚡ bash ops, 🃏 skills loaded)
- Stats tracker hook writing `.ace-stats.json` during sessions
- `.claudeignore` template excluding runtime files from agent indexing

### Changed
- Assumptions mode for `/bootstrap` and `/init` — agent scans first, proposes, user confirms
- Fingerprint drift detection in `/doctor` — compares codebase vs CLAUDE.md content
- Compaction + brevity instructions added to global and project CLAUDE.md templates
- Doctor scoring: missing CLAUDE.md now costs -25 points (was -15)
- Doctor checks for file map and compact instructions sections
- `/status` command now shows ace-kit metrics (bash ops, CLAUDE.md size, skills count)

### Fixed
- README skill count corrected to 11 (was claiming 12)
- macOS path resolution in savings script (`/tmp` → `/private/tmp`)

## v1.0.0 (2026-04-12)

### Initial release
- 11 skills with agentskills.io YAML frontmatter (cross-platform)
- 3-tier context architecture (hot/warm/cold)
- Compressed ADR system (3-line summaries in CLAUDE.md, full docs in cold storage)
- Adaptive trait-based scaffolding (6 project traits → different doc sets)
- Zero-token bash operations (/status, /todos, /doctor, /checkpoint)
- Config doctor with deterministic 0-100 scoring
- Auto-sync hooks detecting structural code changes
- Pre-commit validation (type-check + tests)
- Doc guard nudge on large commits without doc updates
- Skill factory meta-skill for generating new skills
- Cross-platform export (/export → AGENTS.md, Cursor rules, Copilot instructions)
- 9 doc templates for adaptive scaffolding
- 3 CLAUDE.md templates (global, project base, trait modules)
- One-command installation with non-destructive reinstall
