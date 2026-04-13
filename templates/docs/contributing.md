# Contributing

## Getting started
1. Clone the repo
2. Follow setup in README.md
3. Read CLAUDE.md for project conventions

## Workflow
1. Create a branch from `main`: `git checkout -b feature/description`
2. Make your changes following the patterns in CLAUDE.md
3. Write tests for new functionality
4. Run the test suite: [project-specific command]
5. Commit with a clear message: `type: description` (feat/fix/refactor/docs/test)
6. Open a PR with a description of what and why

## Code style
- Follow the rules in CLAUDE.md — they apply to AI-assisted and human-written code equally
- Run the linter before committing: [project-specific command]

## ADRs
- If your change introduces a new architectural decision, create an ADR in `docs/adr/`
- Use the template at `docs/adr/template.md`
- Add the one-line summary to CLAUDE.md decisions section

## Questions?
- Check existing ADRs in `docs/adr/` for past decisions
- Open an issue for discussion before large changes
- Use the RFC template at `docs/rfcs/template.md` for proposals
