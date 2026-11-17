# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    MODE: is anybody looking?

    A card on nobody's screen does not need to be a minute old. Six probes were being computed from five to twelve
    times faster than anything consuming them -- the storage card every five minutes for a measurement sampled
    every thirty, the Vigie card every five minutes for readings that move at a deployment -- and that pace was
    paid day and night, panel open or closed.

    This mode does not stop anything. The server relieves because it watches, not because someone is looking
    (D124), and every computation keeps a pace here; it simply takes its relaxed one. A card asked for while the
    mode is on is served from the cache, with its age, exactly as any other card is.

    Cheap by construction: one small file read, written by the route the panel comes through. Nothing enumerated,
    nothing started -- this is consulted at every pass of the watch, like every other mode, and `calm` already
    costs 500 ms of each pass for its processor sample.
#>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $backend 'lib/pieces.ps1')
foreach ($piece in (Get-VigiePieceFiles -LibDir (Join-Path $backend 'lib') -Pieces @('panel', 'settings'))) { . $piece }

$after = 10
try { $after = [int](Get-ModuleSetting -Unit 'system' -Key 'PanelAbsentMinutes' -Backend $backend) } catch { }
# 0 SWITCHES THE MODE OFF, and everything goes back to its ordinary pace: the way out for whoever finds a card
# too old, without having to undo the intervals one by one.
if ($after -le 0) { 'non'; return }

$seen = Get-PanelSeen -Backend $backend
# NEVER LOOKED SINCE THE SERVER STARTED is an absence like any other -- and it costs nothing: a computation that
# has never run is infinitely late, so the scheduler takes it at the first pass whatever its interval says.
if (-not $seen) { 'oui'; return }
if (([datetime]::UtcNow - $seen).TotalMinutes -ge $after) { 'oui'; return }
'non'
