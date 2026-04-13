Export this project's configuration for other AI coding tools.

Read the current CLAUDE.md and generate equivalent configuration files for the requested platform(s):

- `--all` → Generate all formats below
- `--agents` → Generate AGENTS.md (Codex, Gemini CLI standard)
- `--cursor` → Generate .cursor/rules/project.mdc
- `--copilot` → Generate .github/copilot-instructions.md

Rules for conversion:
1. CLAUDE.md "Stack" section → map to each format's project description
2. CLAUDE.md "Decisions" section → map to constraints/rules
3. CLAUDE.md "Constraints" section → map to coding rules
4. CLAUDE.md "File map" section → map to project structure description
5. Keep the same level of detail — don't expand or compress
6. Add format-specific frontmatter where required (e.g., Cursor .mdc needs applyTo globs)

Output the files to the project root. Show the user what was created.
