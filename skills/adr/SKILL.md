---
name: adr
version: 1.0.0
description: Create, update, and supersede Architecture Decision Records with automatic CLAUDE.md sync
triggers: [adr, architecture decision, new decision, add adr, update adr, supersede adr, decision record]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# ADR management

Create, update, and supersede Architecture Decision Records.
Every ADR automatically syncs a one-liner into CLAUDE.md's Decisions section.

## Commands

### Create: `/adr <title>`

Example: `/adr Use Redis for session caching`

#### Step 1: Find the ADR directory
Look for existing ADRs in this order:
- `docs/adr/`
- `docs/architecture/decisions/`
- `docs/decisions/`

If none exists, create `docs/adr/`.

#### Step 2: Determine the next number
Read existing ADR files, find the highest number, increment by 1.
Pad to 3 digits: `001`, `002`, `013`.

#### Step 3: Generate the ADR
Use the template at `~/.claude/skills/adr/templates/adr.md`.
Fill in:
- **Title** — from the user's input
- **Status** — `Accepted` (default)
- **Context** — propose 2-3 sentences based on the codebase. Surface what you know from CLAUDE.md, recent changes, and the project's stack. Present as assumptions the user can correct.
- **Decision** — propose based on the title and context. Keep it to 1-2 sentences.
- **Consequences** — list 2-3 bullet points: what gets easier, what gets harder, what constraints this creates.
- **CLAUDE.md summary** — generate the one-liner in format: `- [Decision]: [reason] ([constraint])`

Show the full ADR to the user. Ask: "Anything to change, or commit as-is?"

#### Step 4: Write the file
Save as `NNN-<kebab-title>.md` in the ADR directory.

#### Step 5: Sync to CLAUDE.md
Run `bash ~/.claude/skills/adr/scripts/sync.sh` to append the one-liner to the Decisions section.
If CLAUDE.md has no `## Decisions` section, create one.

### Update: `/adr update <number> <field>=<value>`

Example: `/adr update 003 status=superseded`

#### Step 1: Find the ADR
Locate the file matching the number (e.g., `003-*.md`).

#### Step 2: Apply the change
Supported fields:
- `status` — change the Status line (Proposed, Accepted, Deprecated, Superseded)
- `superseded-by` — set status to `Superseded by ADR-NNN` and link to the new ADR

#### Step 3: Re-sync CLAUDE.md
Run the sync script to update the one-liner. Superseded ADRs get removed from CLAUDE.md (they're still in cold storage).

### List: `/adr list`

Run `bash ~/.claude/skills/adr/scripts/list.sh` and display the output.
Shows all ADRs with number, title, and status.

## Rules
- ADR numbers never get reused — even if an ADR is deleted, its number is retired
- Superseded ADRs stay in the directory but are removed from CLAUDE.md
- Every ADR must have a CLAUDE.md summary line — this is what the agent loads every session
- Keep ADR content concise: if it's longer than 40 lines, it's too long
