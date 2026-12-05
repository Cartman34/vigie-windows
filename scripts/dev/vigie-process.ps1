# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    The ONLY way an agent may stop a process here, and it can only reach Vigie's own.

    WHY. On 05/12 fourteen `wsl.exe` processes were killed after being called frozen; only the ones Vigie had
    spawned in batches were. The others were the owner's working sessions. The guarantee therefore cannot be the
    agent's judgement about which process belongs to whom: it has to be the code. `scripts/hooks/no-kill.ps1`
    refuses every killing command, and lets through only what comes through this file.

    It exists because the owner's standing rule is that Vigie must always be killable and restartable.

    IT DECIDES NOTHING ITSELF. Whether a process is Vigie's is answered by `Test-VigieProcess`, which the product
    has carried since 29/09 and which check-layers keeps honest: a PowerShell whose command line names BOTH our
    installation AND one of our scripts. An unreadable command line proves nothing, so it answers no -- and in
    an unelevated session the server app's command line is unreadable, so this script will find nothing and
    refuse to act. That is the right answer, not a gap: it never kills what it cannot prove.

    Usage:
      pwsh -File scripts/dev/vigie-process.ps1 -Action list       # what is running, and nothing more
      pwsh -File scripts/dev/vigie-process.ps1 -Action stop       # the task stopped, then the listener if it is ours
      pwsh -File scripts/dev/vigie-process.ps1 -Action restart    # the same, then started again
#>
param(
    [ValidateSet('list', 'stop', 'restart')][string]$Action = 'list',
    [int]$Port = 0
)

$ErrorActionPreference = 'Stop'
$backend = (Resolve-Path (Join-Path $PSScriptRoot '..\..\apps\backend-pode')).Path
. (Join-Path $backend 'lib/common.ps1')
if (-not $Port) { $Port = [int](Get-Config -Backend $backend).Port }
$taskName = Get-ServiceTaskName

<#
    WHAT IS RUNNING, SAID BEFORE ANYTHING IS TOUCHED -- and said process by process, with the proof for each.

    Group by group was exactly the mistake of 05/12: fourteen processes described by one word that had only been
    established for some of them. So each line here carries its own verdict, and a line that says "indécidable"
    is a line that will not be acted on.
#>
function Show-State {
    "Tâche « $taskName » : $((Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue).State)"
    $listener = Get-PortListener -Port $Port
    if (-not $listener) {
        "Port $Port : personne n'écoute."
        return
    }
    $owner = [int]$listener.OwningProcess
    $ours = Test-VigieProcess -ProcessId $owner -Backend $backend
    "Port $Port tenu par le processus $owner — " + $(if ($ours) { 'à Vigie, prouvé par sa ligne de commande.' }
                                                    else { 'INDÉCIDABLE depuis cette session : ligne de commande illisible ou étrangère. Rien ne sera touché.' })
    foreach ($child in @(Get-ProcessDescendants -ProcessId $owner)) {
        $id = [int]"$($child.ProcessId)"
        if ($id -le 0) { continue }
        "  descendant $id — " + $(if (Test-VigieProcess -ProcessId $id -Backend $backend) { 'à Vigie' } else { 'indécidable' })
    }
}

Show-State
if ($Action -eq 'list') { return }

# STOPPING IS THE PRODUCT'S OWN GESTURE: it stops the task, then the listener only if Test-VigieProcess says it is
# ours, and says so when it is not. Nothing of that judgement is re-written here.
$stopped = Stop-ServerApp -Backend $backend -Port $Port
"Arrêt demandé : $stopped"
if ($Action -eq 'stop') { Show-State; return }

Start-Sleep -Seconds 3
Start-ScheduledTask -TaskName $taskName
"Tâche « $taskName » relancée."
Show-State
