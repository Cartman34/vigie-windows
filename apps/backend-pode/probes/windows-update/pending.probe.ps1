# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    Sonde : mises à jour en attente. LECTURE SEULE, recherche LOCALE (cache) :
    It does NOT run an online scan and installs nothing (Online = $false).
    It tells the drivers and optional updates apart (which Windows's main screen does not count) and provides the
    list of titles (unfoldable).
#>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS PROBE USES (lib/pieces.ps1). The whole library costs 1 500 ms and 62 Mo in a
# process whose job is one card -- and a probe is run INSIDE the worker, which has already paid for it once.
# The list is what this file CALLS; pieces.ps1 adds what those pieces need in turn, read from their @uses:
# headers, so it stays true without being maintained here. The files beside the pieces are always all taken:
# a piece's own code may say Get-Label, and a $script: variable is read in the scope of the script running.
. (Join-Path $backend 'lib/pieces.ps1')
$vigieLib = Join-Path $backend 'lib'
foreach ($piece in (Get-VigiePieceFiles -LibDir $vigieLib -Pieces @('contract', 'format', 'log', 'operations', 'store', 'update-audit', 'updates', 'var'))) { . $piece }
foreach ($sideFile in (Get-VigieSideFiles -LibDir $vigieLib)) { . $sideFile }
# THE LIST IS BUILT ONCE, here as in the choice dialog.
# This probe used to count it its own way and the dialog its own: the card announced 49
# where the dialog offered 48, seen on screen on 11/09. Two numbers for one thing.
$pending = Get-PendingUpdateList -Backend $backend
$count = $(if ($pending.ok) { @($pending.all).Count } else { $null })
$titles = @($pending.all | ForEach-Object { "$($_.title)" })
$drivers = [int]$pending.drivers

if ($null -eq $count) {
    New-ModuleObject -Id 'wu-pending' -Theme 'windows-update' -Label 'Mise à jour du système' -Scope 'machine' -Status 'neutral' -Fields @(
        New-Field -Key 'pending' -Label 'Détectées' -Value 'indisponible' -Kind 'text' -Status 'neutral' -Help "Recherche locale indisponible (le verrouillage coupe les analyses ; le cache peut être vide)."
    )
} else {
    # THE OFFERED COUNT IS COMPUTED BEFORE THE GUIDE, which announces it.
    $effectif = @($pending.offered).Count
    # The state of an installation started from the application (the wu-install worker).
    $inst = $null
    try {
        $f = Get-VarPath -Backend $backend -Kind 'cache' -File 'wu-install.json'
        if (Test-Path $f) { $inst = Get-Content $f -Raw | ConvertFrom-Json }
    } catch { }
    # ONE NAME PER THING, WHATEVER WROTE THE FILE. A record left by the previous version names three of its fields
    # in French; they are read here, once, and the rest of this probe knows only the English name. Nothing is lost
    # by the rename, and the file is rewritten in English by the next installation.
    if ($inst) {
        foreach ($pair in @(@{ en = 'titles'; fr = 'titres' }, @{ en = 'failures'; fr = 'echecs' },
                            @{ en = 'rebootRequired'; fr = 'redemarrage' })) {
            if ($null -eq $inst.($pair.en) -and $null -ne $inst.($pair.fr)) {
                $inst | Add-Member -NotePropertyName $pair.en -NotePropertyValue $inst.($pair.fr) -Force
            }
        }
    }

    $help = "Ce que Vigie propose d'installer. Recherche LOCALE dans le cache de Windows : aucune analyse en ligne, aucune installation."
    $note = "Pilotes/MAJ facultatives : non comptés par l'écran principal de Windows. Rien ne s'installe sans un geste explicite : « Ouvrir Windows Update », après déverrouillage par le Mode MAJ si besoin."
    $parts = @($help)
    $parts += "Windows en détecte $count ; Vigie en propose $effectif. Ce qui manque entre les deux est expliqué plus bas."
    if ($drivers -gt 0) { $parts += "Dont $drivers pilote(s)/optionnel(s)." }
    $parts += $note
    if ($count -gt 0 -and $titles.Count) { $parts += "Liste des mises à jour détectées :`n- " + ($titles -join "`n- ") }
    # OFFERED AGAIN: Windows says "installed successfully" then detects the SAME update again (the classic loop of
    # badly targeted OEM drivers -- observed on two drivers laid down machine-wide and detected again). Without an
    # explanation, the user tries again in vain and believes Vigie broken.
    $alreadyDone = @($pending.alreadyDone)
    if ($true) {
        if ($alreadyDone.Count -gt 0) {
            $parts += ("ATTENTION : " + $alreadyDone.Count + " de ces mises à jour ont déjà été installées AVEC SUCCÈS et Windows les repropose quand même :`n- " + ($alreadyDone -join "`n- ") + "`nC'est une boucle connue des pilotes constructeur mal ciblés : le pilote est bien posé (vérifiable dans le Gestionnaire de périphériques), réinstaller ne change rien. Elles peuvent rester, ou être masquées avec l'outil Microsoft wushowhide.")
        }
    }
    # WHAT THE CARD ANNOUNCES IS WHAT THE DIALOG OFFERS, to the number. Everything set
    # aside is SAID right below: a silent subtraction is what made the counter misleading.
    if ($pending.setAsideOlder -gt 0) {
        $parts += ("$($pending.setAsideOlder) mise(s) à jour ne sont pas proposées : ce sont des versions PLUS ANCIENNES " +
                   "d'un pilote dont une version plus récente est dans la liste. Windows les propose encore ; Vigie " +
                   "garde la dernière, et ferait revenir l'ancienne si la récente échouait à s'installer.")
    }
    $guide = ($parts -join "`n`n")
    # WHAT IS RUNNING IS SAID BY THE BUSY MARK, and by nothing else (doc/progress/targeting/operations.md).
    $operation = Get-ModuleBusyMark -Module 'wu-pending' -Backend $backend
    $enCours = [bool]($operation -and "$($operation.action)" -eq 'wu-install')

    $scan = $null
    try {
        $fs = Get-VarPath -Backend $backend -Kind 'cache' -File 'wu-scan.json'
        if (Test-Path $fs) { $scan = Get-Content $fs -Raw | ConvertFrom-Json }
    } catch { }
    $scanEnCours = [bool]($operation -and "$($operation.action)" -eq 'wu-scan')

    $champs = @()
    if ($scanEnCours) {
        $champs += New-Field -Key 'scan' -Label 'Analyse en ligne' -Value 'en cours…' -Kind 'text' -Status 'neutral' `
            -Help "Interrogation des serveurs Microsoft. Elle continue même si la fenêtre se ferme."
    } elseif ($scan -and $null -ne $scan.trouvees) {
        # WHEN, not only HOW MANY: a count without a date does not say whether the reading dates from this morning
        # or from last month (reported by the owner).
        $quandScan = $null
        try { if ($scan.at) { $quandScan = (ConvertTo-UtcDate $scan.at).ToLocalTime() } } catch { }
        $ageScan = if ($quandScan) { [int]((Get-Date) - $quandScan).TotalDays } else { -1 }
        # The line above already says HOW MANY updates are waiting: this one says WHEN we looked. Repeating the
        # number teaches nothing (reported by the owner).
        $scanValue = if ($quandScan) { $quandScan.ToString('s') } else { 'jamais' }
        # A reading more than a week old is reported: it no longer proves anything about the present state of the
        # machine. It then carries its button (D66).
        $statutScan = if ($scan.error) { 'error' } elseif ($ageScan -ge 7) { 'warn' } else { 'ok' }
        $guideScan = @()
        if ($scan.error) { $guideScan += "Erreur : $($scan.error)" }
        $guideScan += "$([int]$scan.trouvees) mise(s) à jour trouvée(s) lors de cette analyse."
        if ($quandScan) {
            $guideScan += $(if ($ageScan -le 0) { "Analyse faite aujourd'hui." }
                            elseif ($ageScan -eq 1) { "Analyse faite hier." }
                            else { "Analyse faite il y a $ageScan jours." })
        }
        if ($ageScan -ge 7) { $guideScan += "Au-delà d'une semaine, ce résultat ne dit plus rien de l'état actuel : relancez une vérification." }
        $champs += New-Field -Key 'scan' -Label 'Dernière analyse en ligne' -Value $scanValue `
            -Kind $(if ($quandScan) { 'date' } else { 'text' }) `
            -Status $statutScan `
            -FixAction $(if ($statutScan -eq 'ok') { $null } else { 'wu-scan' }) `
            -Help "Résultat de la dernière recherche lancée depuis Vigie, et sa date." `
            -Guide $(if ($guideScan.Count) { $guideScan -join [Environment]::NewLine } else { '' })
    }
    if ($enCours) {
        # The phases are technical identifiers: they are translated before being shown. One of them used to be
        # displayed as it stood, with neither an accent nor a capital.
        $phaseLabel = switch ("$($inst.phase)") {
            'demarrage'      { 'Démarrage…' }
            'telechargement' { 'Téléchargement…' }
            'installation'   { 'Installation…' }
            default          { 'Démarrage…' }
        }
        # THE PROGRESS BLOCK, only while it runs (doc/progress/targeting/features.md, entry WU-PENDING). The value
        # stays short -- the phase, its rank and its percentage -- and the block under the field carries the rest.
        $progress = $null
        if ($inst -and $inst.progress -and "$($inst.phase)" -ne 'termine') {
            $progress = @{}
            foreach ($prop in @($inst.progress.PSObject.Properties)) { if ($null -ne $prop.Value) { $progress[$prop.Name] = $prop.Value } }
            $parts = @("$($progress.phase)")
            if ($progress.index -and $progress.total) { $parts += "$($progress.index)/$($progress.total)" }
            if ($null -ne $progress.percent) { $parts += "$($progress.percent) %" }
            $phaseLabel = $parts -join ' · '
        }
        # A FAILED UPDATE OR A STALL COLOURS THE LINE while it runs: waiting for the end to learn it is what the owner
        # asked not to do (15/09). A stall is two minutes without any figure moving.
        $installStatus = 'neutral'
        if ($progress) {
            if (@($progress.items | Where-Object { "$($_.state)" -in 'échec', 'annulée' }).Count) { $installStatus = 'error' }
            elseif ($progress.lastChange) {
                try { if (([datetime]::UtcNow - (ConvertTo-UtcDate $progress.lastChange)).TotalSeconds -ge 120) { $installStatus = 'warn' } } catch { }
            }
        }
        # A coloured line carries its gesture (D66): Windows Update's own screen gives the full message of a failure.
        $champs += New-Field -Key 'install' -Label 'Installation' -Value $phaseLabel -Kind 'text' -Status $installStatus `
            -FixAction $(if ($installStatus -ne 'neutral') { 'open-windows-update' } else { $null }) `
            -Progress $progress `
            -Help "Installation lancée depuis Vigie. Elle continue même si la fenêtre se ferme." `
            -Guide $(if ($inst.titles -and "$($inst.phase)" -ne 'termine') { "Mises à jour retenues :`n- " + (@($inst.titles) -join "`n- ") } else { '' })
    } elseif ($inst -and $inst.phase -eq 'termine') {
        # We report the OBSERVED result, exit code included (D43) -- but the global code 3 ("succeeded with
        # errors") does NOT say that an update failed: it also comes out when everything installed and only a
        # restart is missing. So we decide on the detail PER update: 4 = failed, 5 = cancelled.
        # @($null) returns an array of ONE null element: indexing into it throws "Cannot index into a null
        # array". Earlier cache entries have no `detail`.
        $detailInst = @()
        if ($inst.detail) { $detailInst = @($inst.detail | Where-Object { $_ -and @($_).Count -ge 2 }) }
        # A restart that HAPPENED AFTER the installation settles the "restart required": without this comparison,
        # the mention survived the restart indefinitely
        # (constate). On compare en UTC (D44).
        $rebootDone = $false
        if ($inst.rebootRequired -and $inst.at) {
            try {
                $boot = Get-BootTime
                $finInst = ConvertTo-UtcDate $inst.at
                if ($finInst -and $boot -gt $finInst) { $rebootDone = $true }
            } catch { }
        }
        $failures = 0
        foreach ($d in $detailInst) { if ("$($d[1])" -match '^(Échec|Annulée)') { $failures++ } }
        # The date of the installation, in local time: once the operation is settled it is THAT which is the
        # information -- "finished" without a date no longer said anything useful.
        $quand = ''
        try {
            $d0 = ConvertTo-UtcDate $inst.at
            if ($d0) { $quand = Format-DateForDisplay $d0 }
        } catch { }
        # WHEN ALL WENT WELL, the DATE is enough (D89): a bare count followed by a date read badly -- that bare
        # number did not say what it was talking about. The number of updates is in the line's detail, with the
        # table that names them.
        $val = if ($inst.error)          { 'Échec' }
               elseif ($failures -gt 0)    { "$failures sur $($inst.total) en échec" }
               elseif ($inst.rebootRequired -and -not $rebootDone) { 'Installée, redémarrage requis' }
               elseif ($quand)           { $quand }
               else                      { 'Terminée' }
        $st  = if ($inst.error -or $failures -gt 0) { 'error' }
               elseif ($inst.rebootRequired -and -not $rebootDone) { 'warn' }
               else                               { 'neutral' }
        $g = @()
        if ($quand) { $g += "Installation lancée depuis Vigie, terminée le $quand ($($inst.total) mise(s) à jour)." }
        if ($rebootDone) { $g += "Le redémarrage demandé a été effectué depuis : rien à faire." }
        if ($inst.error) { $g += "Erreur : $($inst.error)" }
        if ($inst.rebootRequired -and -not $rebootDone) {
            $g += "Ce que c'est : les mises à jour sont installées, mais Windows doit redémarrer pour les activer. Ce n'est pas une panne."
            $g += "Ce qui est possible : redémarrer au moment voulu (le bouton « Redémarrer Windows » de cette carte, ou menu Démarrer > Redémarrer). Vigie ne redémarre jamais de lui-même."
        }
        if ($failures -gt 0) {
            $g += "Ce qui a échoué : $failures mise(s) à jour sur $($inst.total). Le détail par mise à jour est dans le tableau ci-dessous, avec le code d'erreur Windows."
            $g += "Ce qui est possible : relancer l'installation (une seconde tentative suffit souvent), ou passer par « Ouvrir Windows Update » qui affiche le message d'erreur complet de Windows."
        }
        # The detail PER update, as a table: "finished with errors" does not say which one failed, this table
        # does.
        $lines = @()
        if ($detailInst.Count) { foreach ($d in $detailInst) { $lines += ,@("$($d[0])", "$($d[1])") } }
        elseif ($inst.titles)   { foreach ($t in @($inst.titles)) { $lines += ,@("$t", '—') } }
        $restartCountdown = Test-RestartCountdown -Backend $backend
        $champs += New-Field -Key 'install' -Label 'Dernière installation' -Value $val -Kind 'text' -Status $st `
            -Help "Résultat de la dernière installation lancée depuis Vigie." -Guide ($g -join "`n`n") `
            -FixAction $(if ($inst.rebootRequired -and -not $rebootDone -and -not $inst.error -and $failures -eq 0 -and -not $restartCountdown) { 'system-restart' } else { $null }) `
            -Table @{ columns = @('Mise à jour', 'Résultat'); rows = $lines }
    }

    # A FAILURE THE WORKER COULD NOT WRITE ITSELF -- a process gone, a launch refused -- is the protocol's result,
    # and the card says it; what the worker wrote already says the rest.
    if (-not $enCours -and -not $scanEnCours) {
        foreach ($own in @(@{ action = 'wu-install'; state = $inst }, @{ action = 'wu-scan'; state = $scan })) {
            $failure = New-UnreportedFailureField -Module 'wu-pending' -Action $own.action `
                           -WrittenAt $(if ($own.state) { $own.state.at } else { $null }) -Backend $backend
            if ($failure) { $champs += $failure }
        }
    }

    $actions = @()
    # The need and the gesture in the SAME place: when the last installation is waiting for a restart, the restart
    # button is available in this card too (the general field about a pending restart lives in the Windows card,
    # under the system theme).
    if ($inst -and $inst.phase -eq 'termine' -and $inst.rebootRequired) {
        if ($restartCountdown) {
            $actions += New-Action -Id 'system-restart-cancel' -Label 'Annuler le redémarrage' -Severity 'fix' `
                -BusyLabel 'Annulation…' -Confirm -Help "Annule le redémarrage programmé. Windows reste allumé."
        } else {
            $actions += New-Action -Id 'system-restart' -Label 'Redémarrer Windows' -Severity 'fix' `
                -BusyLabel 'Redémarrage programmé…' -ConfirmTwice -Kind 'confirm' `
                -Help "Redémarre Windows dans 60 secondes pour terminer les mises à jour installées. Le travail en cours est à enregistrer : toutes les applications seront fermées. Le redémarrage reste annulable pendant le délai."
        }
    }
    # An ONLINE search: the probe reads only Windows's local cache, which can be stale. This button questions the
    # servers -- which is slow, so it is detached.
    # EVERY PROBLEM IS REPORTED (asked on 20/09), in a line of its own: an update reinstalled in a loop, an installation
    # in failure, the ones Windows no longer served when installing, a local cache that disagrees with the last online
    # search, and the errors Windows itself logged. The card said nothing of all this: it showed a number.
    $ailments = @()
    try { $ailments = @(Get-WindowsUpdateAilments -Backend $backend -LocalCount $(if ($null -ne $count) { [int]$count } else { -1 }) -Scan $scan -Install $inst) } catch { }
    <#
        A DECLASSED PROBLEM STILL SHOWS, it simply stops setting the card (D127). An ailment that comes from the log
        and whose last occurrence is old answers 'ok' for itself: it stays in the table, with how often it came back,
        and the card no longer turns orange for it. The count shown is what WEIGHS, and the table holds everything.
    #>
    $carrying = @($ailments | Where-Object { $_.Status -ne 'ok' })
    $ailmentStatus = if (@($carrying | Where-Object { $_.Status -eq 'error' }).Count) { 'error' }
                     elseif ($carrying.Count) { 'warn' } else { 'ok' }
    $champs += New-Field -Key 'problemes' -Label 'Problèmes' `
        -Value $(if ($carrying.Count) { $carrying.Count } elseif ($ailments.Count) { 'Aucun en cours' } else { 'Aucun' }) `
        -Kind $(if ($carrying.Count) { 'number' } else { 'text' }) `
        -Status $ailmentStatus `
        -Table $(if ($ailments.Count) { @{ columns = @('Problème', 'Ce qui a été constaté'); rows = @(foreach ($a in $ailments) { ,@($a.Label, $a.Detail) }) } } else { $null }) `
        -Reason $(if ($carrying.Count) { (@($carrying | Select-Object -First 2 | ForEach-Object { $_.Label }) -join ' ; ') } else { $null }) `
        -FixAction $(if ($ailmentStatus -ne 'ok') { 'open-windows-update' } else { $null }) `
        -Help "Ce qui ne tourne pas rond du côté de Windows Update : mise à jour réinstallée en boucle, installation en échec, mises à jour disparues au moment d'installer, désaccord entre le cache local et la dernière analyse en ligne, erreurs consignées par Windows."

    # THE NUMBER SHOWN LEAVES A TRACE. The card announced 46 to 48 updates a few days before 20/09, an online search
    # found 4, and nothing recorded either: the jump could not be checked afterwards. Each change is logged now.
    try {
        $countFile = Get-VarPath -Backend $backend -Kind 'cache' -File 'wu-count.json'
        $before = $null
        if (Test-Path $countFile) { try { $before = Get-Content $countFile -Raw | ConvertFrom-Json } catch { } }
        if (-not $before -or [int]$before.local -ne [int]$count -or [int]$before.offert -ne [int]$effectif) {
            Write-Log -Backend $backend -Name 'state' -NoEcho -Message ("mises a jour : cache local " + [int]$count + ", proposees " + [int]$effectif +
                                                                       ", derniere analyse en ligne " + $(if ($scan -and $null -ne $scan.trouvees) { [int]$scan.trouvees } else { '?' }))
            Update-StateJson -Path $countFile -Set @{ local = [int]$count; offert = [int]$effectif; at = ([datetime]::UtcNow).ToString('o') } | Out-Null
        }
    } catch { }

    $actions += New-Action -Id 'wu-scan' -Label 'Vérifier les mises à jour' -BusyLabel 'Recherche en ligne…' -Kind 'immediate' `
        -Help "Interroge les serveurs Microsoft (plusieurs minutes). La valeur affichée provient sinon du cache local de Windows, qui peut être périmé."
    if ($count -gt 0) {
        $actions += New-Action -Id 'wu-list-pending' -Severity 'fix' -Label 'Installer des mises à jour' -BusyLabel 'Installation des mises à jour…' -Kind 'dialog' `
            -Help "Ouvre la liste des mises à jour détectées pour choisir celles à installer. Rien ne s'installe sans sélection."
    }
    $actions += New-Action -Id 'open-windows-update' -Label 'Ouvrir Windows Update' -Kind 'manual' -Help "Ouvre les Paramètres Windows Update pour installer manuellement. Déverrouiller (Mode MAJ) avant si nécessaire, puis re-verrouiller."

    # SCOPE: the computer's updates. An ailment that belongs to ONE account -- a package held open -- names it in
    # its own text, because only that account can close the application.
    New-ModuleObject -Id 'wu-pending' -Theme 'windows-update' -Label 'Mise à jour du système' -Scope 'machine' -Status $(if ($ailmentStatus -eq 'error') {'error'} elseif ($enCours -or $scanEnCours) {'neutral'} elseif ($count -gt 0 -or $ailmentStatus -eq 'warn') {'warn'} else {'ok'}) -Fields (@(
        # The resolution is the INSTALLATION, not opening Windows Update. It stays visible in the actions bar: an
        # action designated as a fix is not
        # An EFFECTIVE count: the ones offered again (already installed successfully) do not count and do not
        # raise a warning -- reinstalling would change nothing.
        New-Field -Key 'pending' -Label 'À installer' -Value $effectif -Kind 'number' `
            -Status $(if ($effectif -gt 0) {'warn'} else {'ok'}) -Help $help -Guide $guide `
            -FixAction $(if ($effectif -gt 0) { 'wu-list-pending' } else { $null })
    ) + $champs) -Actions $actions -Busy:($enCours -or $scanEnCours) `
        -BusyAction $(if ($enCours) { 'wu-list-pending' } elseif ($scanEnCours) { 'wu-scan' } else { $null })
}
