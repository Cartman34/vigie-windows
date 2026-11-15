# @author Florent HAZARD <f.hazard@sowapps.com>
<# A probe: the state of VIGIE ITSELF. READ ONLY.

   Intent: make visible from the application what cost time on 26/08 and was visible nowhere (D85) -- a start-up
   task aiming at an interpreter that had gone, a dependency installed for one account only, a shared
   installation twenty commits behind. None of that appeared anywhere, and the registry and the logs had to be
   searched by hand.
   Usage: it is run by the scheduler like any probe. Its module is born SWITCHED OFF: it is a troubleshooting
   tool, not an everyday card. #>


$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS PROBE USES (lib/pieces.ps1). The whole library costs 1 500 ms and 62 Mo in a
# process whose job is one card -- and a probe is run INSIDE the worker, which has already paid for it once.
# The list is what this file CALLS; pieces.ps1 adds what those pieces need in turn, read from their @uses:
# headers, so it stays true without being maintained here. The files beside the pieces are always all taken:
# a piece's own code may say Get-Label, and a $script: variable is read in the scope of the script running.
. (Join-Path $backend 'lib/pieces.ps1')
$vigieLib = Join-Path $backend 'lib'
foreach ($piece in (Get-VigiePieceFiles -LibDir $vigieLib -Pieces @('config', 'contract', 'elevation', 'format', 'operations', 'paths', 'residents', 'var', 'version', 'watch-engine'))) { . $piece }
foreach ($sideFile in (Get-VigieSideFiles -LibDir $vigieLib)) { . $sideFile }

$fields = @()
$eleve  = Test-IsElevated

# --- What is running ----------------------------------------------------------
$marque = Get-BuildStamp
$court  = if ($marque.commit) { $marque.commit.Substring(0, [Math]::Min(8, $marque.commit.Length)) } else { '' }
$fields += New-Field -Key 'version' -Label 'Version en cours' `
    -Value ($marque.version + $(if ($court) { ' · ' + $court } else { '' })) `
    -Kind 'text' -Status 'neutral' `
    -Help "Numéro de version ET commit : deux versions portant le même numéro peuvent différer de vingt commits." `
    -Guide ("Source de la marque : " + $marque.source + [Environment]::NewLine + "Racine : " + (Get-RepoRoot))

$cfg = Get-Config -Backend $backend
$fields += New-Field -Key 'serveur' -Label 'Serveur' `
    -Value ("$($cfg.BindAddress):$($cfg.Port)" + $(if ($eleve) { ' · élevé' } else { ' · non élevé' })) `
    -Kind 'text' -Status 'neutral' `
    -Help "Adresse d'écoute et niveau de privilège du processus qui rend cette page."

# --- WHAT THIS PROCESS DEPENDS ON ---------------------------------------------
# PowerShell 7, the startup tasks and the shared installation are NOT here: they live on the Deployment card.
# Holding them in both places, under two different names, confuses instead of informing (reported on 27/08).
$pode = @(Get-Module -ListAvailable -Name Pode | Sort-Object Version -Descending | Select-Object -First 1)
$fields += New-Field -Key 'pode' -Label 'Module Pode' `
    -Value $(if ($pode.Count) { 'v' + $pode[0].Version } else { 'Absent' }) -Kind 'text' `
    -Status $(if ($pode.Count) { 'ok' } else { 'error' }) `
    -Help "Le serveur web de Vigie, installé par setup.cmd." `
    -Guide $(if ($pode.Count) { "$($pode[0].Path)" } else { 'setup.cmd est à relancer.' })

if (-not $eleve) {
    $fields += New-Field -Key 'portee' -Label 'Portée de ce relevé' -Value 'Session non élevée' -Kind 'text' -Status 'neutral' `
        -Help "Les tâches des AUTRES comptes ne sont pas visibles d'une session ordinaire : ce relevé peut être incomplet."
}

# --- Where the data lives -----------------------------------------------------
$logFolder = Get-VarPath -Backend $backend -Kind 'log'
$journaux = @(Get-ChildItem -Path $logFolder -Filter '*.log' -File -ErrorAction SilentlyContinue)
$poids = 0
foreach ($j in $journaux) { $poids += $j.Length }
$fields += New-Field -Key 'journaux' -Label 'Journaux' `
    -Value ("$($journaux.Count) fichier(s) · " + (Format-ByteSize -Bytes $poids)) -Kind 'text' -Status 'neutral' `
    -FixAction 'open-logs' `
    -Help "Tout ce que Vigie fait s'écrit là : démarrages, sondes, actions, déploiements, erreurs." `
    -Guide ($logFolder + [Environment]::NewLine +
            (@($journaux | Sort-Object LastWriteTime -Descending | Select-Object -First 8 |
               ForEach-Object { "  " + $_.Name + "  (" + (Format-ByteSize -Bytes $_.Length) + ")" }) -join [Environment]::NewLine))

# A PATH IS NOT A CARD'S VALUE: it spans three lines, reads badly, and teaches nothing at a glance. The card says
# WHAT IT IS and its weight; the full path lives in the line's detail (the owner's rule, 27/08).
$varRoot = Get-VarRoot -Backend $backend
$poidsVar = 0
try {
    $poidsVar = (Get-ChildItem -LiteralPath $varRoot -Recurse -File -ErrorAction SilentlyContinue |
                 Measure-Object -Property Length -Sum).Sum
} catch { }
$fields += New-Field -Key 'donnees' -Label 'Données locales' `
    -Value $(if ($poidsVar) { Format-ByteSize -Bytes $poidsVar } else { 'Aucune' }) -Kind 'text' -Status 'neutral' `
    -Help "Cache, historique, jeton et journaux de CE compte. Chaque compte a les siens." `
    -Guide $varRoot

<#
    THE SENTINELS, AND WHAT THEY LAST MEASURED.

    Their memory lives in the var of the account that RUNS the server app: an ordinary session cannot even read
    it, and my tracking tool announced "never measured" while it simply did not know (observed on 01/09). It is
    Vigie that must say it -- Vigie can see.

    It is also the only proof we have that the watch is running: with no reading, it may have been stopped for
    hours with nothing to report it.

#>
$sentinels = @()
try { $sentinels = @(Get-WatchDeclarations -Backend $backend) } catch { }
if ($sentinels.Count) {
    $memory = @{}
    try {
        $memoryPath = Get-WatchMemoryPath -Backend $backend
        if (Test-PathSafe $memoryPath) {
            $j = Get-Content -LiteralPath $memoryPath -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($pr in $j.PSObject.Properties) { $memory[$pr.Name] = $pr.Value }
        }
    } catch { }

    $never = @($sentinels | Where-Object { -not $memory[$_.Key] })
    $lines = @()
    $oldest = $null
    foreach ($s in $sentinels) {
        $seen = $memory[$s.Key]
        if ($seen) {
            $when = $null
            try { $when = (ConvertTo-UtcDate $seen.at).ToLocalTime() } catch { }
            if ($when -and (-not $oldest -or $when -lt $oldest)) { $oldest = $when }
            $lines += ("{0} : « {1} » à {2}" -f $s.Key, "$($seen.value)",
                        $(if ($when) { $when.ToString('HH:mm:ss') } else { '?' }))
        } else {
            $lines += ("{0} : jamais relevée" -f $s.Key)
        }
    }

    # IT IS RUNNING, OR IT IS NOT RUNNING ANY MORE. A reading older than three times its slowest cadence is not a
    # delay, it is a stop.
    $staleAfter = ([int](($sentinels | Measure-Object Seconds -Maximum).Maximum)) * 3
    $stopped = $never.Count -eq $sentinels.Count
    if (-not $stopped -and $oldest) { $stopped = ((Get-Date) - $oldest).TotalSeconds -gt $staleAfter }

    $fields += New-Field -Key 'veille' -Label 'Veille' `
        -Value $(if ($stopped) { 'À l''arrêt' } else { "$($sentinels.Count) sentinelle(s)" }) `
        -Kind 'text' -Status $(if ($stopped) { 'warn' } else { 'ok' }) `
        -FixAction $(if ($stopped) { 'server-restart' } else { $null }) `
        -Help "Les relevés que l'app serveur exécute en permanence, même sans session ouverte. Quand l'un d'eux change de valeur, les cartes concernées sont recalculées." `
        -Guide ($lines -join [Environment]::NewLine)
}

# RESIDENTS: WHAT LIVES ALONGSIDE THE SERVER APP (targeting/residents.md).
# A watch nobody knows the health of is worth nothing -- being observable is part of a
# resident's contract, and this is where it shows.
$residents = @(Get-ResidentHealth -Backend $backend)
if ($residents.Count) {
    # A SECOND COPY REPORTED IN THE LAST 24 HOURS counts as a difficulty too: it left, but it should never have existed.
    function Get-RecentConflict { param($Resident)
        if (-not $Resident.Conflict -or -not $Resident.Conflict.at) { return $null }
        try { $at = ConvertTo-UtcDate $Resident.Conflict.at; if (([datetime]::UtcNow - $at).TotalHours -lt 24) { return $at } } catch { }
        return $null
    }
    $down = @($residents | Where-Object { -not $_.Operational -or @($_.Copies).Count -gt 1 -or (Get-RecentConflict $_) })
    $residentLines = @($residents | ForEach-Object {
        $copyCount = @($_.Copies).Count
        # A SLOW OR DOUBLED RESIDENT IS SAID WITH ITS REASONS (targeting/residents.md): it is never stopped by Vigie.
        $health = if ($copyCount -gt 1) { "$copyCount COPIES en même temps" }
                  elseif ($_.Operational) { 'opérationnel' }
                  elseif ($_.Present) { 'vivant mais LENT : il ne bat plus' }
                  else { 'MORT, réarmé au prochain passage' }
        $line = "- {0} : {1} ({2})" -f $_.Label, $health, $_.State
        if ($null -ne $_.BeatAge) { $line += " — dernier battement il y a $($_.BeatAge) s" }
        if ($null -ne $_.MemoryMb) { $line += " — processus : $($_.MemoryMb) Mo en mémoire vive, $($_.CpuSeconds) s de processeur" }
        if ($copyCount -gt 1) { $line += " — copies : " + ((@($_.Copies) | ForEach-Object { "PID $($_.Id)" + $(if ($_.StartedAt) { ' depuis ' + ([datetime]$_.StartedAt).ToString('dd/MM HH:mm') } else { '' }) }) -join ', ') }
        # IN LOCAL TIME: the state keeps UTC, and "19:40:29" was read two hours late on 19/09.
        if ($_.LastEvent) {
            $when = "$($_.LastEvent)"
            try { $when = (ConvertTo-UtcDate $_.LastEvent).ToLocalTime().ToString('dd/MM HH:mm:ss') } catch { }
            $line += " — dernier événement : $when"
        }
        if ($_.Error)     { $line += " — $($_.Error)" }
        $conflictAt = Get-RecentConflict $_
        if ($conflictAt) {
            $line += " — DEUX COPIES le " + $conflictAt.ToLocalTime().ToString('dd/MM à HH:mm') + " : l'état désignait le PID " + $_.Conflict.statePid +
                      ", la copie PID " + $_.Conflict.ownPid + " s'est arrêtée"
        }
        $line
    })
    if ($down.Count) {
        $residentLines += ''
        $residentLines += "Vigie n'arrête aucun processus d'elle-même. « Relancer le serveur » arrête l'app serveur ; chaque résident s'arrête alors avec elle, puis un seul est réarmé."
    }
    $fields += New-Field -Key 'residents' -Label 'Résidents' `
        -Value $(if ($down.Count) { "$($down.Count) en difficulté sur $($residents.Count)" } else { "$($residents.Count) en vie" }) `
        -Kind 'text' -Status $(if ($down.Count) { 'warn' } else { 'ok' }) `
        -FixAction $(if ($down.Count) { 'server-restart' } else { $null }) `
        -Help "Ce qui vit en permanence à côté de l'app serveur : elle les arme à son démarrage et les réarme s'ils meurent." `
        -Guide ($residentLines -join [Environment]::NewLine)
}

# THE FATE OF THE LAST OPERATION started from this card (D82).
$dernier = New-LastRunField -Module 'vigie-debug' -Backend $backend
if ($dernier) { $fields += $dernier }

$pire = if (@($fields | Where-Object { "$($_.status)" -eq 'error' }).Count) { 'error' }
        elseif (@($fields | Where-Object { "$($_.status)" -eq 'warn' }).Count) { 'warn' }
        else { 'ok' }

# SCOPE: the one installation of Vigie, shared by every account.
New-ModuleObject -Id 'vigie-debug' -Theme 'debug' -Label 'Vigie' -Scope 'machine' -Status $pire -Fields $fields -Actions @(
    New-Action -Id 'open-logs' -Label 'Ouvrir les journaux' -Kind 'manual' -Severity 'info' `
        -Help "Ouvre le dossier des journaux dans l'explorateur."
    # A NOTIFICATION NOBODY HAS SEEN WORK IS A PROMISE: every alert added in September announces itself this way,
    # and none has ever appeared on screen. This button sends a real one, by the same door.
    New-Action -Id 'notify-test' -Label 'Envoyer une notification d''essai' -Kind 'immediate' -Severity 'info' `
        -Help "Envoie une vraie notification de bureau, par le même chemin que les alertes de Vigie, et dit quel outil l'a affichée."
)
