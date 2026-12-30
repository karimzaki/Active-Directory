# Move a domain controller, time and DHCP without a bad Monday

> How to replace a server that everybody depends on, with a way back at every step.

## In plain words

We replaced an old server that did three jobs: it checked sign-ins (domain controller), it set the time for the whole network, and it gave computers their network addresses (DHCP). A mistake in any of them stops everybody. This guide treats them as three separate moves. In each move, the first steps are the ones you can undo quickly.

<details>
<summary><b>Words used on this page</b></summary>

| Word | Meaning |
|---|---|
| PDC Emulator | The domain controller that sets the time and handles some password work |
| FSMO | Special single-owner roles of domain controllers |
| DHCP | The service that gives network addresses to computers |

</details>

## Scope

Replace an old domain controller that also holds the PDC Emulator role and DHCP. Treat them as **three** projects that share a server.

## 1. New domain controller

| Step | Check before moving on |
|---|---|
| Give the new server its **own** permanent address | Do not plan to reuse the old one while the old server stays online |
| Promote and replicate | `repadmin /replsummary` clean, SYSVOL shared |
| Add it to site, DNS and firewall rules | Clients in its site can sign in |
| Install Defender for Identity sensor and log collection | Events arrive before the server carries load |
| Move FSMO roles | `netdom query fsmo` shows the new owner |

Run [Test-DomainControllerCutover.ps1](../powershell/Test-DomainControllerCutover.ps1) before and after.

## 2. Time

Only the PDC Emulator in the forest root should use an external source. All others follow the domain.

```powershell
# On the new PDC Emulator
w32tm /config /manualpeerlist:"<NTP_SOURCE_1>,0x8 <NTP_SOURCE_2>,0x8" /syncfromflags:manual /reliable:yes /update
Restart-Service w32time
w32tm /resync /rediscover
w32tm /query /status

# On the old PDC Emulator and other domain controllers
w32tm /config /syncfromflags:domhier /reliable:no /update
Restart-Service w32time
```

Accept the change only when `w32tm /query /source` shows an external source on the new PDC Emulator and a domain controller on the others.

## 3. DHCP: import before cutover

| Order | Action | Reversible? |
|---|---|---|
| 1 | Export while the old server is live | Yes |
| 2 | Import to the new server while its service is stopped and unauthorized | Yes |
| 3 | Compare scopes, options, reservations and exclusions | Yes |
| 4 | Stop the old service, export and import the latest leases | Yes |
| 5 | Authorize and start the new service | Yes |
| 6 | Point the relay to the new server only | Yes |
| 7 | Watch new leases and renewals for a full lease period | Yes |

A relay that points to **both** servers is a short staging state, not a design. Record the date it must end.

**Decommission in this order:** deactivate scopes, remove from the relay, stop the service, remove authorization, uninstall the role. Each step costs more to undo than the one before.

## Do not blame the domain controller too early

A new server showed Schannel event 36871 after promotion. The source was monitoring and management agents, not the directory service. Read the process ID in the event, match it to a service, and restart that service before you touch certificates.

## Framework alignment

| Framework | Mapping |
|---|---|
| Well-Architected Framework | Reliability; Operational Excellence; Security SE:08 |
| Cloud Adoption Framework | Plan, Ready and Manage |
| Zero Trust | Assume breach |
| Microsoft cloud security benchmark | Asset Management (AM), Backup and Recovery (BR) |
| ISO/IEC 27001:2022 Annex A | A.8.14, A.8.17, A.8.32 |

## References

- [Transfer FSMO roles](https://learn.microsoft.com/troubleshoot/windows-server/active-directory/view-transfer-fsmo-roles)
- [Windows Time service tools](https://learn.microsoft.com/windows-server/networking/windows-time-service/windows-time-service-tools-and-settings)
- [Export-DhcpServer](https://learn.microsoft.com/powershell/module/dhcpserver/export-dhcpserver)

[Repository home](../README.md)
