# @author Florent HAZARD <f.hazard@sowapps.com>
<# Sonde : ressources (RAM / CPU / uptime). LECTURE SEULE, rapide.

   EVERY ALERT GIVES ITS REASONS (doc/en/developing/modules.md, section "What a card must say"). On 18/09 the card said
   "RAM 93 %" and nothing else, while the virtual machine of WSL held 14 GB and Windows warned of saturation: the
   committed memory, the figure those warnings follow, was not even shown. #>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS PROBE USES (lib/pieces.ps1). The whole library costs 1 500 ms and 62 Mo in a
# process whose job is one card -- and a probe is run INSIDE the worker, which has already paid for it once.
# The list is what this file CALLS; pieces.ps1 adds what those pieces need in turn, read from their @uses:
# headers, so it stays true without being maintained here. The files beside the pieces are always all taken:
# a piece's own code may say Get-Label, and a $script: variable is read in the scope of the script running.
. (Join-Path $backend 'lib/pieces.ps1')
$vigieLib = Join-Path $backend 'lib'
foreach ($piece in (Get-VigiePieceFiles -LibDir $vigieLib -Pieces @('contract'))) { . $piece }
foreach ($sideFile in (Get-VigieSideFiles -LibDir $vigieLib)) { . $sideFile }
$fr = [Globalization.CultureInfo]::GetCultureInfo('fr-FR')
# ASKED OF WINDOWS DIRECTLY (scripts/lib/system-metrics.ps1): through WMI these readings took 1.7 s on 18/09.
$memory = Get-MemoryStatus
$freeGB = if ($memory) { [math]::Round($memory.AvailPhys/1GB,1) } else { 0 }
$totGB  = if ($memory) { [math]::Round($memory.TotalPhys/1GB,1) } else { 0 }
$ramPct = if ($totGB) { [math]::Round(($totGB-$freeGB)/$totGB*100) } else { 0 }
# THE COMMITTED MEMORY AGAINST ITS LIMIT (physical memory plus page file): when it reaches the limit, Windows refuses
# allocations and warns of saturation, whatever the free RAM says.
$commitGB = if ($memory) { $memory.CommitUsed/1GB } else { 0 }
$limitGB  = if ($memory) { $memory.CommitLimit/1GB } else { 0 }
$commitPct = if ($limitGB) { [math]::Round($commitGB/$limitGB*100) } else { 0 }
# THE PAGE FILE APART FROM THE RAM: the committed memory's limit is the two added, and on 18/09 a 32 GB computer read
# "49 GB" without anything saying which part was disk. Read from the kernel in 1 ms (Win32_PageFileUsage: 134 ms).
$pageFile = Get-PageFileStatus
$cpuLoad = Get-ProcessorLoad
$cpu = if ($null -ne $cpuLoad) { $cpuLoad } else { 0 }
$up = [TimeSpan]::FromMilliseconds([Environment]::TickCount64)
$upTxt = "{0}j {1}h {2}m" -f $up.Days, $up.Hours, $up.Minutes

$ramStatus    = if ($ramPct -ge 90) { 'warn' } else { 'ok' }
$commitStatus = if ($commitPct -ge 97) { 'error' } elseif ($commitPct -ge 90) { 'warn' } else { 'ok' }
$cpuStatus    = if ($cpu -ge 90) { 'warn' } else { 'neutral' }

# WHO CONSUMES, grouped by application: one line per process name, summed. Measured only when something alerts, so
# that a quiet card costs nothing more. A technical name is shown with its Windows description (D64).
#
# TWO FIGURES, NEVER ONE FOR THE OTHER: what is really IN RAM (the private working set, the Task Manager's "Memory"
# column) and what is COMMITTED (counted against the limit of RAM plus page file). Until 18/09 the table showed the
# committed memory under the word "memory": 14.4 GB for WSL while 12.4 GB of it was in RAM. Both come from one kernel
# call (Get-ProcessMemoryUse, 23 ms), checked by process id against Windows's counters: same 23.1 GB in total.
# Processes Windows gives no description for, named by what they are.
$script:KnownProcessNames = @{ 'vmmemWSL' = 'Sous-système Linux WSL'; 'vmmem' = 'Mémoire des invités Hyper-V' }
function Get-TopMemoryApplications {
    param([int]$Count = 10, [ValidateSet('Ram', 'Committed')][string]$SortBy = 'Ram')
    $use = Get-ProcessMemoryUse
    $groups = @(Get-Process -ErrorAction SilentlyContinue | Group-Object ProcessName | ForEach-Object {
        $ram = 0.0; $committed = 0.0
        foreach ($p in $_.Group) { if ($use.ContainsKey($p.Id)) { $ram += $use[$p.Id].Ram; $committed += $use[$p.Id].Committed } }
        [pscustomobject]@{ Name = $_.Name; Description = ''; Count = $_.Count; Ram = $ram; Committed = $committed; Group = $_.Group }
    } | Sort-Object $SortBy -Descending | Select-Object -First $Count)
    # THE DESCRIPTION IS READ FOR THE LINES SHOWN ONLY: reading it for three hundred processes took seconds (18/09).
    foreach ($g in $groups) {
        if ($script:KnownProcessNames.ContainsKey($g.Name)) { $g.Description = $script:KnownProcessNames[$g.Name]; continue }
        foreach ($p in $g.Group) { try { if ($p.Description) { $g.Description = "$($p.Description)"; break } } catch { } }
    }
    return $groups
}
function Format-ApplicationName {
    param($Application)
    if ($Application.Description -and $Application.Description -ne $Application.Name) { return ($Application.Description + ' (' + $Application.Name + ')') }
    return $Application.Name
}
function Format-Gb { param([double]$Bytes) return (($Bytes / 1GB).ToString('N1', $fr) + ' Go') }

$memoryGuide = $null
$memoryTable = $null
$ramReason = $null
$commitReason = $null
if ($ramStatus -ne 'ok' -or $commitStatus -ne 'ok') {
    # Sorted by what alerts: the RAM when it is full, the committed memory when only the limit is near.
    $sortBy = if ($ramStatus -ne 'ok') { 'Ram' } else { 'Committed' }
    $top = @(Get-TopMemoryApplications -SortBy $sortBy)
    if ($top.Count) {
        $rows = @(foreach ($a in $top) { ,@((Format-ApplicationName $a), "$($a.Count)", (Format-Gb $a.Ram), (Format-Gb $a.Committed)) })
        $memoryTable = @{ columns = @('Application', 'Processus', 'En mémoire vive', 'Engagée'); rows = $rows }
        $byRam = @($top | Sort-Object Ram -Descending | Select-Object -First 3)
        $byCommitted = @($top | Sort-Object Committed -Descending | Select-Object -First 3)
        $ramReason = 'En mémoire vive, surtout ' + ((@($byRam | ForEach-Object { $_.Name + ' ' + (Format-Gb $_.Ram) })) -join ', ')
        $commitReason = 'Mémoire engagée, surtout ' + ((@($byCommitted | ForEach-Object { $_.Name + ' ' + (Format-Gb $_.Committed) })) -join ', ')
        $memoryGuide = "Ce qui occupe le plus la mémoire vive : " + ((@($byRam | ForEach-Object { (Format-ApplicationName $_) + ' : ' + (Format-Gb $_.Ram) })) -join ' ; ') + '.' +
                       [Environment]::NewLine + [Environment]::NewLine +
                       "« En mémoire vive » est ce que l'application occupe réellement en mémoire vive ; « Engagée » est ce qu'elle s'est réservé, compté face à la limite de la mémoire vive et du fichier d'échange. " +
                       "Fermer ou redémarrer l'application la plus lourde libère sa part ; le Gestionnaire des tâches permet de le faire."
    }
}

$cpuGuide = $null
$cpuTable = $null
$cpuReason = $null
if ($cpuStatus -ne 'neutral') {
    # The processor share needs two readings: the processor time used between them, per application.
    $first = @{}
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) { try { $first[$p.Id] = $p.TotalProcessorTime.TotalMilliseconds } catch { } }
    $watch = [Diagnostics.Stopwatch]::StartNew()
    Start-Sleep -Milliseconds 500
    $elapsed = $watch.Elapsed.TotalMilliseconds * [Environment]::ProcessorCount
    $cpuTop = @(Get-Process -ErrorAction SilentlyContinue | Group-Object ProcessName | ForEach-Object {
        $used = 0.0
        foreach ($p in $_.Group) { try { if ($first.ContainsKey($p.Id)) { $used += $p.TotalProcessorTime.TotalMilliseconds - $first[$p.Id] } } catch { } }
        [pscustomobject]@{ Name = $_.Name; Count = $_.Count; Pct = $(if ($elapsed) { 100 * $used / $elapsed } else { 0 }) }
    } | Where-Object Pct -gt 0.5 | Sort-Object Pct -Descending | Select-Object -First 8)
    if ($cpuTop.Count) {
        $cpuTable = @{ columns = @('Application', 'Processus', 'Processeur'); rows = @(foreach ($a in $cpuTop) { ,@($a.Name, "$($a.Count)", ([math]::Round($a.Pct).ToString() + ' %')) }) }
        $cpuReason = 'Surtout ' + ((@($cpuTop | Select-Object -First 3 | ForEach-Object { $_.Name + ' ' + [math]::Round($_.Pct) + ' %' })) -join ', ')
        $cpuGuide = "Ce qui occupe le plus le processeur : " + ((@($cpuTop | Select-Object -First 3 | ForEach-Object { $_.Name + ' : ' + [math]::Round($_.Pct) + ' %' })) -join ' ; ') + '.'
    }
}

$usedGB = $totGB - $freeGB
$ramValue = $usedGB.ToString('N1', $fr) + ' Go sur ' + $totGB.ToString('N1', $fr) + ' (' + $ramPct + ' %)'
$pageTotalGB = if ($pageFile) { $pageFile.Total / 1GB } else { 0 }
$commitValue = $commitGB.ToString('N1', $fr) + ' Go sur ' + $limitGB.ToString('N1', $fr) +
               $(if ($pageFile) { ' : mémoire vive ' + $totGB.ToString('N1', $fr) + ' Go + fichier d''échange ' + $pageTotalGB.ToString('N1', $fr) + ' Go' } else { '' })
$pageStatus = 'neutral'
$pageValue = 'Illisible'
if ($pageFile) {
    if ($pageFile.Total -le 0) { $pageValue = 'Aucun' }
    else {
        $pagePct = [math]::Round(100 * $pageFile.Used / $pageFile.Total)
        $pageStatus = if ($pagePct -ge 80) { 'warn' } else { 'neutral' }
        $pageValue = ($pageFile.Used / 1GB).ToString('N1', $fr) + ' Go utilisés sur ' + $pageTotalGB.ToString('N1', $fr) + ' (' + $pagePct + ' %), pic ' + ($pageFile.Peak / 1GB).ToString('N1', $fr) + ' Go'
    }
}
$worst = if ($commitStatus -eq 'error') { 'error' } elseif ($ramStatus -eq 'warn' -or $commitStatus -eq 'warn' -or $cpuStatus -eq 'warn') { 'warn' } else { 'ok' }
# A PERMANENT button (D114): seeing WHO is consuming is the natural sequel to "how much is consumed", whether the
# machine is well or not.
# SCOPE: the computer's loads, every session added together.
New-ModuleObject -Id 'perf' -Theme 'system' -Label 'Ressources' -Scope 'machine' -Status $worst -Fields @(
    New-Field -Key 'ramUsed' -Label 'RAM utilisée' -Value $ramValue -Kind 'text' -Status $ramStatus `
        -FixAction $(if ($ramStatus -ne 'ok') { 'open-task-manager' } else { $null }) -Guide $memoryGuide -Table $memoryTable -Reason $(if ($ramStatus -ne 'ok') { $ramReason } else { $null }) `
        -Help 'Mémoire vive utilisée, face à la mémoire vive installée.'
    New-Field -Key 'commit' -Label 'Mémoire engagée' -Value $commitValue -Kind 'text' -Status $commitStatus `
        -FixAction $(if ($commitStatus -ne 'ok') { 'open-task-manager' } else { $null }) -Guide $memoryGuide -Table $memoryTable -Reason $(if ($commitStatus -ne 'ok') { $commitReason } else { $null }) `
        -Help "Mémoire promise aux applications, face à sa limite (mémoire vive plus fichier d'échange). Quand elle atteint la limite, Windows refuse de nouvelles allocations et alerte de saturation, même s'il reste de la mémoire vive libre."
    New-Field -Key 'pageFile' -Label "Fichier d'échange" -Value $pageValue -Kind 'text' -Status $pageStatus `
        -Help "Ce que Windows a écrit sur le disque faute de place en mémoire vive, face à la taille du fichier d'échange. Il s'ajoute à la mémoire vive pour former la limite de la mémoire engagée."
    New-Field -Key 'ramFree' -Label 'RAM libre'    -Value $freeGB  -Kind 'number' -Unit 'Go' -Status 'neutral'                                        -Help 'Mémoire vive disponible.'
    New-Field -Key 'cpu'     -Label 'CPU'          -Value $cpu     -Kind 'number' -Unit '%'  -Status $cpuStatus `
        -FixAction $(if ($cpuStatus -ne 'neutral') { 'open-task-manager' } else { $null }) -Guide $cpuGuide -Table $cpuTable -Reason $cpuReason `
        -Help 'Charge processeur instantanée.'
    New-Field -Key 'uptime'  -Label 'Uptime'       -Value $upTxt   -Kind 'text'               -Status 'neutral'                                        -Help 'Durée depuis le dernier démarrage de Windows.'
) `
    -Actions @(New-Action -Id 'open-task-manager' -Label 'Gestionnaire des tâches' -Kind 'manual' -Severity 'info' `
                          -Help 'Ouvre le Gestionnaire des tâches : qui consomme la mémoire et le processeur, en détail.')
