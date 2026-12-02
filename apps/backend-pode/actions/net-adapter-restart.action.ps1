# @author Florent HAZARD <f.hazard@sowapps.com>
# @rights: admin   -- disabling an adapter is a machine-wide change
# @label: Redémarrer l'adaptateur réseau
<#
    Action: it takes the network adapter down and brings it back up.

    WHY IT IS ITS OWN ACTION, ON THE NETWORK CARD. It is the gesture that forces Windows to re-establish its
    addresses and routes, and to have them copied again by whatever mirrors them -- WSL among others. It belongs
    to the network, not to WSL, so it stays reachable at any time from the card whose subject it is, whether or
    not anything else is wrong.

    IT CUTS THE MACHINE for a few seconds, and that is the whole of its cost: every connection in progress ends.
    Nothing is lost on disk, nothing is killed, and the adapter comes back on its own.

    IT NEVER LEAVES THE ADAPTER DOWN. The enabling is in a `finally`, and a last check re-enables it if anything
    at all went wrong in between: a computer left without a network by a repair is worse than the fault.
#>
param([string]$Module, [hashtable]$Params)

# WHICH ADAPTER: the one carrying the preferred default route, not a name written down somewhere. With a VPN or a
# dock, the answer changes from one day to the next, and the user asked for the one that is actually working.
$adapter = ''
$before = ''
try {
    $route = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | Sort-Object RouteMetric | Select-Object -First 1)
    $before = "$($route.NextHop)"
    $adapter = "$((Get-NetAdapter -InterfaceIndex $route.ifIndex -ErrorAction Stop).Name)"
} catch { }
if ($Params -and $Params.adapter) { $adapter = "$($Params.adapter)" }
if (-not $adapter) {
    return @{ message = 'Aucun adaptateur ne porte de route par défaut : rien à redémarrer.'; result = @{ ok = $false } }
}

$steps = @()
try {
    try {
        Disable-NetAdapter -Name $adapter -Confirm:$false -ErrorAction Stop
        $steps += 'désactivé'
        Start-Sleep -Seconds 3
    } finally {
        Enable-NetAdapter -Name $adapter -Confirm:$false -ErrorAction SilentlyContinue
        $steps += 'réactivé'
    }
    # WAIT FOR IT TO BE BACK before answering: an answer given while the link is still down says nothing, and the
    # card recomputed on it would show the cut as if it were the result.
    $backAt = ''
    $deadline = (Get-Date).AddSeconds(60)
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 2
        try { $backAt = "$(@(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | Sort-Object RouteMetric | Select-Object -First 1).NextHop)" } catch { $backAt = '' }
        if ($backAt) { break }
    }
    if (-not $backAt) {
        return @{ message = "L'adaptateur $adapter a été redémarré mais Windows n'a pas encore de route par défaut."; result = @{ ok = $false; invalidate = @('net.probe.ps1', 'wsl.probe.ps1') } }
    }
    $said = if ($before -and $backAt -ne $before) { " La passerelle a changé : $before puis $backAt." } else { '' }
    return @{ message = "Adaptateur $adapter redémarré, sortie rétablie par $backAt." + $said; result = @{ ok = $true; invalidate = @('net.probe.ps1', 'wsl.probe.ps1') } }
} catch {
    return @{ message = "Redémarrage de $adapter en échec : $($_.Exception.Message)"; result = @{ ok = $false; invalidate = @('net.probe.ps1', 'wsl.probe.ps1') } }
} finally {
    # THE LAST WORD IS ALWAYS "UP". Whatever happened above, the adapter does not stay disabled.
    try {
        if ("$((Get-NetAdapter -Name $adapter -ErrorAction Stop).Status)" -ne 'Up') {
            Enable-NetAdapter -Name $adapter -Confirm:$false -ErrorAction SilentlyContinue
        }
    } catch { }
}
