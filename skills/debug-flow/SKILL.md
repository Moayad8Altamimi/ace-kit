---
name: debug-flow
version: 1.0.0
description: Structured debugging that finds root causes on first attempt
triggers: [bug, error, fix, debug, broken, failing, crash, 500, traceback, exception, TypeError, KeyError]
platforms: [claude-code, codex, gemini-cli, cursor]
---

# Debug flow

## Recipe — follow in strict order

### Step 1: Locate
Find the exact error line from the stack trace or log output.
NEVER propose a fix before identifying the exact line number.

### Step 2: Read
Read ONLY the file containing the error — do not read adjacent files yet.
If the error references an import, read the imported module too. Nothing else.

### Step 3: Trace
Follow the call chain ONE level up. If root cause is still unclear,
trace one more level. Stop at 3 levels maximum.

### Step 4: Root cause
State the root cause in one sentence before writing any fix.
Format: "The error occurs because [X] on line [N] of [file]."

### Step 5: Fix
Change the minimum code needed. One-line fix preferred.
If the fix touches an import or function signature, grep for other
files using the same import/function — check the blast radius.

### Step 6: Verify
Run the targeted test first, then the full test suite.
If no test covers this case, write one before marking done.

## Rules
- Never propose a fix until Step 4 is complete
- Never read more than 3 files during investigation
- Never apply a band-aid (isinstance check, try/except) when the root cause is a wrong argument or wrong type
- If the bug is a swapped argument, wrong variable name, or off-by-one: fix the source, not the symptoms
