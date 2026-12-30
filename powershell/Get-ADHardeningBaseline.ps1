<#
.SYNOPSIS
  Reads Active Directory hardening state and writes CSV evidence. Makes no changes.
.EXAMPLE
  ./Get-ADHardeningBaseline.ps1 -OutputFolder ./baseline
.NOTES
  Modules: ActiveDirectory. Remote PowerShell to domain controllers is needed for registry values.
  The output names accounts and servers. Store it as confidential and outside source control.
#>
[CmdletBinding()]
param([string]$OutputFolder = './ad-baseline')
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
$null = New-Item -ItemType Directory -Path $OutputFolder -Force

$controllers = Get-ADDomainController -Filter *
# LDAP and NTLM settings are registry values, so each domain controller is asked directly.
$ldap = foreach ($dc in $controllers) {
    try {
        Invoke-Command -ComputerName $dc.HostName -ScriptBlock {
            $p = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\NTDS\Parameters'
            $lsa = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
            [pscustomobject]@{
                LdapServerIntegrity        = $p.LDAPServerIntegrity
                LdapEnforceChannelBinding  = $p.LdapEnforceChannelBinding
                LmCompatibilityLevel       = $lsa.LmCompatibilityLevel
            }
        } | Select-Object @{ n = 'DomainController'; e = { $dc.HostName } }, LdapServerIntegrity, LdapEnforceChannelBinding, LmCompatibilityLevel
    } catch {
        [pscustomobject]@{ DomainController = $dc.HostName; LdapServerIntegrity = 'UNREACHABLE'; LdapEnforceChannelBinding = $null; LmCompatibilityLevel = $null }
    }
}
$ldap | Export-Csv "$OutputFolder/ldap-settings.csv" -NoTypeInformation

# userAccountControl bits, evaluated by the server with the bitwise AND rule
$flags = [ordered]@{
    PasswordNotRequired      = 32
    ReversibleEncryption     = 128
    UnconstrainedDelegation  = 524288
    KerberosDesOnly          = 2097152
    PreAuthNotRequired       = 4194304
    ProtocolTransition       = 16777216
}
# Domain controllers always have unconstrained delegation. That is normal, so they are left out of the finding.
$dcNames = $controllers.Name
$accounts = foreach ($flag in $flags.GetEnumerator()) {
    Get-ADObject -LDAPFilter "(&(|(objectClass=user)(objectClass=computer))(userAccountControl:1.2.840.113556.1.4.803:=$($flag.Value)))" -Properties sAMAccountName, userAccountControl |
        Where-Object { -not ($flag.Key -eq 'UnconstrainedDelegation' -and $_.Name -in $dcNames) } |
        Select-Object @{ n = 'Finding'; e = { $flag.Key } }, sAMAccountName, ObjectClass, @{ n = 'Enabled'; e = { -not ($_.userAccountControl -band 2) } }
}
$accounts | Export-Csv "$OutputFolder/account-flags.csv" -NoTypeInformation

# adminCount=1 finds accounts that are, or were, in a protected admin group.
$protected = (Get-ADGroupMember 'Protected Users' -Recursive).SamAccountName
Get-ADUser -LDAPFilter '(adminCount=1)' -Properties AccountNotDelegated, PasswordLastSet, ServicePrincipalName |
    Select-Object SamAccountName, Enabled, AccountNotDelegated, PasswordLastSet,
        @{ n = 'InProtectedUsers'; e = { $_.SamAccountName -in $protected } },
        @{ n = 'HasSpn'; e = { [bool]$_.ServicePrincipalName } } |
    Export-Csv "$OutputFolder/privileged-accounts.csv" -NoTypeInformation

$ldap | Format-Table -AutoSize
$accounts | Group-Object Finding | Select-Object Count, Name | Format-Table -AutoSize
