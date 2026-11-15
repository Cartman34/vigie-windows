# @author Florent HAZARD <f.hazard@sowapps.com>
<# Probe: the processes of Vigie itself -- the server app and everything it started (CORE-SELFWATCH). READ ONLY.

   Why it exists: on 17/09 the game resident was re-armed while alive, 115 copies held 19 GB, and the memory and the
   network ports of the computer ran out. No card counted Vigie's own processes: the user saw a slow computer and
   "server unreachable", nothing that pointed at Vigie.

   The tree comes from one snapshot of Windows (scripts/lib/system-metrics.ps1, 15 ms for 570 processes). Vigie stops
   none of these processes on its own: the card names them, and the user decides. #>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS PROBE USES (lib/pieces.ps1). The whole library costs 1 500 ms and 62 Mo in a
# process whose job is one card -- and a probe is run INSIDE the worker, which has already paid for it once.
# The list is what this file CALLS; pieces.ps1 adds what those pieces need in turn, read from their @uses:
# headers, so it stays true without being maintained here. The files beside the pieces are always all taken:
# a piece's own code may say Get-Label, and a $script: variable is read in the scope of the script running.
. (Join-Path $backend 'lib/pieces.ps1')
$vigieLib = Join-Path $backend 'lib'
foreach ($piece in (Get-VigiePieceFiles -LibDir $vigieLib -Pieces @('client-app', 'config', 'contract', 'operations', 'residents', 'scheduler', 'settings'))) { . $piece }
foreach ($sideFile in (Get-VigieSideFiles -LibDir $vigieLib)) { . $sideFile }
$fr = [Globalization.CultureInfo]::GetCultureInfo('fr-FR')

$maxCount  = [int](Get-ModuleSetting -Unit 'debug' -Key 'SelfMaxProcesses')
$maxMemory = [int](Get-ModuleSetting -Unit 'debug' -Key 'SelfMaxMemoryMb')

$cfg = Get-Config -Backend $backend
$listener = Get-PortListener -Port ([int]$cfg.Port)
$serverId = if ($listener) { [int]$listener.OwningProcess } else { 0 }

# Which resident each process is, from the state every resident writes.
$residentOf = @{}
$residentStates = @()
foreach ($declaration in @(Get-ResidentDeclarations -Backend $backend)) {
    $state = Get-ResidentState -Backend $backend -Key $declaration.Key
    if (Get-ResidentProcess -State $state) {
        $residentOf[[int]$state.processId] = $declaration.Label
        $residentStates += [pscustomobject]@{ Label = $declaration.Label; ProcessId = [int]$state.processId }
    }
}

$members = @()
if ($serverId) {
    $members += [pscustomobject]@{ ProcessId = $serverId; ParentId = 0; Name = 'pwsh.exe'; Role = 'App serveur' }
    foreach ($d in @(Get-ProcessDescendants -ProcessId $serverId)) {
        $role = if ($residentOf.ContainsKey($d.ProcessId)) { 'Résident ' + $residentOf[$d.ProcessId] }
                elseif ($d.Name -eq 'conhost.exe') { 'Console attachée' }
                elseif ($d.Name -eq 'pwsh.exe') { 'Tâche de fond' }
                else { 'Lancé par Vigie' }
        $members += [pscustomobject]@{ ProcessId = $d.ProcessId; ParentId = $d.ParentId; Name = $d.Name; Role = $role }
    }
}
# A RESIDENT OUTSIDE THE TREE is an orphan: its server was replaced and it kept running. It is still Vigie's. Only
# residents whose process is alive AND still theirs are listed above (Get-ResidentProcess): a reused id is not one.
$orphans = @()
foreach ($r in $residentStates) {
    if (@($members | Where-Object ProcessId -eq $r.ProcessId).Count) { continue }
    $orphans += $r
    $members += [pscustomobject]@{ ProcessId = $r.ProcessId; ParentId = 0; Name = 'pwsh.exe'; Role = 'Résident ' + $r.Label + ', hors de l''app serveur' }
}

# IN RAM AND COMMITTED, apart (Get-ProcessMemoryUse): the thresholds follow what is really in RAM.
$memoryUse = Get-ProcessMemoryUse
$totalBytes = 0.0
$rows = @()
foreach ($m in $members) {
    $bytes = 0.0
    $committed = 0.0
    $started = ''
    if ($memoryUse.ContainsKey($m.ProcessId)) { $bytes = $memoryUse[$m.ProcessId].Ram; $committed = $memoryUse[$m.ProcessId].Committed }
    try {
        $p = Get-Process -Id $m.ProcessId -ErrorAction Stop
        try { if ($p.StartTime) { $started = $p.StartTime.ToString('dd/MM HH:mm') } } catch { }
    } catch { }
    $totalBytes += $bytes
    $m | Add-Member -NotePropertyName Bytes -NotePropertyValue $bytes
    $rows += ,@($m.Role, $m.Name, "$($m.ProcessId)", (($bytes / 1MB).ToString('N0', $fr) + ' Mo'), (($committed / 1MB).ToString('N0', $fr) + ' Mo'), $started)
}
$totalMb = [math]::Round($totalBytes / 1MB)

$countStatus  = if (-not $serverId) { 'warn' } elseif ($members.Count -gt $maxCount -or $orphans.Count) { 'error' } else { 'ok' }
$memoryStatus = if ($totalMb -gt $maxMemory) { 'error' } else { 'ok' }

$reasons = @()
if ($members.Count -gt $maxCount) {
    $byRole = @($members | Group-Object Role | Sort-Object Count -Descending | Select-Object -First 2 | ForEach-Object { "$($_.Count) × $($_.Name)" })
    $reasons += ("$($members.Count) processus, seuil $maxCount : " + ($byRole -join ', '))
}
if ($orphans.Count) { $reasons += ('résident hors de l''app serveur : ' + ((@($orphans | ForEach-Object { "$($_.Label) (PID $($_.ProcessId))" })) -join ', ')) }
if ($totalMb -gt $maxMemory) {
    $heaviest = @($members | Sort-Object Bytes -Descending | Select-Object -First 2 | ForEach-Object { "$($_.Role) " + (($_.Bytes / 1MB).ToString('N0', $fr)) + ' Mo' })
    $reasons += ("$totalMb Mo, seuil $maxMemory : " + ($heaviest -join ', '))
}
$reason = if ($reasons.Count) { ($reasons -join ' ; ') } else { $null }
$guide = $null
if ($reasons.Count) {
    $guide = "Vigie occupe plus que prévu : " + $reason + '.' + [Environment]::NewLine + [Environment]::NewLine +
             "Le tableau nomme chaque processus avec son rôle. « Redémarrer le serveur » les remplace tous proprement ; Vigie n'arrête aucun processus d'elle-même."
}
$table = if ($rows.Count) { @{ columns = @('Rôle', 'Processus', 'PID', 'En mémoire vive', 'Engagée', 'Démarré'); rows = $rows } } else { $null }
$fix = if ($reasons.Count) { 'server-restart' } else { $null }

<#
    AND THE CLIENT APPS, WHICH NOBODY WAS WATCHING.

    On 28/09 one of them vanished mid-game without a line, and Vigie measured nothing for the rest of the evening
    without ever saying so. Its heartbeat is the proof (Update-ClientWatch): stopped while the account's session is still
    open, the client app should be there and is not. Each disappearance is written to var/history/client-vanished.jsonl
    with the game of the moment, and the permanent watch brings it back (Update-ClientWatch). This card only READS
    (Get-ClientWatchRows): a probe never acts.
#>
$clients = @(Get-ClientWatchRows -Backend $backend)
$missing = @($clients | Where-Object { $_.Status -ne 'ok' })
$clientStatus = if ($missing.Count) { 'warn' } else { 'ok' }
$clientRows = @()
foreach ($c in $clients) {
    $clientRows += ,@($c.Account, $c.Said, $(if ($c.ProcessId) { "$($c.ProcessId)" } else { '—' }),
                      $(if ($c.At) { $c.At.ToLocalTime().ToString('dd/MM HH:mm:ss') } else { '—' }))
}
$clientTable = if ($clientRows.Count) { @{ columns = @('Compte', 'État', 'PID', 'Dernier battement'); rows = $clientRows } } else { $null }
$clientReason = if ($missing.Count) { (@($missing | ForEach-Object { "$($_.Account) : $($_.Said.ToLower())" }) -join ' ; ') } else { $null }
<#
    "2 EN MARCHE" SAID NOTHING OF WHAT THE SECOND ONE WAS DOING. A client app in a session left open behind a user
    switch runs on a desktop nobody is looking at: it is not a fault, and it is not the same thing as a client app
    in front of somebody. The value counts those that are, and names the others.
#>
$clientsAside = @($clients | Where-Object { "$($_.Session)" -ne 'active' }).Count
$clientValue = "$(@($clients | Where-Object { "$($_.Session)" -eq 'active' }).Count) en marche" +
               $(if ($clientsAside) { ", $clientsAside en session déconnectée" } else { '' })
$clientGuide = if ($missing.Count) {
    "Une app cliente devrait battre toutes les huit secondes tant que la session de son compte est ouverte. " +
    $clientReason + '.' + [Environment]::NewLine + [Environment]::NewLine +
    "Sans elle, ce compte n'a plus d'icône, plus de notification, et plus rien ne demande de recalcul : Vigie cesse de mesurer. " +
    "Chaque disparition est consignée avec le jeu en cours, dans l'historique de Vigie. Elle repart à la prochaine ouverture de session, " +
    "ou tout de suite avec « Réparer les tâches »."
} else { $null }

<#
    AND WHAT THE SERVER COMPUTES BY ITSELF (D124): the scheduler's declared computations, their interval in the modes
    active right now, the one that is running, the one that failed, and the one that overstays its limit. Read only
    (Get-RefreshRows): the pass that decides and launches belongs to the watch loop, never to a card.
#>
$refresh = @(Get-RefreshRows -Backend $backend)
$refreshBad = @($refresh | Where-Object { $_.Status -ne 'ok' })
$refreshRows = @()
foreach ($r in $refresh) {
    $refreshRows += ,@($r.Key, $r.Said, $(if ($r.Ms) { "$($r.Ms) ms" } else { '—' }),
                       $(if ($r.At) { $r.At.ToLocalTime().ToString('dd/MM HH:mm:ss') } else { '—' }))
}
$refreshTable = if ($refreshRows.Count) { @{ columns = @('Calcul', 'État', 'Dernière durée', 'Dernière fin'); rows = $refreshRows } } else { $null }
$refreshReason = if ($refreshBad.Count) { (@($refreshBad | ForEach-Object { "$($_.Key) : $($_.Said)" }) -join ' ; ') } else { $null }

$fields = @(
    New-Field -Key 'count' -Label 'Processus de Vigie' -Value $(if ($serverId) { $members.Count } else { 'App serveur introuvable' }) `
        -Kind $(if ($serverId) { 'number' } else { 'text' }) -Status $countStatus -Table $table -Guide $guide -Reason $reason -FixAction $fix `
        -Help "L'app serveur et tout ce qu'elle a lancé : résidents, tâches de fond, consoles. Au-delà du seuil réglé dans les paramètres du module, la carte alerte."
    New-Field -Key 'memory' -Label 'Mémoire de Vigie' -Value $totalMb -Kind 'number' -Unit 'Mo' -Status $memoryStatus -Reason $(if ($memoryStatus -ne 'ok') { $reason } else { $null }) `
        -FixAction $(if ($memoryStatus -ne 'ok') { 'server-restart' } else { $null }) -Guide $(if ($memoryStatus -ne 'ok') { $guide } else { $null }) `
        -Help "Mémoire vive réellement occupée par tous les processus de Vigie réunis."
    New-Field -Key 'refresh' -Label 'Calculs planifiés' `
        -Value $(if ($refreshBad.Count) { "$($refreshBad.Count) en défaut" } else { "$($refresh.Count) planifié(s)" }) `
        -Kind 'text' -Status $(if ($refreshBad.Count) { 'warn' } else { 'ok' }) -Table $refreshTable -Reason $refreshReason `
        -Help "Ce que l'app serveur calcule d'elle-même, sans que personne ne regarde : son intervalle dépend du mode en cours. Un calcul en échec est mis en attente, un calcul trop long est signalé — jamais arrêté."
    New-Field -Key 'clients' -Label 'Apps clientes' `
        -Value $(if ($missing.Count) { "$($missing.Count) disparue(s)" } else { $clientValue }) `
        -Kind 'text' -Status $clientStatus -Table $clientTable -Reason $clientReason -Guide $clientGuide `
        -FixAction $(if ($missing.Count) { 'repair-tasks' } else { $null }) `
        -Help "Une app cliente par compte : son battement de cœur dit qu'elle est là. Un compte sans session ouverte n'en a pas, et ce n'est pas un défaut."
)
<#
    THE WATCH TASKS, AND THE ONE THAT NEVER RETURNS.

    Vigie does seven jobs by itself every thirty seconds. While they hold their ceiling this line is green and says
    little. The moment one overruns, it names it -- and since the module declares it as a notification, the bubble
    leaves on its own: every error reaches the user (07/10).

    The lateness is read from the LIVE mark, not from a memory: a hung task never finished, so it could never write
    anything. The reading is what judges.
#>
$watchRunning = @(Get-RunningOperations -Backend $backend -IncludeWatch | Where-Object { "$($_.module)" -eq 'veille' })
$watchLate = @($watchRunning | Where-Object { $_.overdue })
$watchStatus = if ($watchLate.Count) { 'error' } else { 'ok' }
$watchValue = if ($watchLate.Count) { $watchLate[0].label } else { Get-Label 'self.veille-a-l-heure' }
$watchReason = if ($watchLate.Count) { Get-Label 'self.veille-bloquee' $watchLate[0].label $watchLate[0].seconds $watchLate[0].maxSeconds } else { '' }
$fields += New-Field -Key 'watch' -Label 'Tâches de veille' -Value $watchValue -Kind 'text' -Status $watchStatus `
    -Reason $watchReason `
    -Help "Les travaux que Vigie lance d'elle-même toutes les trente secondes : relevé des sentinelles, calculs de cartes dus, espace disque, WSL, ports réseau. Chacun a un plafond ; au-delà, il est dit bloqué." `
    -Guide $(if ($watchLate.Count) {
        (Get-Label 'self.veille-bloquee-guide' $watchLate[0].label $watchLate[0].seconds $watchLate[0].maxSeconds)
    } else { Get-Label 'self.veille-guide' })

$worst = if ($countStatus -eq 'error' -or $memoryStatus -eq 'error' -or $watchStatus -eq 'error') { 'error' }
         elseif ($countStatus -eq 'warn' -or $clientStatus -eq 'warn' -or $refreshBad.Count) { 'warn' } else { 'ok' }
# SCOPE: Vigie's own processes, every session together.
New-ModuleObject -Id 'vigie-self' -Theme 'debug' -Label 'Processus de Vigie' -Scope 'machine' -Status $worst -Fields $fields
