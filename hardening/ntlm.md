# NTLM: from audit to block

> How to find everything that still uses an old sign-in method, then block it.

## In plain words

NTLM is an old Windows sign-in method. Attackers can capture and reuse it. Microsoft recommends its replacement, Kerberos. You cannot simply switch NTLM off, because some backup jobs, printers and old applications still use it without telling anyone. This guide shows how to find them, fix them one by one, and then block NTLM.

<details>
<summary><b>Words used on this page</b></summary>

| Word | Meaning |
|---|---|
| NTLM | Old Windows sign-in method that attackers can misuse |
| Kerberos | The newer and preferred Windows sign-in method |
| LDAP | The protocol that applications use to read Active Directory |
| SPN | Service principal name: tells Kerberos which account runs a service |
| Managed identity | An Azure account for a program. No password to store |

</details>

## The approach

NTLM rarely breaks where you look. It breaks in a backup job, a share opened by IP address, or an application that never registered a service principal name.

## Stages

| Stage | Setting on domain controllers | Output |
|---|---|---|
| 1. Audit | *Audit NTLM authentication in this domain*: Enable all; *Audit incoming NTLM traffic*: Enable auditing for all accounts; *Outgoing NTLM traffic*: Audit all | Event 8004 in `Microsoft-Windows-NTLM/Operational` |
| 2. Classify | None | Table of client, account, target, reason, owner |
| 3. Fix | None | Kerberos works for each target |
| 4. Remove NTLMv1 | LAN Manager authentication level: NTLMv2 only, refuse LM and NTLM | No NTLMv1 in event 4624 |
| 5. Restrict | Deny for domain accounts, with a short exception list | Exceptions expire |

Defender for Identity reads event 8004 and adds the target server name. That is the field you need, so confirm its health page shows no NTLM auditing issue.

## Reason codes I use

| Pattern | Likely reason | Fix |
|---|---|---|
| Target opened by IP address | Kerberos needs a name | Use the DNS name |
| One application server, many users | Missing or duplicate SPN | Register the SPN on the correct account |
| Service account, fixed schedule | Script or backup job | Use a gMSA and the full server name |
| Printer or scanner | Old firmware | Upgrade, isolate or replace |
| Local account | Kerberos is not available for local accounts | Use a domain or managed identity |

## Queries

- [NTLM by target](../assessment/ntlm-by-target.kql)
- [LDAP cleartext logons](../assessment/ldap-cleartext-logons.kql)

**Caution:** event 4624 can show NTLMv1 for anonymous sessions. Ignore ANONYMOUS LOGON when counting versions. Windows 11 24H2 and Windows Server 2025 also support blocking NTLM on the SMB client, with exceptions. That is a good first block because it is narrow.

## Framework alignment

| Framework | Mapping |
|---|---|
| Well-Architected Framework | Security SE:05 and SE:08 |
| Cloud Adoption Framework | Secure |
| Zero Trust | Assume breach; verify explicitly |
| Microsoft cloud security benchmark | Identity Management (IM), Logging and Threat Detection (LT) |
| ISO/IEC 27001:2022 Annex A | A.8.5 |

## References

- [Configure event auditing for Defender for Identity](https://learn.microsoft.com/defender-for-identity/deploy/configure-windows-event-collection)
- [Audit NTLMv1](https://learn.microsoft.com/troubleshoot/windows-server/windows-security/audit-domain-controller-ntlmv1)
- [Block NTLM on SMB](https://learn.microsoft.com/windows-server/storage/file-server/smb-ntlm-blocking)

[Repository home](../README.md)
