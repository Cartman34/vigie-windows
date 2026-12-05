# @author Florent HAZARD <f.hazard@sowapps.com>
# @rights: all   -- needs no privilege Windows does not already grant (D65)
# @execution: session   -- WSL belongs to the session: the service account has no distribution
<#
    Action: what the WSL distributions really hold, seen from the inside.

    WHY IT EXISTS. A virtual disk never gives back the space freed inside it: 150,7 GB on C: on 28/09, for far less
    content, and the storage card could only see the file. Only a reading made INSIDE the distribution can tell the
    difference, and the server app has none -- it runs under a service account, where WSL does not exist.

    WHAT IT DOES NOT DO: start a distribution. Only those already running are read; starting a virtual machine to take
    a measurement would cost more than what is being measured.
#>
param([string]$Module, [hashtable]$Params)

<#
    AND WHAT WSL ITSELF HAS TO SAY, brought back with the measurement.

    WSL speaks only on the console of whoever runs it: nothing of it reaches the Windows journal. Its warnings
    were therefore visible to nobody but the person typing -- a key written in the wrong section of `.wslconfig`
    was ignored for weeks, and the reclaiming of memory it was meant to switch on never ran.

    It has to be asked HERE: the configuration and the distributions belong to the account, and the server app
    runs under a service account that has neither. `--status` and `--version` answer without starting anything,
    and both carry a deadline: a cold WSL can be slow, and being patient is a choice, not a risk.
#>
$messages = @()
$timedOut = $false
foreach ($question in @(@('--status'), @('--version'))) {
    # THE ONE DOOR (lib/wsl.ps1): the answer comes back as a state, so a silence, a refusal and a failure are
    # three different things here instead of three identical strings.
    $r = Invoke-WslCommand -Arguments $question -TimeoutSeconds 30
    <#
        THE FIRST SILENCE STOPS THE READING, and it saves seven calls.

        A wedged WSL does not answer the second question any better than the first, and each unanswered call
        leaves behind a `wsl.exe` the deadline cannot kill -- on 05/12, twenty-four of them, in batches of eight,
        one batch per attempt, because this reading went on asking its whole list every time. One silence is
        enough to know: everything below needs a WSL that speaks.
    #>
    if ($r.State -eq 'timeout') {
        return @{
            message = "WSL n'a pas répondu dans le délai : lecture abandonnée."
            result  = @{ ok = $true; distributions = @(); messages = @(); timedOut = $true
                         gateway = ''; gatewayState = 'timeout'; gatewayDistro = ''; rootAccess = ''
                         vmStartedAt = ''; at = (Get-Date).ToUniversalTime().ToString('o') }
        }
    }
    foreach ($line in @("$($r.Output)" -split "`r?`n")) {
        # WSL PREFIXES WHAT IT HAS TO SAY WITH ITS OWN NAME. Everything else is the answer we asked for.
        $t = "$line".Trim() -replace "`0", ''
        if ($t -match '^wsl\s*:\s*(.+)$') { $messages += $Matches[1].Trim() }
    }
}
$messages = @($messages | Select-Object -Unique)

# WHICH START OF THE VIRTUAL MACHINE WE ARE TALKING ABOUT. WSL reads its configuration when it STARTS, and says
# what it thinks of it then -- asked later, while it runs, it repeats nothing. So what it said is only true of
# the instance that was up at the time, and the reader needs to know which one.
$vmStarted = ''
foreach ($vm in @(Get-Process -Name 'vmmemWSL', 'wslservice' -ErrorAction SilentlyContinue)) {
    try { $vmStarted = $vm.StartTime.ToUniversalTime().ToString('o'); break } catch { }
}

$distributions = @()
$running = @()
try {
    $running = @(Get-WslRunningDistributions -TimeoutSeconds 20)
    foreach ($name in @($running)) {
        # df on the root, in bytes: one line to read, and nothing that depends on a human-readable layout.
        $df = Invoke-WslCommand -Distribution $name -TimeoutSeconds 20 -Arguments @('-e', 'df', '-B1', '--output=size,used,target', '/')
        $lines = @("$($df.Output)" -split "`r?`n")
        foreach ($line in @($lines | Select-Object -Skip 1)) {
            $parts = @("$line".Trim() -split '\s+' | Where-Object { $_ })
            if ($parts.Count -lt 3) { continue }
            $size = 0; $used = 0
            if (-not [int64]::TryParse($parts[0], [ref]$size)) { continue }
            if (-not [int64]::TryParse($parts[1], [ref]$used)) { continue }
            $distributions += @{ name = $name; sizeBytes = $size; usedBytes = $used; mount = "$($parts[2])" }
            break
        }
    }
} catch {
    return @{ message = "Lecture WSL impossible : $($_.Exception.Message)"; result = @{ ok = $false } }
}

<#
    AND THE ROUTE WSL IS USING, which only exists inside it.

    In mirrored networking WSL copies the host's routes, and never updates one in place: when the router hands
    out a new subnet, the old default route goes and the new one does not come. Linux then answers "Network is
    unreachable" while Windows is online, and nothing on the computer says so -- lived on 02/12, hunting for an
    hour. The gateway is read here, where a distribution is already being questioned, and the card compares it
    with the host's. No distribution is started for it: only those already running are asked.
#>
$gateway = ''
$gatewayState = $(if ($running.Count) { '' } else { 'stopped' })
$gatewayDistro = ''
$rootAccess = ''
if ($running.Count) {
    $gatewayDistro = "$($running[0])"
    $route = Get-WslDefaultGateway -Distribution $gatewayDistro -TimeoutSeconds 15
    $gateway = "$($route.Gateway)"
    $gatewayState = "$($route.State)"
    # CAN THE REPAIR EVEN RUN? It needs root, and root can be refused -- by /etc/wsl.conf, by the distribution or
    # by a policy. Asked now, with the reading, so the card never offers a button that cannot work.
    $rootAccess = "$((Test-WslRootAccess -Distribution $gatewayDistro -TimeoutSeconds 15).State)"
}

@{
    message = $(if ($distributions.Count) { "$($distributions.Count) distribution(s) lue(s)." } else { 'Aucune distribution WSL en marche.' })
    result  = @{ ok = $true; distributions = $distributions; messages = @($messages); timedOut = $timedOut
                 gateway = $gateway; gatewayState = $gatewayState; gatewayDistro = $gatewayDistro; rootAccess = $rootAccess
                 vmStartedAt = $vmStarted; at = (Get-Date).ToUniversalTime().ToString('o') }
}
