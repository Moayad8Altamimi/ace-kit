## --- REGULATED TRAIT MODULE ---
## Compliance
- Regulatory framework: [which regulations apply]
- All data modifications must be audit-logged
- Never bypass access control checks, even in dev/test
- See docs/compliance/ for full requirements

## --- MODELS TRAIT MODULE ---
## Model constraints
- Model changes require updated assumption log and validation
- Never change model parameters without documenting the rationale
- See docs/models/ for model documentation templates

## --- DEPLOYED TRAIT MODULE ---
## Infrastructure
- Deployment: [method — e.g., Docker, AWS ECS, Kubernetes]
- Environments: [dev/staging/production]
- See docs/operations/runbook.md for procedures
- Never change infrastructure config without testing in staging first

## --- MULTI-USER TRAIT MODULE ---
## Auth patterns
- Auth method: [JWT/OAuth2/session]
- Roles: [list roles]
- Every endpoint requires auth unless explicitly marked public
- See docs/compliance/access-control-matrix.md for role permissions
- Never create an endpoint without auth middleware

## --- SENSITIVE DATA TRAIT MODULE ---
## Data handling
- Never log PII (names, emails, IDs) in plaintext
- Encrypt sensitive fields at rest
- All data access must be audit-logged
- See docs/compliance/data-retention.md for retention rules
- Never expose raw database IDs in API responses — use UUIDs

## --- TEAM TRAIT MODULE ---
## Team conventions
- Branch naming: feature/description, fix/description, refactor/description
- PRs require description of what and why
- Significant changes need an RFC (docs/rfcs/template.md)
- See CONTRIBUTING.md for full workflow
