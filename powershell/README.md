# PowerShell

> Two read-only scripts for evidence before and after a change.

## In plain words

Two scripts that read information and report it. They change nothing in Active Directory.

<details>
<summary><b>Words used on this page</b></summary>

| Word | Meaning |
|---|---|
| LDAP | The protocol that applications use to read Active Directory |

</details>

| Script | Purpose |
|---|---|
| [Get-ADHardeningBaseline.ps1](Get-ADHardeningBaseline.ps1) | LDAP settings, delegation, weak account flags, privileged accounts |
| [Test-DomainControllerCutover.ps1](Test-DomainControllerCutover.ps1) | Pass or fail checks before and after a role move |

An empty registry value means *not configured*, so the default for that Windows version applies. It does not mean *secure*.

[Repository home](../README.md)
