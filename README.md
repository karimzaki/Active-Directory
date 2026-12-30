# Active Directory

Private Microsoft security engineering knowledge repository for reusable, sanitized resources.

## Repository structure

| Directory | Purpose |
|---|---|
| [assessment/](assessment/) | Read-only assessments and health check resources |
| [hardening/](hardening/) | Security baselines and audit policy guidance |
| [powershell/](powershell/) | Reusable administration scripts |
| [migration/](migration/) | Domain controller, DNS, DHCP and identity migration planning |

## Contribution and security standards

- Never commit credentials, secrets, personal data, customer names or live tenant identifiers.
- Use sanitized samples and document prerequisites, permissions, supported versions and expected results.
- Test changes in a non-production environment; document validation, exceptions and rollback where applicable.
- Review changes and verify product guidance against [Microsoft Learn](https://learn.microsoft.com/windows-server/identity/ad-ds/).
- Treat examples as draft until tested and approved for deployment.
