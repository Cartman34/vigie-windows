# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    MODE: is the machine quiet right now?

    Some computations are worth their cost only when nobody is using the machine for anything better. Listing the
    packages questions winget, choco and pip and takes 3,7 s; it is wanted once a day, at a quiet moment -- the
    owner's words on 29/09 -- and never while the processor is already busy.

    Cheap by construction: one 250 ms sample of the total processor load, and the games mode read from what the watch
    has already recorded. Nothing is started, nothing is enumerated.

    AND NOTHING LOADED THAT IT DOES NOT USE. This mode is consulted at every pass of the watch, by every task that
    asks whether a mode is active -- and `common.ps1` cost 483 ms of the 600 this script took, measured on 15/11, to
    bring in fifty-six pieces for the two functions below. It asks for the one subject it calls, `games`, and
    `pieces.ps1` pulls in what that needs in turn from its own `@uses:` header; the processor load lives in a file
    that is loadable alone and is taken as such.
#>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $backend 'lib/pieces.ps1')
foreach ($piece in (Get-VigiePieceFiles -LibDir (Join-Path $backend 'lib') -Pieces @('games'))) { . $piece }
. (Join-Path (Split-Path (Split-Path $backend -Parent) -Parent) 'scripts/lib/system-metrics.ps1')

# A game is never a quiet moment, whatever the processor says.
if (Get-GameModeName -Backend $backend) { 'non'; return }

$load = Get-ProcessorLoad -SampleMs 250
if ($null -eq $load) { 'inconnu'; return }
if ($load -le 25) { 'oui'; return }
'non'
