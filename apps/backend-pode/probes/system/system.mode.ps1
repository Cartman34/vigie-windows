# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    THE MODES OF THE `system` MODULE, BOTH IN ONE READING: is the machine quiet, and is anybody looking?

    A mode is a PACE, never a verdict (D124): it says how often a computation is worth taking. These two relax
    the pace -- `calm` when nothing better is using the processor, `absent` when nobody has opened the panel.
    Neither stops anything, and a card asked for while one of them holds is served from the cache with its age.

    ONE SCRIPT FOR BOTH, because the cost of a mode is not its reading but its loading. A mode script is run by
    `& file.ps1`, so in its own scope, and a `$script:` variable is read in the scope of the script RUNNING, not
    the one that defined the function (the rule of 15/11, `lib/pieces.ps1`). Its pieces must therefore be read
    again at every call, even inside the server process which already holds them all -- 56 to 170 ms measured
    on 01/12 for one load of the fourteen files these two subjects pull in. Asked separately, that was paid
    twice a round. Asked together, once.

    Cheap by construction otherwise: one 250 ms sample of the total processor load -- which IS the measurement,
    not waste -- one small file read, and the games mode taken from what the watch has already recorded.
    Nothing started, nothing enumerated.

    IT ANSWERS WITH A TABLE, one entry per mode key declared in `module.psd1`. A script that gives back a single
    line still works and is still the form of a one-mode script; `lib/modes.ps1` tells them apart by type.
#>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THESE TWO READINGS USE (lib/pieces.ps1), never the whole library: `common.ps1` brings in its
# fifty-six pieces for the four functions below, and cost 483 of the 600 ms this reading took, measured on 15/11.
. (Join-Path $backend 'lib/pieces.ps1')
foreach ($piece in (Get-VigiePieceFiles -LibDir (Join-Path $backend 'lib') -Pieces @('games', 'panel', 'settings'))) { . $piece }
# The processor load lives in a file that is loadable alone, and is taken as such.
. (Join-Path (Split-Path (Split-Path $backend -Parent) -Parent) 'scripts/lib/system-metrics.ps1')

$calm = & {
    # A game is never a quiet moment, whatever the processor says.
    if (Get-GameModeName -Backend $backend) { return 'non' }
    $load = Get-ProcessorLoad -SampleMs 250
    if ($null -eq $load) { return 'inconnu' }
    if ($load -le 25) { return 'oui' }
    return 'non'
}

$absent = & {
    $after = 10
    try { $after = [int](Get-ModuleSetting -Unit 'system' -Key 'PanelAbsentMinutes' -Backend $backend) } catch { }
    # 0 SWITCHES THE MODE OFF, and everything goes back to its ordinary pace: the way out for whoever finds a
    # card too old, without having to undo the intervals one by one.
    if ($after -le 0) { return 'non' }
    $seen = Get-PanelSeen -Backend $backend
    # NEVER LOOKED SINCE THE SERVER STARTED is an absence like any other -- and it costs nothing: a computation
    # that has never run is infinitely late, so the scheduler takes it at the first pass whatever its interval says.
    if (-not $seen) { return 'oui' }
    if (([datetime]::UtcNow - $seen).TotalMinutes -ge $after) { return 'oui' }
    return 'non'
}

@{ calm = "$calm"; absent = "$absent" }
