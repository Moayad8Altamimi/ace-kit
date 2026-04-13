---
name: new-module
version: 1.0.0
description: Recipe for adding new endpoints, services, models, or modules
triggers: [add endpoint, new route, create service, add model, new module, new file, scaffold]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# New module

## Recipe

### Step 1: Check patterns
Read ONE existing file of the same type (route, model, service) to match
the project's patterns. Do not invent a new structure.

### Step 2: Define types
Create or update types/models/schemas first. This is the contract.
Other code depends on these — get them right before implementation.

### Step 3: Implement
Write the implementation following the pattern from Step 1.
Include error handling matching the project's convention.
Check CLAUDE.md for auth, validation, or naming constraints.

### Step 4: Test
Write the test immediately — not as a follow-up task.
Test the happy path + at least one error path.
Match the test framework and style from existing tests.

### Step 5: Register
Wire the new code into the application:
- Route → register in router/app
- Model → add to migration
- Service → register in dependency injection or import chain

## Rules
- Every new module has a test in the same commit
- Match existing file naming conventions exactly
- Check CLAUDE.md for ADRs before choosing patterns (e.g., ORM vs raw SQL)
- If adding a dependency, update requirements/package.json in the same commit
