<#
.SYNOPSIS
  Read-only checks before and after moving domain controller roles.
.EXAMPLE
  ./Test-DomainControllerCutover.ps1 -NewDomainController '<NEW_DC_FQDN>'
.NOTES
  Module: ActiveDirectory. Run from an admin workstation with rights to query domain controllers.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$NewDomainController)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

# Runs one check and always returns a result, so one failure does not stop the others.
function Test-Step([string]$Name, [scriptblock]$Check) {
    try { $detail = & $Check; [pscustomobject]@{ Check = $Name; Result = 'PASS'; Detail = $detail } }
    catch { [pscustomobject]@{ Check = $Name; Result = 'FAIL'; Detail = $_.Exception.Message } }
}

$results = @(
    Test-Step 'Is a writable domain controller' {
        $dc = Get-ADDomainController -Identity $NewDomainController
        if ($dc.IsReadOnly) { throw 'Read-only domain controller' }
        "$($dc.OperatingSystem), site $($dc.Site)"
    }
    Test-Step 'Is a global catalog' { if (-not (Get-ADDomainController -Identity $NewDomainController).IsGlobalCatalog) { throw 'Not a global catalog' }; 'Yes' }
    # DNS, Kerberos, RPC, LDAP, SMB and LDAPS.
    foreach ($port in 53, 88, 135, 389, 445, 636) {
        Test-Step "Port $port" { if (-not (Test-NetConnection $NewDomainController -Port $port -WarningAction SilentlyContinue).TcpTestSucceeded) { throw 'Closed' }; 'Open' }
    }
    Test-Step 'SYSVOL and NETLOGON shared' {
        foreach ($share in 'SYSVOL', 'NETLOGON') { if (-not (Test-Path "\\$NewDomainController\$share")) { throw "$share missing" } }
        'Both available'
    }
    Test-Step 'Replication failures' {
        $failures = @(Get-ADReplicationFailure -Target $NewDomainController | Where-Object FailureCount -GT 0)
        if ($failures) { throw "$($failures.Count) partner(s) failing" }
        'None'
    }
    Test-Step 'Time source' {
        # A local clock as source means the server is not synchronized.
        $source = (& w32tm.exe /query /computer:$NewDomainController /source) -join ' '
        if ($LASTEXITCODE -ne 0 -or $source -match 'Local CMOS|Free-running') { throw "Bad source: $source" }
        $source
    }
)
# Show who holds the FSMO roles. Compare this before and after the move.
$domain = Get-ADDomain
$forest = Get-ADForest
$results | Format-Table -AutoSize -Wrap
[pscustomobject]@{
    PDCEmulator = $domain.PDCEmulator; RIDMaster = $domain.RIDMaster; InfrastructureMaster = $domain.InfrastructureMaster
    SchemaMaster = $forest.SchemaMaster; DomainNamingMaster = $forest.DomainNamingMaster
} | Format-List
# Exit code 1 lets a scheduled task or pipeline see the failure.
if ($results.Result -contains 'FAIL') { exit 1 }
