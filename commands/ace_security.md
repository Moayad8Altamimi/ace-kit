Run a security audit on this project's AI agent configuration. Follow the security-scan skill checklist:

1. Scan CLAUDE.md for credentials, override instructions, auto-fetch URLs
2. Scan hooks for dangerous patterns (curl|bash, eval, rm -rf, external URLs)
3. Scan skills for safety bypasses or overly broad triggers
4. Check .claudeignore for missing exclusions (.env, .secrets, *.db)
5. Report results as a checklist with ✓ (clean), ⚠ (warning), ✗ (blocker)
