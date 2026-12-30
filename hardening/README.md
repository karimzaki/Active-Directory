# Six controls, three rings

> Six settings that close common attacks on Active Directory, and a safe order to apply them.

## In plain words

Active Directory is the system that checks user names and passwords inside a company. Its older default settings allow several well-known attacks. This guide covers six settings that close them. The difficult part is not the setting. It is finding the old printer or application that will stop working. So the guide gives an order: measure first, fix the old systems, then enforce.

<details>
<summary><b>Words used on this page</b></summary>

| Word | Meaning |
|---|---|
| NTLM | Old Windows sign-in method that attackers can misuse |
| Kerberos | The newer and preferred Windows sign-in method |
| LDAP | The protocol that applications use to read Active Directory |
| Credential Guard | Windows feature that protects passwords in memory |

</details>

## Controls

| # | Control | Attack it reduces | Evidence before enforcing |
|---|---|---|---|
| 1 | LDAP channel binding | NTLM relay to LDAPS | Events 3074, 3075, then 3039 |
| 2 | LDAP signing | Tampering and relay on port 389 | Events 2887, then 2889 per client |
| 3 | Kerberos delegation cleanup | Ticket theft and impersonation | List of delegated accounts and their owners |
| 4 | Privileged accounts cannot be delegated | Admin impersonation | *Sensitive and cannot be delegated*, or Protected Users |
| 5 | Credential Guard | Memory theft of credentials | Running state on the device, not policy state |
| 6 | Risky account attributes | Kerberoasting, AS-REP roasting, empty passwords | Account flags with a business owner |

## Registry and policy reference

| Setting | Location on domain controllers | Target |
|---|---|---|
| LDAP server signing | `HKLM\SYSTEM\CurrentControlSet\Services\NTDS\Parameters\LDAPServerIntegrity` | `2` (require) |
| Channel binding | same key, `LdapEnforceChannelBinding` | `1` (when supported), then `2` (always) |
| Client LDAP logging | `...\NTDS\Diagnostics\16 LDAP Interface Events` | `2` while investigating, then back to `0` |

Set these with Group Policy. New Windows Server 2025 directories require signing by default, so test clients before adding such a server.

## Rollout

| Ring | Scope | Gate to continue |
|---|---|---|
| 0 | Audit everywhere | Every client in event 2889 has an owner |
| 1 | IT clients and one test server | One clean week |
| 2 | Member servers by application | Application owner signs off |
| 3 | Remaining clients | Service desk trend is normal |
| 4 | Domain controllers, one at a time | No new 2888 or 3039 from a business system |

Domain controllers come **last** for LDAP enforcement, because that is where one change affects everyone. They come **first** for auditing.

## Field notes

- Event 2887 gives a count. It does not name the client. Turn on 2889 for a short window.
- Event 3039 needs channel binding set to 1 or 2 and diagnostic level 2. Silence at value 0 proves nothing.
- Signing does not protect a simple bind. Move those clients to TLS or Kerberos.
- Printers, appliances and old HR systems are the usual last clients. Start vendor calls early.
- Credential Guard is best enabled before the device joins the domain. On existing devices, rotate exposed admin passwords after enabling.

**Way back:** set the policy to its previous value on one domain controller, confirm the client works, then decide. Do not remove the audit settings.

## Framework alignment

| Framework | Mapping |
|---|---|
| Well-Architected Framework | Security SE:05, SE:07 and SE:08; Reliability through ringed change |
| Cloud Adoption Framework | Secure and Manage |
| Zero Trust | Assume breach; least privilege |
| Microsoft cloud security benchmark | Identity Management (IM), Privileged Access (PA), Posture and Vulnerability Management (PV) |
| ISO/IEC 27001:2022 Annex A | A.8.5, A.8.9, A.8.20 |

## References

- [LDAP signing](https://learn.microsoft.com/windows-server/identity/ad-ds/ldap-signing)
- [LDAP channel binding](https://learn.microsoft.com/windows-server/identity/ad-ds/ldap-channel-binding)
- [Protected Users](https://learn.microsoft.com/windows-server/security/credentials-protection-and-management/protected-users-security-group)
- [Credential Guard](https://learn.microsoft.com/windows/security/identity-protection/credential-guard/configure)

[Repository home](../README.md)
