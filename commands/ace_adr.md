Create, update, or list Architecture Decision Records. Follow the adr skill instructions.

**Usage:**
- `/ace_adr Use Redis for caching` — create a new ADR
- `/ace_adr update 003 status=superseded` — update an existing ADR
- `/ace_adr list` — list all ADRs with status

For create: propose context and consequences based on the codebase, show the full ADR, ask for confirmation, then write the file and sync the one-liner to CLAUDE.md.
