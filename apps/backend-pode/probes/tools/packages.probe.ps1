# @author Florent HAZARD <f.hazard@sowapps.com>
<# A probe: ONE card per package manager that is detected (presence, version, updates).
   Intent: say what is installed and what could be updated, without ever paying the network's price here.
   READ ONLY and FAST: checking for updates (slow, network) is done on demand by the pkg-check-updates action (a
   detached worker); here we only READ var/cache/pkgupdates.json (the count, the items, the "under way" state). #>
param()
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS PROBE USES (lib/pieces.ps1). The whole library costs 1 500 ms and 62 Mo in a
# process whose job is one card -- and a probe is run INSIDE the worker, which has already paid for it once.
# The list is what this file CALLS; pieces.ps1 adds what those pieces need in turn, read from their @uses:
# headers, so it stays true without being maintained here. The files beside the pieces are always all taken:
# a piece's own code may say Get-Label, and a $script: variable is read in the scope of the script running.
. (Join-Path $backend 'lib/pieces.ps1')
$vigieLib = Join-Path $backend 'lib'
foreach ($piece in (Get-VigiePieceFiles -LibDir $vigieLib -Pieces @('contract', 'format', 'native', 'operations', 'packages', 'requester', 'settings', 'var'))) { . $piece }
foreach ($sideFile in (Get-VigieSideFiles -LibDir $vigieLib)) { . $sideFile }

# WHO IS LOOKING, read first thing: everything below depends on it (D128).
$requester = Get-StateAccount

# The state of the updates, or of a check under way (written by the action plus the worker).
# ONE STORE PER ACCOUNT (D128): one account's packages are not another's, and a single file served each to the
# other. With no requester there is nothing to read, and the card says so rather than showing someone else's.
$upd = @{}
$updFile = $(if ($requester) { Get-VarPath -Backend $backend -Kind 'cache' -File ('pkgupdates-' + $requester + '.json') } else { $null })
if ($updFile -and (Test-Path $updFile)) {
    try { $j = Get-Content $updFile -Raw | ConvertFrom-Json; foreach ($p in $j.PSObject.Properties) { $upd[$p.Name] = $p.Value } } catch { }
}

<#
    WHAT THIS ACCOUNT HAS, read in its own session.

    A manager installed in a profile resolves only from that profile's PATH. Measured on 05/10: winget lives in
    `AppData\Local\Microsoft\WindowsApps` on this account, and the server app -- a service account -- did not see
    it at all; the panel showed Chocolatey and pip and said nothing about the main manager of the machine (C4 of
    `targeting/multi-account-server.md`). The inventory is taken by the `pkg-inventory` action in each account's
    session, kept per account by `Update-PkgInventory`, and read here FOR THE REQUESTER AND NOBODY ELSE.

    NO FALLING BACK ON ANOTHER ACCOUNT. The first version read the union of every account kept when the requester
    had none, and the card then showed another person's winget -- their path, their version, and, at the next step,
    their updates. The owner caught it the same day: the service account has no winget, so nothing here belongs to
    the machine. Unread is unread, and the card says so rather than borrowing an answer.

    What this process sees itself still counts, and is borrowed from nobody: a manager installed machine-wide needs
    nobody signed in to be true.
#>
$inventory = @{}
$inventoryAt = @{}
if ($requester) {
    foreach ($row in @(Get-PkgInventory -Backend $backend -Account $requester)) { $inventory["$($row.Id)"] = $row }
}
# NOT YET READ IS SAID, NOT HIDDEN. The watch pass reads one account per pass, so a session that has just opened
# waits its turn -- and until then a manager living in its profile is simply absent from the panel, with nothing to
# explain the hole. A card that cannot see says it cannot see (CORE-ERRORS).
$inventoryPending = ($requester -and -not $inventory.Count)
# WHO THIS CARD WAS COMPUTED FOR, said on the card. Without it, a card missing a manager cannot be told apart from a
# card computed for nobody -- on 06/10 winget was absent and nothing on screen said whether the reading had happened,
# failed, or been done for another account. A card that cannot be questioned cannot be trusted.
$inventoryFor = $(if ($requester) { "Carte calculée pour le compte $requester, $($inventory.Count) gestionnaire(s) lu(s) dans sa session." }
                  else { "Carte calculée sans compte identifié : seuls les gestionnaires installés pour tout l'ordinateur sont vus." })

$modules = @()
foreach ($mg in (Get-PackageManagerCatalog)) {
    $cmd = Get-Command $mg.id -ErrorAction SilentlyContinue
    $seen = $inventory["$($mg.id)"]
    if (-not $cmd -and -not $seen) { continue }
    $src = if ($cmd -and $cmd.Source) { $cmd.Source } elseif ($seen) { "$($seen.Source)" } else { $mg.id }

    # Version installee.
    $ver = 'installé'; $raw = ''
    try {
        if ($cmd -and $mg.verArgs.Count -gt 0 -and $cmd.Source) {
            $r = Invoke-Native -File $cmd.Source -Arguments $mg.verArgs
            if ($r.Ok -and $r.Output) {
                $raw = (($r.Output -split "`r?`n") | Where-Object { $_ -match '\S' } | Select-Object -First 1).Trim()
                $mm = [regex]::Match($raw, '\d+(?:\.\d+)+')
                if ($mm.Success) { $ver = $mm.Value } elseif ($raw) { $ver = $raw }
            }
        }
    } catch { }
    # SEEN ONLY BY A SESSION: the version comes from there too, and the account that proves it is kept so the card
    # can say where the reading comes from instead of implying the server could see it.
    if (-not $cmd -and $seen) {
        if ("$($seen.Version)".Trim()) { $ver = "$($seen.Version)" }
        $inventoryAt["$($mg.id)"] = "$($seen.Account)"
    }

    $u           = $upd[$mg.id]
    # WHAT IS RUNNING IS SAID BY THE BUSY MARK (doc/progress/targeting/operations.md): no expiry of our own any more.
    $operation = Get-ModuleBusyMark -Module ("pkg-" + $mg.id) -Backend $backend
    $checking = [bool]$operation
    $op = if ($operation -and "$($operation.action)" -eq 'pkg-upgrade') { 'upgrade' } else { 'check' }
    $supported   = ($mg.updMode -ne 'none' -and @($mg.updArgs).Count -gt 0)
    # Two DISTINCT abilities: knowing how to update everything, and knowing how to target one. pip knows only the
    # second; scoop, npm and gem only the first.
    $selectable  = ($null -ne $mg.upgOne  -and @($mg.upgOne).Count  -gt 0)
    $upSupported = (($null -ne $mg.upgArgs -and @($mg.upgArgs).Count -gt 0) -or $selectable)
    $cnt         = if ($u -and $null -ne $u.count) { [int]$u.count } else { -1 }

    # Packages IGNORED by the user (Settings > Modules > Tools and packages): excluded from the count and from the
    # list, but stated in the guide -- a silent exclusion would end up making one believe an update does not
    # exist.
    $ignores = @(Get-ModuleSetting -Unit 'tools' -Key 'IgnoredPackages' | Where-Object { "$_" -match '\S' })
    $nbIgnores = 0
    $itemsAff = @($u.items)
    if ($ignores.Count -gt 0 -and $itemsAff.Count -gt 0) {
        # A pattern can aim at the DISPLAYED line (a title with its two versions) or at the TARGETABLE identifier:
        # items and pkgs run in parallel (the same source, the same order), so we test both forms.
        $pkgsIds = @($u.pkgs)
        $garde = @()
        for ($i = 0; $i -lt $itemsAff.Count; $i++) {
            $line = "$($itemsAff[$i])"
            # pkgs is a list of OBJECTS { id, title, detail }: it is the id we aim at.
            $idPkg = if ($i -lt $pkgsIds.Count) { "$($pkgsIds[$i].id)" } else { '' }
            $vise = @($ignores | Where-Object {
                $line -like ('*' + $_ + '*') -or ($idPkg -and $idPkg -like $_)
            }).Count -gt 0
            if (-not $vise) { $garde += $itemsAff[$i] }
        }
        $nbIgnores = $itemsAff.Count - $garde.Count
        $itemsAff = $garde
        if ($cnt -gt 0) { $cnt = [Math]::Max(0, $cnt - $nbIgnores) }
    }

    # The Version field (always present).
    $vg = @()
    if ($raw) { $vg += $raw }
    $vg += ("Chemin : " + $src)
    # WHERE THE READING COMES FROM, said rather than implied: a manager installed in a profile is invisible to the
    # server app, and the card would otherwise look like it had seen it itself.
    if ($inventoryAt["$($mg.id)"]) { $vg += ("Lu dans la session de " + $inventoryAt["$($mg.id)"] + " : ce gestionnaire est installé dans ce profil, l'app serveur ne le voit pas.") }
    if ($inventoryPending) { $vg += "Les gestionnaires installés dans votre profil ne sont pas encore lus dans votre session : ils apparaîtront d'eux-mêmes." }
    $vg += $inventoryFor
    $fields = @()
    $fields += New-Field -Key 'version' -Label 'Version' -Value $ver -Kind 'text' -Status 'ok' `
        -Help $(if ($inventoryAt["$($mg.id)"]) { "Version installée, lue dans la session du compte qui l'a installé." } else { "Version installée, détectée dans le PATH." }) `
        -Guide ($vg -join "`n")

    # Champ Mises a jour.
    $majStatus = 'neutral'; $majValue = '—'; $mg2 = @()
    if (-not $supported) {
        $majValue = 'non pris en charge'
        $mg2 += "La vérification automatique des MAJ n'est pas disponible pour ce gestionnaire."
    } elseif ($checking) {
        # The card says EXACTLY what is running: what, on how many, since when. An "update under way" on its own
        # left the user without an answer (observed).
        $elapsed = ''
        if ($u.startedAt) {
            try {
                $min = [int]((Get-Date) - [datetime]$u.startedAt).TotalMinutes
                $elapsed = if ($min -lt 1) { " (depuis moins d'une minute)" } else { " (depuis $min min)" }
            } catch { }
        }
        if ($op -eq 'upgrade') {
            $sel = @($u.sel)
            $majValue = if ($sel.Count -gt 0 -and $null -ne $u.count -and [int]$u.count -gt 0) {
                "$($sel.Count) sur $([int]$u.count) en cours…"
            } elseif ($sel.Count -gt 0) { "$($sel.Count) paquet(s) en cours…" }
            else { "Mise à jour en cours…" }
            if ($sel.Count -gt 0) {
                $mg2 += "Paquets en cours de mise à jour :"
                foreach ($p0 in $sel) { $mg2 += ("- " + $p0) }
            } else { $mg2 += "Mise à jour de TOUT le gestionnaire." }
            $mg2 += ("Lancée" + $(if ($u.startedAt) { " le " + (Format-DateForDisplay $u.startedAt) } else { "" }) + $elapsed + ".")
        } else {
            $majValue = "Vérification en cours…"
            $mg2 += ("Vérification lancée" + $(if ($u.startedAt) { " le " + (Format-DateForDisplay $u.startedAt) } else { "" }) + $elapsed + ".")
            if ($null -ne $u.count) { $mg2 += ("Dernier résultat connu : $([int]$u.count) MAJ.") }
        }
    } elseif ($u -and $u.at) {
        if ($cnt -gt 0) {
            $majStatus = 'warn'; $majValue = "$cnt disponible(s)"
            foreach ($it in $itemsAff) { $mg2 += ("- " + $it) }
        } else {
            $majStatus = 'ok'; $majValue = 'À jour'
            $mg2 += "Aucune mise à jour disponible."
        }
        if ($nbIgnores -gt 0) { $mg2 += ("($nbIgnores mise(s) à jour masquée(s) par la liste des paquets ignorés.)") }
        $mg2 += ""
        $mg2 += ("Vérifié le : " + (Format-DateForDisplay $u.at))
        # The result of the LAST update stays visible: an operation that ends in silence makes one believe nothing
        # happened.
        if ($u.last) {
            $quoi = if ([int]$u.last.count -gt 0) { "$([int]$u.last.count) paquet(s)" } else { "tout le gestionnaire" }
            $failures = @($u.last.failed)
            if ($failures.Count -gt 0) {
                $majStatus = 'warn'
                $mg2 += ("Dernière mise à jour (" + (Format-DateForDisplay $u.last.at) + ") : $quoi, $($failures.Count) ÉCHEC(S) :")
                foreach ($e0 in $failures) {
                    $r0 = if ($u.last.reasons) { $u.last.reasons."$e0" } else { $null }
                    $mg2 += ("- " + $e0 + $(if ($r0) { " : " + $r0 } else { "" }))
                    $avis = Get-PkgFailureAdvice -Reason $r0
                    if ($avis) { $mg2 += ("  " + $avis) }
                }
            } elseif ([bool]$u.last.ok) {
                $mg2 += ("Dernière mise à jour (" + (Format-DateForDisplay $u.last.at) + ") : $quoi, réussie.")
            } else {
                $majStatus = 'warn'
                $mg2 += ("Dernière mise à jour (" + (Format-DateForDisplay $u.last.at) + ") : $quoi, EN ERREUR — voir le journal pkgupgrade dans var/log.")
            }
        }
        if ($u.reboot) { $mg2 += "Un REDÉMARRAGE est nécessaire pour terminer la dernière mise à jour." }
        if ($u.error) { $mg2 += ("Erreur lors de la vérification : " + $u.error) }
    } else {
        $majValue = 'Non vérifiées'
        $mg2 += "« Vérifier les mises à jour » lance la vérification, en tâche de fond."
    }
    # The updates field points at the upgrade action when updates exist AND the manager knows how to update
    # itself.
    $majFieldArgs = @{
        Key = 'updates'; Label = 'Mises à jour'; Value = $majValue; Kind = 'text'; Status = $majStatus
        Help = "Nombre de mises à jour disponibles (vérifié à la demande, sans bloquer)."; Guide = ($mg2 -join "`n")
    }
    if ($cnt -gt 0 -and $upSupported -and -not $checking) { $majFieldArgs.FixAction = 'pkg-list-updates' }
    $fields += New-Field @majFieldArgs
    # A failure the worker could not write itself is the protocol's result, and the card says it.
    if (-not $checking) {
        $failure = New-UnreportedFailureField -Module ("pkg-" + $mg.id) -WrittenAt $(if ($u) { $u.at } else { $null }) -Backend $backend
        if ($failure) { $fields += $failure }
    }

    # The card's status: neutral while the operation runs, otherwise according to the updates.
    $modStatus = if ($checking) { 'neutral' } elseif ($majStatus -eq 'warn') { 'warn' } else { 'ok' }

    $actions = @()
    if ($supported) {
        $actions += New-Action -Id 'pkg-check-updates' -Module ("pkg-" + $mg.id) -Label 'Vérifier les mises à jour' -BusyLabel 'Vérification…' -Kind 'immediate' `
            -Help ("Interroge " + $mg.label + " pour lister les MAJ disponibles. S'exécute en tâche de fond ; la carte s'actualise seule.")
    }
    # The button opens the window of CHOICE (like Windows Update), it no longer starts the update on a plain yes
    # or no: updating "everything" without seeing what is not a choice.
    if ($upSupported -and $cnt -gt 0 -and -not $checking) {
        $aide = if ($selectable) {
            "Ouvre la liste des paquets de " + $mg.label + " : cochez ceux à mettre à jour. La mise à jour s'exécute en tâche de fond."
        } else {
            $mg.label + " ne sait pas cibler un paquet : la liste est affichée pour information et TOUS les paquets seront mis à jour."
        }
        $actions += New-Action -Id 'pkg-list-updates' -Module ("pkg-" + $mg.id) -Severity 'fix' -Label 'Mettre à jour' -BusyLabel 'Mise à jour…' -Kind 'dialog' -Help $aide
    }
    # The manager's graphical interface, ONLY if it is installed (Get-PkgGui checks). The same role as the button
    # that opens Windows Update on the Windows Update card.
    $gui = $null
    try { $gui = Get-PkgGui -Id $mg.id } catch { }
    if ($gui) {
        $actions += New-Action -Id 'pkg-open-gui' -Severity 'info' -Label $gui.label -Kind 'manual' -Help $gui.help
    }

    # THE SCOPE IS COMPUTED, because it depends on the manager: installed for the whole computer, it is a fact
    # about the computer; installed in a profile, it is a fact about that account, and it had to be read there.
    $modules += (New-ModuleObject -Id ("pkg-" + $mg.id) -Theme 'tools' -Label $mg.label -Scope $(if ($inventoryAt["$($mg.id)"]) { 'user' } else { 'machine' }) -Status $modStatus -Fields $fields -Actions $actions -Busy:$checking `
        -BusyAction $(if ($checking) { if ($op -eq 'upgrade') { 'pkg-list-updates' } else { 'pkg-check-updates' } } else { $null }))
}

if (-not $modules.Count) {
    $modules += (New-ModuleObject -Id 'pkg-none' -Theme 'tools' -Label 'Gestionnaires de paquets' -Scope 'machine' -Status 'neutral' -Fields @(
        New-Field -Key 'none' -Label 'Gestionnaires' -Value 'aucun détecté' -Kind 'text' -Status 'neutral' `
            -Help "Aucun gestionnaire de paquets connu trouvé dans le PATH."
    ))
}

, $modules
