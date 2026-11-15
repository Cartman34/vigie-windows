# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    Sonde : historique Windows Update. LECTURE SEULE, RAPIDE.
#>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS PROBE USES (lib/pieces.ps1). The whole library costs 1 500 ms and 62 Mo in a
# process whose job is one card -- and a probe is run INSIDE the worker, which has already paid for it once.
# The list is what this file CALLS; pieces.ps1 adds what those pieces need in turn, read from their @uses:
# headers, so it stays true without being maintained here. The files beside the pieces are always all taken:
# a piece's own code may say Get-Label, and a $script: variable is read in the scope of the script running.
. (Join-Path $backend 'lib/pieces.ps1')
$vigieLib = Join-Path $backend 'lib'
foreach ($piece in (Get-VigiePieceFiles -LibDir $vigieLib -Pieces @('config', 'contract'))) { . $piece }
foreach ($sideFile in (Get-VigieSideFiles -LibDir $vigieLib)) { . $sideFile }

$lastBoot = (Get-BootTime).ToString('o')

$wm    = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc' -Name Start -ErrorAction SilentlyContinue).Start
$wmTxt = switch ($wm) { 4 {'Désactivé'} 3 {'Manuel'} 2 {'Auto'} default {'inconnu'} }

# The button that opens the folder opens a CONFIGURED administration folder (Get-AdminRoot). That it depends on a
# path of the machine is legitimate -- but a button that can do nothing is worse than no button: with no path
# configured, or if it points into the void, the action is not offered at all.
$actions = @()
$adminRoot = $null
try { $adminRoot = Get-AdminRoot -Backend $backend } catch { }
if ($adminRoot -and (Test-Path -LiteralPath $adminRoot)) {
    $actions += New-Action -Id 'open-folder' -Label 'Ouvrir le dossier' -Kind 'manual' `
        -Help ("Ouvre le dossier d'outils d'administration dans l'explorateur Windows : " + $adminRoot)
}

# SCOPE: the computer's updates. Windows Update is not an account's business.
New-ModuleObject -Id 'wu-history' -Theme 'windows-update' -Label 'Historique' -Scope 'machine' -Status 'ok' -Fields @(
    New-Field -Key 'lastReboot' -Label 'Dernier redémarrage' -Value $lastBoot -Kind 'date' -Status 'neutral' `
        -Help 'Date et heure du dernier démarrage de Windows.'
    New-Field -Key 'waasMedic' -Label 'WaaSMedic (démarrage)' -Value $wmTxt -Kind 'text' -Status $(if ($wmTxt -eq 'Désactivé') {'ok'} else {'neutral'}) `
        -Help 'Service Windows Update Medic : répare et réactive automatiquement Windows Update (défait les désactivations). Désactivé = neutralisé ; Manuel/Auto = il peut encore agir.'
) -Actions $actions
