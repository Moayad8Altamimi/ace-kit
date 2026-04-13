---
name: coding-standards
version: 1.0.0
description: Enforce consistent coding patterns across all projects
triggers: [code, write, implement, create, add, build, function, class, endpoint]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Coding standards

## When active
Any task that produces or modifies code.

## Rules

### Python
- Type hints on every function parameter and return type
- Use `from __future__ import annotations` for forward refs
- Imports ordered: stdlib → third-party → local (isort compatible)
- Use pathlib.Path, never os.path
- f-strings for formatting, never .format() or %
- Context managers for file/connection handling
- Pydantic v2: use `model_validator`, `field_validator`, never `validator`
- Use `datetime.now(UTC)` never naive `datetime.now()`

### TypeScript
- Strict mode always (`strict: true` in tsconfig)
- Interface over type for object shapes
- Explicit return types on exported functions
- Prefer const assertions and readonly where applicable

### General
- Functions under 30 lines — extract if longer
- No magic numbers — use named constants
- Error messages must include the failing value
- Every public function has a one-line docstring
- No TODO without an issue number: `TODO(#123): description`

### What NOT to do
- Never use `any` in TypeScript — use `unknown` and narrow
- Never catch generic exceptions — catch specific types
- Never leave print/console.log in non-debug code
- Never hardcode credentials, URLs, or environment-specific values
