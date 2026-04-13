# Access control matrix

## Roles
| Role | Description | Default permissions |
|------|-------------|-------------------|
| admin | System administrator | Full access |
| [role2] | [description] | [permissions] |
| viewer | Read-only access | View only |

## Permission matrix
| Resource | admin | [role2] | viewer |
|----------|-------|---------|--------|
| [resource1] | CRUD | CR | R |
| [resource2] | CRUD | R | R |
| Audit logs | R | — | — |
| System config | CRUD | — | — |

## Authentication
- Method: [JWT/OAuth2/SAML]
- Session duration: [e.g., 8 hours]
- MFA: [required for admin, optional for others]

## Authorization enforcement
- [Where is authorization checked — middleware, decorator, service layer]
- [What happens on unauthorized access — 403, redirect, log]
