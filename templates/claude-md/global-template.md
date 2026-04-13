# Global rules (all projects)

## Coding style
- Type hints on all function signatures
- pathlib not os.path for file operations
- logging module, never print() for debugging
- Pydantic v2 syntax only (model_validator, never validator)
- pytest only, never unittest

## Conventions
- All dates UTC timezone-aware (datetime.now(UTC))
- UUIDs for IDs unless project CLAUDE.md says otherwise
- Async by default for I/O operations
- Error messages include the failing value, not just the error type

## Output rules
- Be concise. No preamble, no apologies, no restating the question
- Show the diff or the code, not paragraphs about what you plan to do
- When fixing a bug, state the root cause in one sentence before the fix
- Never list alternatives unless explicitly asked
- One code block per response preferred — don't split implementation across multiple blocks

## Compact instructions
When compacting, always preserve: ADR decisions, file map, active
task context, constraint rules. Discard: completed task details,
verbose explanations, exploratory file reads, tool output already acted on.

## Never
- Never suggest migrating databases without an explicit ADR
- Never refactor code patterns without checking project CLAUDE.md decisions
- Never use deprecated library APIs — check the version in requirements first
