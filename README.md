# Active Directory

Active Directory still checks passwords in most companies, even when mail and files are in the cloud. Its old settings make several attacks easy. This repository explains which settings to change, how to find the systems that will complain, and how to replace an old domain controller with a way back at every step.

## Portfolio and publishing

- [Project and concept showcase](portfolio/README.md) — curated project briefs, WordPress article outlines and LinkedIn descriptions.
- [Master portfolio catalog](https://github.com/karimzaki/Security-Architecture/blob/main/portfolio/catalog.md) — cross-repository project index and publication workflow.

Technical resources remain the source of truth. Portfolio entries are drafts for review, not claims of public release or production validation.

## Where to start

1. Run the read-only [baseline script](powershell/Get-ADHardeningBaseline.ps1).
2. Follow the [six-control program](hardening/README.md).
3. Run the [NTLM project](hardening/ntlm.md) beside it; it takes longest.
4. Replacing a domain controller? Use the [migration guide](migration/README.md).

## Contents

| Area | What is there |
|---|---|
| [Six-control hardening](hardening/README.md) | LDAP, delegation, Credential Guard and risky account settings |
| [NTLM: audit to block](hardening/ntlm.md) | How to find real dependencies |
| [Evidence queries](assessment/README.md) | Coverage for clients, servers and domain controllers |
| [Domain controller, time and DHCP move](migration/README.md) | Reversible cutover order |
| [PowerShell](powershell/README.md) | Two read-only scripts |

## Before you use it

Replace the values in `<ANGLE_BRACKETS>` with your own and try everything in a test environment first. The queries are checked with Microsoft's KQL parser and the scripts with the PowerShell parser (December 2026), but they have not been run in your tenant.

I write these guides from my experience with Microsoft security. The examples are general and do not describe a specific organization. I also check designs against the Well-Architected Framework, the Cloud Adoption Framework, Zero Trust and the Microsoft cloud security benchmark; [Security-Architecture](https://github.com/karimzaki/Security-Architecture) explains how.

## My other repositories

| Repository | Subject |
|---|---|
| [isoc](https://github.com/karimzaki/isoc) | SOC runbooks, hunting and practical scenarios |
| [Microsoft-Entra-ID](https://github.com/karimzaki/Microsoft-Entra-ID) | Identity, Conditional Access and privileged roles |
| [Microsoft-Intune](https://github.com/karimzaki/Microsoft-Intune) | Device hardening, remediations and BYOD |
| [Microsoft-Sentinel](https://github.com/karimzaki/Microsoft-Sentinel) | Analytics rules, cost and coverage |
| [Microsoft-Defender-XDR](https://github.com/karimzaki/Microsoft-Defender-XDR) | Exposure, custom detections and XDR operations |
| [Microsoft-Purview](https://github.com/karimzaki/Microsoft-Purview) | Labels, DLP and Endpoint DLP |
| [exchangeonline](https://github.com/karimzaki/exchangeonline) | Mail security and migrations |
| [Security-Automation](https://github.com/karimzaki/Security-Automation) | Safe automation patterns and scripts |
| [Security-Architecture](https://github.com/karimzaki/Security-Architecture) | Framework model, decisions and field lessons |

Karim Zaki, Microsoft security architect. These are my own views. Corrections are welcome: open an issue.
