# Evidence queries

> Four queries that show whether the hardening really works.

## In plain words

These four queries show the real state of your computers and domain controllers. They replace manual checks and screenshots. Run them before the project to see the problem, and after each step to prove progress.

<details>
<summary><b>Words used on this page</b></summary>

| Word | Meaning |
|---|---|
| NTLM | Old Windows sign-in method that attackers can misuse |

</details>

| Query | Answers |
|---|---|
| [hardening-coverage](hardening-coverage.kql) | Which control is weak, and on which ring? |
| [ntlm-by-target](ntlm-by-target.kql) | Which servers still depend on NTLM? |
| [ldap-cleartext-logons](ldap-cleartext-logons.kql) | Whose password is on the wire? |
| [risky-account-setting-changes](risky-account-setting-changes.kql) | Who is making accounts weaker? |

Run them in Microsoft Defender advanced hunting. They need Defender for Endpoint with vulnerability management and Defender for Identity sensors on every domain controller. Combine them with the [baseline script](../powershell/Get-ADHardeningBaseline.ps1), which reads the directory itself.

DCSync investigation is in [isoc](https://github.com/karimzaki/isoc).

[Repository home](../README.md)
