# @author Florent HAZARD <f.hazard@sowapps.com>
<# READING: is current flowing into the battery, or out of it?

   THE SOURCE IS NOT WHAT WE WATCH. "Mains" or "battery" says little on its own: plugged in
   yet discharging means the charger cannot keep up; unplugged, it is normal. What matters
   is the DIRECTION of the current, and that is what must wake the Power card -- plugging in
   or out then shows without anyone looking, where a display alone serves the cache.

   Returns 'charge', 'decharge', 'stable' or 'aucune'. One WMI read, nothing else.
   See doc/progress/targeting/surveillance.md.
#>
$backend = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
# ONLY THE PIECES THIS READING USES (lib/pieces.ps1), never the whole library: a sentinel is run at every round of
# the watch, from the server's own process, and `common.ps1` re-parses its fifty-six pieces each time -- measured at 706..1 024 ms on 26/11, for one WMI read.
. (Join-Path $backend 'lib/pieces.ps1')
foreach ($piece in (Get-VigiePieceFiles -LibDir (Join-Path $backend 'lib') -Pieces @('power'))) { . $piece }
Get-PowerFlow
