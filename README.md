# Active Directory: harden it, then move it

> Make Active Directory harder to attack, and replace old servers safely.

Active Directory still checks passwords in most companies, even when mail and files are in the cloud. Its old settings make several attacks easy. This repository explains which settings to change, how to find the systems that will complain, and how to replace an old domain controller with a way back at every step.

## Start here

1. Run the read-only [baseline script](powershell/Get-ADHardeningBaseline.ps1).
2. Follow the [six-control program](hardening/README.md).
3. Run the [NTLM project](hardening/ntlm.md) beside it; it takes longest.
4. Replacing a domain controller? Use the [migration guide](migration/README.md).

## What is inside

| Area | What you get |
|---|---|
| [Six-control hardening](hardening/README.md) | LDAP, delegation, Credential Guard and risky account settings |
| [NTLM: audit to block](hardening/ntlm.md) | How to find real dependencies |
| [Evidence queries](assessment/README.md) | Coverage for clients, servers and domain controllers |
| [Domain controller, time and DHCP move](migration/README.md) | Reversible cutover order |
| [PowerShell](powershell/README.md) | Two read-only scripts |

## How the content is built

1. **Problem first.** Each guide starts from a situation met in real delivery work, with every identifying detail removed.
2. **Decision, then configuration.** The reason for a control comes before the setting.
3. **Safe rollout.** Report-only or audit mode, a pilot, a success test and a way back.
4. **Framework check.** Designs are reviewed against the Well-Architected Framework (WAF), Cloud Adoption Framework (CAF), Zero Trust and the Microsoft cloud security benchmark. The method is in [Security-Architecture](https://github.com/karimzaki/Security-Architecture).

**Validation status (December 2026):** KQL passes the Kusto parser against columns published on Microsoft Learn, and PowerShell passes the PowerShell 7 parser. Nothing here has been run against your tenant. Test it before production.

**Privacy:** no customer names, users, devices, addresses, tenant IDs or evidence. Values in `<ANGLE_BRACKETS>` are placeholders.

## Related repositories

| Repository | Focus |
|---|---|
| [isoc](https://github.com/karimzaki/isoc) | SOC runbooks, hunting and anonymized cases |
| [Microsoft-Entra-ID](https://github.com/karimzaki/Microsoft-Entra-ID) | Identity, Conditional Access and privileged roles |
| [Microsoft-Intune](https://github.com/karimzaki/Microsoft-Intune) | Device hardening, remediations and BYOD |
| [Microsoft-Sentinel](https://github.com/karimzaki/Microsoft-Sentinel) | Analytics rules, cost and coverage |
| [Microsoft-Defender-XDR](https://github.com/karimzaki/Microsoft-Defender-XDR) | Exposure, custom detections and XDR operations |
| [Microsoft-Purview](https://github.com/karimzaki/Microsoft-Purview) | Labels, DLP and Endpoint DLP |
| [exchangeonline](https://github.com/karimzaki/exchangeonline) | Mail security and migrations |
| [Security-Automation](https://github.com/karimzaki/Security-Automation) | Safe automation patterns and scripts |
| [Security-Architecture](https://github.com/karimzaki/Security-Architecture) | Framework model, decisions and field lessons |

## Author

**Karim Zaki**, Microsoft security architect. I design and run Microsoft security for hybrid environments. These are my working notes, written so another engineer can use them.

Views are my own. Microsoft product names belong to Microsoft.
