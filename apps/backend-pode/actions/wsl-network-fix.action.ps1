# @author Florent HAZARD <f.hazard@sowapps.com>
# @rights: all   -- needs no privilege Windows does not already grant (D65)
# @execution: session   -- WSL belongs to the session: the service account has no distribution
# @label: Rétablir la sortie réseau de WSL
<#
    Action: it gives WSL back its way out, from the inside.

    WHY. In mirrored networking WSL copies the host's routes and never updates one in place -- it removes, then
    re-adds. When the router hands out a new subnet, the removal happens and the addition does not: Linux answers
    "Network is unreachable" while Windows is online. WSL only re-reads the host's network when it starts, so
    nothing fixes itself.

    WHAT IT DOES, in order: it bounces the interface inside WSL, which makes the copy happen again; failing that
    it writes the route from the gateway Windows is actually using. Nothing running under Linux is killed and
    Windows keeps its network -- which is why this is the first thing offered, and restarting the Windows
    adapter, on the network card, only the fallback.

    WHAT IT DOES NOT DO: start a distribution, or restart WSL. A stopped WSL has no route to repair, and a
    restart would kill what the user is running in it.
#>
param([string]$Module, [hashtable]$Params)

if (-not (Test-WslPresent)) {
    return @{ message = "WSL n'est pas installé pour ce compte."; result = @{ ok = $false } }
}
$running = @(Get-WslRunningDistributions -TimeoutSeconds 20)
if (-not $running.Count) {
    return @{ message = 'Aucune distribution WSL en marche : il n''y a pas de route à rétablir.'; result = @{ ok = $false; invalidate = @('wsl.probe.ps1') } }
}

# THE GATEWAY WINDOWS IS ACTUALLY USING, and the lowest metric is the one it prefers: with a VPN or a second
# adapter up, several default routes exist at once and only that one carries the traffic.
$hostGateway = ''
try { $hostGateway = "$(@(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | Sort-Object RouteMetric | Select-Object -First 1).NextHop)" } catch { }
if (-not $hostGateway) {
    return @{ message = 'Windows lui-même n''a pas de route par défaut : rien à recopier dans WSL.'; result = @{ ok = $false; invalidate = @('wsl.probe.ps1') } }
}

$done = @()
$failed = @()
$state = 'ok'
foreach ($name in $running) {
    $r = Repair-WslNetwork -Distribution $name -HostGateway $hostGateway -TimeoutSeconds 30
    if ($r.Ok) { $done += "$name ($($r.Gateway))" }
    else { $failed += "$name : $($r.State)"; $state = "$($r.State)" }
}

if ($done.Count -and -not $failed.Count) {
    return @{ message = 'Sortie rétablie pour ' + ($done -join ', ') + '.'; result = @{ ok = $true; invalidate = @('wsl.probe.ps1') } }
}
# IT FAILED, AND THE NEXT STEP IS NAMED. A failure that only says "failed" leaves the user with nothing to try;
# the adapter restart lives on the network card and forces Windows to have its routes copied again.
$why = switch ($state) {
    'root-refused'   { 'WSL refuse les droits root dans la distribution : la réparation depuis l''intérieur est impossible.' }
    'timeout'        { 'WSL n''a pas répondu dans le délai.' }
    'distro-missing' { 'La distribution n''est plus enregistrée.' }
    default          { 'WSL a refusé la remise en route de son interface.' }
}
return @{
    message = $why + ' Reste le redémarrage de l''adaptateur réseau, sur la carte Réseau : il coupe la machine quelques secondes et force Windows à faire recopier ses routes.'
    result  = @{ ok = $false; invalidate = @('wsl.probe.ps1') }
}
