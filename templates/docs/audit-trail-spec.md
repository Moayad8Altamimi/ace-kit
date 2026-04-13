# Audit trail specification

## What gets logged
- All data modifications (create, update, delete) with before/after values
- All authentication events (login, logout, failed attempts)
- All authorization decisions (access granted/denied)
- Configuration changes

## Log format
| Field | Type | Description |
|-------|------|-------------|
| timestamp | ISO 8601 UTC | When the event occurred |
| actor_id | UUID | Who performed the action |
| action | string | What was done (CREATE/UPDATE/DELETE/READ) |
| resource | string | What was affected |
| details | JSON | Before/after values or context |

## Retention
- Duration: [e.g., 7 years for financial, as per regulation]
- Storage: [append-only, immutable after write]
- Access: [who can read audit logs, who cannot modify them]

## Tamper evidence
- [Hash chain, write-once storage, or other mechanism]
