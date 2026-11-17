# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: paths, series, settings, store, var
<#
    Intent: THE EPHEMERAL PORTS -- the one reserve whose exhaustion makes every connection of every application
    fail, Vigie's own included: 85 exhaustions were logged from 06/07 to 17/09. Three readings of very different
    prices live here, and keeping them together is what makes the choice between them visible: the range (netsh,
    200 ms per protocol, kept an hour), the occupancy (a native table, 3 ms, taken at every pass), and WHO HOLDS
    THEM (Get-NetTCPConnection, 7,6 s, the only reading that sees a port taken without a connection -- rare, dated,
    and brought forward by Windows's own complaint).
    Usage: dot-sourced through the pieces, never run on its own. These readings left watches.ps1 on 17/11 when that
    file passed its size ceiling: a subject of its own, not a corner of the watch.
#>

<#
    THE EPHEMERAL RANGE OF BOTH PROTOCOLS, READ ONCE AN HOUR AND AFTER EACH START OF WINDOWS.

    Get-EphemeralPortRange runs netsh, which is a process to start: 200 ms per protocol, measured, against 3 ms for
    reading the ports in use. Asking it at every pass of the watch would make the range cost a hundred times what it
    guards. It changes at a setting or a restart, so an hour is generous.

    This was written inside net.probe.ps1 and is now shared with the port watch: one reading, one definition (D15).
#>
function Get-EphemeralPortRanges {
    param([string]$Backend = (Get-BackendRoot))
    $file = Get-VarPath -Backend $Backend -Kind 'cache' -File 'dynamic-ports.json'
    $nowT = [long][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $bootAt = $nowT - [long]([Environment]::TickCount64 / 1000)
    $ranges = $null
    if (Test-PathSafe $file) { try { $ranges = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }
    if ($ranges -and $ranges.tcp -and $ranges.udp -and
        [math]::Abs([long]$ranges.bootAt - $bootAt) -le 120 -and ($nowT - [long]$ranges.readAt) -le 3600) {
        return $ranges
    }
    $tcp = Get-EphemeralPortRange -Protocol 'tcp'
    $udp = Get-EphemeralPortRange -Protocol 'udp'
    if (-not $tcp -or -not $udp) { return $ranges }
    try { $null = Update-StateJson -Path $file -Set @{ bootAt = $bootAt; readAt = $nowT; tcp = $tcp; udp = $udp } } catch { }
    return [pscustomobject]@{ bootAt = $bootAt; readAt = $nowT; tcp = [pscustomobject]$tcp; udp = [pscustomobject]$udp }
}

<#
    THE EPHEMERAL PORTS, WATCHED WHERE THEY EMPTY -- and written only when there is something to read.

    Why: Windows logs "all ephemeral ports are in use" (Tcpip 4231/4266) 75 times since 25/07 on this computer, and
    two identical events are never closer than six hours -- it suppresses the repeats, so the count is a floor, not a
    total. By the time anyone reads the card, the reserve is back to 1 % and the table names processes that had
    nothing to do with it. The card's advice -- close the one holding the most -- was therefore unusable.

    What this does: READS at every pass, which costs 2,8 ms measured for TCP and UDP together, and WRITES only when
    the occupancy reaches PortWatchPercent, or during the PortWatchAfterMinutes that follow one of those events.
    While the reserve is idle, not one line is written: a point every thirty seconds saying "1 %" teaches no one
    anything and fills the disk of the machine whose disk we watch.

    The event log is re-read at most every five minutes, and the answer kept: Get-WinEvent costs far more than the
    port reading it guards, so asking it thirty times a minute would cost more than the whole watch.
#>
<#
    WHO HOLDS THE EPHEMERAL PORTS -- A RARE READING, STORED AND DATED.

    This is the last reading of the project that still goes through Get-NetTCPConnection, and it is the only one
    that cannot do without it: a port taken by bind() without a connection appears in NO native table. Read raw on
    16/11, the native table (TCP_TABLE_OWNER_PID_ALL) held 361 rows in the ephemeral range and not one in the Bound
    state, while the cmdlet saw 1 929, of which 1 583 bound. The question "is one process holding a heap?" has no
    cheap answer, and will not get one.

    ITS PRICE WAS MEASURED AT 1,5 s ON 30/09 AND AT 7,6 s ON 16/11, on this same computer: it is proportional to the
    number of rows, and WSL's network host held 1 941 ephemeral ports that day. The reading was taken inside
    net.probe, on a card recomputed every five minutes -- 288 times a day, some thirty-six minutes of machine. That
    is what made the network card take 13 seconds and the port watch overrun its five-second ceiling.

    So it leaves the regular pass and becomes a RARE reading: taken at its own pace by its own watch task, stored
    with the moment it was taken, and read from there by everyone -- the card and the watch alike. Windows's own
    complaint (Tcpip 4231/4266) is the one event that brings it forward, and it does so once per complaint, not at
    every pass of the window that follows.
#>
function Get-PortHoldings {
    param([string]$Backend = (Get-BackendRoot))
    $statePath = Get-VarPath -Backend $Backend -Kind 'cache' -File 'port-watch.json'
    if (-not (Test-PathSafe $statePath)) { return $null }
    $j = $null
    try { $j = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return $null }
    if (-not $j -or -not $j.heldAt) { return $null }
    $at = $null
    try { $at = [datetime]([long]$j.heldAt) } catch { return $null }
    $byProcess = @()
    foreach ($o in @($j.holders)) {
        if (-not $o) { continue }
        $byProcess += [pscustomobject]@{ ProcessId = [int]$o.pid; Count = [int]$o.c; States = "$($o.s)" }
    }
    return [pscustomobject]@{ Held = [int]$j.held; ByProcess = $byProcess; At = $at }
}

# TAKEN ONLY WHEN IT IS DUE, and the stored reading returned the rest of the time. -Force ignores the pace, for a
# gesture that wants the figure of the moment. A reading that fails leaves the previous one standing: no answer
# from Windows is not the same thing as no port held.
function Update-PortHoldings {
    param([string]$Backend = (Get-BackendRoot), [switch]$Force)
    $everyMin = 30
    try { $everyMin = [int](Get-ModuleSetting -Unit 'network' -Key 'PortHoldingsMinutes' -Backend $Backend) } catch { }
    $known = Get-PortHoldings -Backend $Backend
    if (-not $Force) {
        if ($everyMin -le 0) { return $known }
        if ($known -and (([datetime]::UtcNow - $known.At).TotalMinutes -lt $everyMin)) { return $known }
    }
    $ranges = $null
    try { $ranges = Get-EphemeralPortRanges -Backend $Backend } catch { }
    if (-not $ranges -or -not $ranges.tcp) { return $known }
    $held = $null
    try { $held = Get-HeldEphemeralPorts -Start ([int]$ranges.tcp.Start) } catch { }
    if (-not $held) { return $known }
    $holders = @()
    foreach ($o in @($held.ByProcess | Select-Object -First 10)) {
        $holders += @{ pid = [int]$o.ProcessId; c = [int]$o.Count; s = "$($o.States)" }
    }
    $statePath = Get-VarPath -Backend $Backend -Kind 'cache' -File 'port-watch.json'
    try {
        $null = Update-StateJson -Path $statePath `
                -Set @{ held = [int]$held.Held; holders = $holders; heldAt = ([datetime]::UtcNow).Ticks }
    } catch { }
    return (Get-PortHoldings -Backend $Backend)
}

function Invoke-PortWatch {
    param([string]$Backend = (Get-BackendRoot))
    $percent = 50
    $afterMin = 15
    try { $percent = [int](Get-ModuleSetting -Unit 'network' -Key 'PortWatchPercent' -Backend $Backend) } catch { }
    try { $afterMin = [int](Get-ModuleSetting -Unit 'network' -Key 'PortWatchAfterMinutes' -Backend $Backend) } catch { }

    $ranges = $null
    try { $ranges = Get-EphemeralPortRanges -Backend $Backend } catch { }
    if (-not $ranges -or -not $ranges.tcp -or -not $ranges.udp) { return $null }
    $usage = @{}
    $worst = 0
    foreach ($proto in 'tcp', 'udp') {
        $range = $ranges.$proto
        $u = $null
        try { $u = Get-EphemeralPortUsage -Protocol $proto -Start ([int]$range.Start) -Count ([int]$range.Count) } catch { }
        if (-not $u -or $u.Limit -le 0) { continue }
        $usage[$proto] = $u
        $pct = [int][math]::Round(100.0 * $u.Used / $u.Limit)
        if ($pct -gt $worst) { $worst = $pct }
    }
    if (-not $usage.Count) { return $null }

    # THE LAST COMPLAINT OF WINDOWS, asked at most every five minutes and kept in between.
    $statePath = Get-VarPath -Backend $Backend -Kind 'cache' -File 'port-watch.json'
    $nowUtc = [datetime]::UtcNow
    $askedTicks = 0
    $eventTicks = 0
    $heldTicks = 0
    try {
        if (Test-PathSafe $statePath) {
            $j = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
            $askedTicks = [long]$j.askedAt
            $eventTicks = [long]$j.eventAt
            $heldTicks = [long]$j.heldAt
        }
    } catch { }
    if ($afterMin -gt 0 -and (-not $askedTicks -or ($nowUtc - [datetime]$askedTicks).TotalMinutes -ge 5)) {
        try {
            $last = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Tcpip'; Id = 4231, 4266
                                                       StartTime = $nowUtc.ToLocalTime().AddMinutes(-($afterMin + 10)) } -ErrorAction Stop |
                      Sort-Object TimeCreated -Descending | Select-Object -First 1)
            if ($last.Count) { $eventTicks = $last[0].TimeCreated.ToUniversalTime().Ticks }
        } catch { }
        $askedTicks = $nowUtc.Ticks
        try { $null = Update-StateJson -Path $statePath -Set @{ askedAt = $askedTicks; eventAt = $eventTicks } } catch { }
    }
    $afterComplaint = ($afterMin -gt 0 -and $eventTicks -and ($nowUtc - [datetime]$eventTicks).TotalMinutes -le $afterMin)

    # A COMPLAINT NEWER THAN THE STORED READING MAKES THAT READING DUE, and the task that owns it takes it in this
    # very round. Marking it at every pass of the fifteen-minute window would pay the seven seconds thirty times
    # over for one single incident; comparing the two moments pays it once.
    if ($afterComplaint -and [long]$eventTicks -gt [long]$heldTicks) {
        try { $null = Update-StateJson -Path $statePath -Set @{ heldAt = 0 } } catch { }
    }

    <#
        WHAT THE CHEAP GAUGE CANNOT SAY -- read, not taken, and READ BEFORE DECIDING.

        The gauge above comes from GetExtendedTcpTable, which lists the CONNECTIONS. A socket merely BOUND to a port
        -- bind() called, neither listening nor connected -- holds that port and appears in none of those tables.
        Measured on 30/09: 128 counted against 381 distinct ephemeral ports really held, 335 of them bound; on
        17/11, 241 against 2 157, 1 931 of them bound. The difference is not noise, it is the whole phenomenon:
        WSL's network host alone held 1 963 bound ports the gauge could not see, while the card announced 1 %.

        AND THAT IS WHY THE THRESHOLD CANNOT BE DECIDED ON THE GAUGE. It was: a reserve 13 % held read as 1 %, so a
        bind() leak -- the only shape the exhaustions on this computer have ever taken -- could never reach 50 %
        and the watch would have kept nothing right up to the failure. The only thing that ever made it write was
        Windows's own complaint, which arrives when it is already too late. The held count decides too, from now on.

        It costs nothing to read here: Update-PortHoldings owns the slow reading, at its own pace, and this is the
        value it last found, with the moment it found it.
    #>
    $boundTop = @()
    $distinct = 0
    $heldAt = $null
    $heldPct = 0
    $held = Get-PortHoldings -Backend $Backend
    if ($held) {
        $distinct = [int]$held.Held
        $heldAt = $held.At
        if ([int]$ranges.tcp.Count -gt 0) { $heldPct = [int][math]::Round(100.0 * $distinct / [int]$ranges.tcp.Count) }
        foreach ($o in @($held.ByProcess | Select-Object -First 5)) {
            $pn = "$((Get-Process -Id $o.ProcessId -ErrorAction SilentlyContinue).ProcessName)"
            if (-not $pn) { $pn = "pid $($o.ProcessId)" }
            $boundTop += @{ n = $pn; pid = [int]$o.ProcessId; c = [int]$o.Count; s = "$($o.States)" }
        }
    }

    # NOTHING TO SAY: the reserve is idle, nothing holds a heap of it, and Windows has not complained. We read, we
    # keep nothing -- at 1 % occupancy a line every thirty seconds teaches no one anything.
    $overThreshold = ($percent -lt 100 -and ($worst -ge $percent -or $heldPct -ge $percent))
    if (-not $afterComplaint -and -not $overThreshold) { return $null }

    # WHY IT WAS KEPT, in the point itself: a series whose lines do not say what triggered them cannot be read
    # back. 'tenus' is the one the gauge was blind to.
    $why = if ($afterComplaint) { 'plainte' } elseif ($worst -ge $percent) { 'seuil' } else { 'tenus' }
    $point = [ordered]@{ t = $nowUtc.ToString('o'); v = $worst; why = $why }
    if ($distinct) {
        $point.held = $distinct
        $point.holders = $boundTop
        # DATED, because it is no longer taken at the moment of the point: a held count without its moment would
        # read as the state of this very second.
        if ($heldAt) { $point.heldAt = $heldAt.ToString('o') }
    }
    foreach ($proto in 'tcp', 'udp') {
        if (-not $usage[$proto]) { continue }
        $holders = @()
        foreach ($o in @($usage[$proto].ByProcess | Select-Object -First 5)) {
            $name = if ($o.ProcessId -eq 0) { 'TIME_WAIT' } else {
                $pn = "$((Get-Process -Id $o.ProcessId -ErrorAction SilentlyContinue).ProcessName)"
                if (-not $pn) { $pn = "pid $($o.ProcessId)" }
                $pn
            }
            $holders += @{ n = $name; pid = [int]$o.ProcessId; c = [int]$o.Count }
        }
        $point[$proto] = @{ used = [int]$usage[$proto].Used; limit = [int]$usage[$proto].Limit; top = $holders }
    }
    try { $null = Write-HistoryPoint -Backend $Backend -MeasureId 'net.ports' -Point ([pscustomobject]$point) } catch { }
    return [pscustomobject]@{ Percent = $worst; HeldPercent = $heldPct; AfterComplaint = $afterComplaint }
}
