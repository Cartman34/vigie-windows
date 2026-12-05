# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: client-app, format, log, measures, modes, operations, packages, paths, ports, scheduler, server-process, settings, state, store, var, watch-engine
<#
    Intent: CHEAP READINGS, AND AN EVENT WHEN THE VALUE CHANGES: not recomputing cards in a loop. A module declares one reading and one comparable value; when it changes, the cards that module named are recomputed.
    Usage: dot-sourced by common.ps1, never run on its own.
#>

# The LOCAL DNS PROXY, if there is one: the Windows service whose process listens on port
# 53. Detected by BEHAVIOUR rather than by name -- Acrylic today, anything else tomorrow,
# and null when there is none.
function Get-LocalDnsProxyService {
    try {
        $owner = Get-UdpEndpointOwner -Port 53
        if (-not $owner) { return $null }
        $svc = Get-ServiceByProcessId -ProcessId $owner
        if ($svc) { return [pscustomobject]@{ Name = $svc.Name; DisplayName = $svc.DisplayName; Pid = $owner } }
    } catch { }
    return $null
}




<#
    WHEN THE DISK EMPTIES FAST, VIGIE LOOKS BY ITSELF.

    The storage card can say where the space went, but only if someone presses the button. On 28/09 the disk went from
    112 GB free to 28 GB without anyone watching, and the answer -- 49,7 GB of debug traces and a virtual disk that
    never gives anything back -- was found by hand, days later.

    THE TRIGGER IS A FALL, NOT A LEVEL. A disk that has been at 30 GB for a year has nothing to explain; one that has
    just lost ten of them in a day does. The history of disk.free already holds what is needed, sampled every thirty
    minutes, and reading it costs a file.

    WHAT HOLDS IT BACK, and each of these was asked for: at most one automatic analysis a day, none while a mode says
    the machine is busy for its owner -- a game --, and none while anything else is already using the machine. The
    analysis itself is the one the button launches, with its own protection against running twice.
#>
<#
    HOW MANY GIGABYTES THE DISK HAS LOST over a window: the highest point of the window against the latest one, read
    from the history that is already sampled every thirty minutes. Separate from the decision that uses it, so the
    decision can be read -- and the reading tested -- without anything being started.

    $null when the history cannot answer: fewer than two points is not "no fall", it is "we do not know".
#>
function Get-DiskFreeFall {
    param([string]$Backend = (Get-BackendRoot), [int]$Hours = 24)
    $history = $null
    try { $history = Get-MeasureHistory -Backend $Backend -MeasureId 'disk.free' -Window ([TimeSpan]::FromHours($Hours)) } catch { }
    if (-not $history) { return $null }
    $values = @(@($history.points) | ForEach-Object { [double]$_.v })
    if ($values.Count -lt 2) { return $null }
    return (($values | Measure-Object -Maximum).Maximum - $values[-1])
}

<#
    WHAT WSL REALLY HOLDS, ASKED TO A CLIENT APP (SYS-DISK).

    A virtual disk never gives back what is freed inside it: 150,7 GB on C: on 28/09, for far less content. Only a
    reading made INSIDE the distribution can tell the difference, and the server app has none -- it runs under a
    service account, where WSL does not exist.

    So the server asks. It writes an order in the account's run folder and the client app runs it in its session, the
    mechanism that already serves every action needing a session (Invoke-ClientTask). The answer is kept for an
    hour: a virtual disk does not change size in a minute, and nobody is ever made to wait for it -- the card reads
    what is written, or says nothing about it.
#>
function Get-WslUsagePath {
    param([string]$Backend = (Get-BackendRoot))
    Get-VarPath -Backend $Backend -Kind 'cache' -File 'wsl-usage.json'
}

function Get-WslUsage {
    param([string]$Backend = (Get-BackendRoot))
    try {
        $path = Get-WslUsagePath -Backend $Backend
        if (-not (Test-PathSafe $path)) { return $null }
        $j = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
        # A READING WITH NO DISTRIBUTION RUNNING IS STILL A READING: it may carry what WSL had to say, which is
        # the part nobody else can see.
        if (-not $j) { return $null }
        return $j
    } catch { return $null }
}

function Update-WslUsage {
    param([string]$Backend = (Get-BackendRoot), [int]$EveryMinutes = 60)
    foreach ($held in @(Get-HeldResources -Backend $Backend)) {
        if ("$($held.resource)" -eq 'machine') { return $null }
    }
    $path = Get-WslUsagePath -Backend $Backend
    <#
        THE GATE IS READ IN TICKS, and it is the third time today that this matters: ConvertFrom-Json turns an ISO
        date back into a [datetime], whose string form is then local and no longer parses (D44). Read as text, the
        gate never held and a client app was asked every thirty seconds instead of every hour -- seen in its log.
    #>
    $kept = $null
    # THE FAILED ATTEMPTS, AND WHEN THE LAST ONE WAS MADE. They are kept beside the reading because a reading that
    # never came back writes nothing, and a loop that only counts answers never learns that it is getting none.
    $fails = 0
    $lastTry = 0
    try {
        if (Test-PathSafe $path) {
            $kept = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
            $ticks = [long]$kept.atTicks
            $fails = [int]"$($kept.askFails)"
            $lastTry = [long]"$($kept.askAtTicks)"
            if ($lastTry -lt $ticks) { $lastTry = $ticks }
            if ($ticks -and ([datetime]::UtcNow - [datetime]$ticks).TotalMinutes -lt $EveryMinutes) {
                <#
                    THE GATE OPENS EARLY WHEN WINDOWS HAS MOVED.

                    An hour is right for a virtual disk, which does not change size in a minute. It is far too slow
                    for a route: WSL copies the host's network and never updates a route in place, so the moment
                    Windows changes gateway, WSL is already wrong -- and waiting an hour to notice is waiting an
                    hour to say so. The owner spent that hour on 02/12.

                    So one cheap reading is taken here, from the Windows route table alone, and it is compared with
                    the gateway WSL last reported. They differ: the question is asked again now. They agree, or
                    there was no gateway to compare: the hour holds. Nothing is asked of WSL in this test -- it
                    costs one route lookup, some forty milliseconds, in a loop that runs every thirty seconds.
                #>
                $moved = $false
                try {
                    $keptGateway = "$($kept.gateway)"
                    $keptState = "$($kept.gatewayState)"
                    if ($keptGateway) {
                        $hostGateway = "$(@(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | Sort-Object RouteMetric | Select-Object -First 1).NextHop)"
                        if ($hostGateway -and $hostGateway -ne $keptGateway) { $moved = $true }
                    } elseif ($keptState -in @('failed', 'timeout', 'distro-missing')) {
                        <#
                            A READING THAT COULD NOT CONCLUDE IS NOT KEPT FOR AN HOUR.

                            Found on the deployment of 02/12, which is the case this guard exists for: one reading
                            came back without a gateway, the card announced that WSL had no route -- and the hourly
                            gate then held that answer for an hour, while WSL was online the whole time and the
                            action, asked by hand, answered correctly at once. The test above cannot help here:
                            there is no kept gateway to compare, which is precisely the state that needs asking
                            again. So a reading that failed is retried soon, not re-served.

                            Soon, not immediately: WSL answering nothing may be the truth, and the round runs every
                            thirty seconds.

                            AND THE RETRY BACKS OFF, because a WSL that is wedged does not come back by being
                            asked again. On 05/12 WSL hung with its virtual machine alive and answering nothing:
                            every call left a `wsl.exe` the deadline could not kill, and this retry kept spawning
                            them -- twenty-four of them piled up, in batches of eight, one batch per attempt. The
                            retry had a pace and no brake.

                            So the delay grows with the number of consecutive failures -- two minutes, then ten,
                            then thirty -- and past three it stops opening early at all: the ordinary hourly gate
                            takes over, and nothing is asked of a WSL that has already refused to answer three
                            times. It is counted on the ATTEMPT, not on the answer: an attempt that never comes
                            back is exactly the one to count, and counting answers left this loop unbraked.
                        #>
                        $delays = @(2, 10, 30)
                        if ($fails -lt $delays.Count) {
                            if (([datetime]::UtcNow - [datetime]$lastTry).TotalMinutes -ge $delays[$fails]) { $moved = $true }
                        }
                    }
                } catch { }
                if (-not $moved) { return $null }
            }
        }
    } catch { }
    # A CLIENT APP THAT BEATS, and nothing else: an account with no session has no WSL to look at either.
    $account = @(Get-ClientWatchRows -Backend $Backend | Where-Object { $_.Status -eq 'ok' } | Select-Object -First 1)
    if (-not $account.Count) { return $null }
    $answer = $null
    try { $answer = Invoke-ClientTask -Account "$($account[0].Account)" -Type 'wsl-usage' -Module 'wsl' -TimeoutSec 20 -Backend $Backend } catch { }
    <#
        AN ATTEMPT THAT CAME BACK WITH NOTHING IS WRITTEN DOWN, and this is the whole brake.

        Before this, a failed attempt wrote nothing at all: the kept reading kept its old date, the gate reopened
        on the same test two minutes later, and the loop had no way of knowing it had already failed. With a WSL
        that hangs rather than refuses, that is a call every two minutes for ever -- and each one left behind a
        `wsl.exe` that would not die (05/12, twenty-four of them).

        The count is merged into the file rather than written over it: the reading that is there, however old, is
        what the card still has to show, and an attempt that failed must not erase it.
    #>
    if (-not $answer -or -not $answer.result -or -not $answer.result.ok) {
        try { Update-StateJson -Path $path -Depth 6 -Set @{ askFails = ($fails + 1); askAtTicks = ([datetime]::UtcNow).Ticks } | Out-Null } catch { }
        return $null
    }
    $entry = [ordered]@{
        at            = ([datetime]::UtcNow).ToString('o')
        atTicks       = ([datetime]::UtcNow).Ticks
        account       = "$($account[0].Account)"
        # A SILENCE DOES NOT ERASE WHAT WAS MEASURED. The reading is only taken if a distribution happens to be
        # running at the hour of the poll; otherwise there is nothing to say, and saying nothing used to wipe the
        # last known figure. On 31/10 the card therefore showed "WSL 150,7 Go" with no mention that 99 of them
        # were empty -- the disk looked legitimate while it was about to kill WSL.
        distributions = @($(if (@($answer.result.distributions).Count) { @($answer.result.distributions) } elseif ($kept) { @($kept.distributions) } else { @() }))
        distributionsAt = $(if (@($answer.result.distributions).Count) { ([datetime]::UtcNow).ToString('o') } elseif ($kept) { "$($kept.distributionsAt)" } else { '' })
        # WHAT WSL SAID, kept with the measurement: it speaks on a console nobody is watching.
        #
        # AND A SILENCE DOES NOT ERASE IT. WSL reads its configuration when it starts and says what it thinks of
        # it then; asked an hour later it repeats nothing. Overwriting with that silence would lose the warning
        # exactly when it becomes useful. What was heard is kept, with the start of the machine it concerned --
        # the reader then knows whether it is still about the WSL running now.
        messages      = @($(if (@($answer.result.messages).Count) { @($answer.result.messages) } elseif ($kept) { @($kept.messages) } else { @() }))
        messagesVm    = $(if (@($answer.result.messages).Count) { "$($answer.result.vmStartedAt)" } elseif ($kept) { "$($kept.messagesVm)" } else { '' })
        # THE ROUTE WSL IS USING, AND WHEN IT WAS SEEN. Unlike the messages, a silence here DOES erase: a gateway
        # is a current fact, and showing yesterday's would be exactly the defect this field exists to catch. What
        # is kept instead is its date, so the card can say how old the comparison is -- or that there is none.
        gateway       = "$($answer.result.gateway)"
        gatewayState  = "$($answer.result.gatewayState)"
        gatewayDistro = "$($answer.result.gatewayDistro)"
        rootAccess    = "$($answer.result.rootAccess)"
        <#
            THE BRAKE IS RELEASED BY A READING THAT CONCLUDED, not by one that merely came back.

            Caught while proving the brake, and it would have made the whole guard useless: the reading reports
            `ok` when the CALL succeeded, and a WSL that stays silent still produces an orderly report saying so.
            Counting that as a success reset the counter at every attempt, so the delay never grew and the brake
            never engaged -- the exact loop of 05/12, with one more layer of politeness.

            So what releases the brake is the STATE of the route reading: 'ok', WSL answered; 'stopped', there
            was nothing to ask and nothing failed. Anything else is an attempt that did not conclude, and it
            counts.
        #>
        askFails      = $(if ("$($answer.result.gatewayState)" -in @('ok', 'stopped')) { 0 } else { $fails + 1 })
        askAtTicks    = ([datetime]::UtcNow).Ticks
        vmStartedAt   = "$($answer.result.vmStartedAt)"
        timedOut      = [bool]$answer.result.timedOut
    }
    try { Set-Content -LiteralPath $path -Value ($entry | ConvertTo-Json -Depth 6 -Compress) -Encoding UTF8 } catch { }
    return $entry
}

function Invoke-DiskWatch {
    param([string]$Backend = (Get-BackendRoot))
    <#
        IS THERE ANYTHING TO DO, BEFORE WHETHER WE MAY DO IT.

        This watch may start one analysis a day, and the pass runs every thirty seconds. The two questions it asks
        are not of the same nature: its own date and the fall of free space say whether there is ANYTHING TO DO --
        three files, 80 ms all told; the resources held and the active modes say whether we are ALLOWED TO DO IT --
        the accounts' inventory and a processor sample, 2 700 ms measured on 15/11.

        The permission used to be asked first, so almost three seconds were spent, every thirty seconds, to
        establish that there was nothing to do today. The task overran its 5 s ceiling on every pass: an error a
        minute for days, which buried every other one. Asking in this order changes no verdict -- nothing is
        started without both answers -- and the cost now falls on the day something may actually happen.
    #>
    $dropGb = 10.0
    $minHours = 24
    try { $dropGb = [double](Get-ModuleSetting -Unit 'system' -Key 'AutoScanDropGb' -Backend $Backend) } catch { }
    try { $minHours = [int](Get-ModuleSetting -Unit 'system' -Key 'AutoScanMinHours' -Backend $Backend) } catch { }
    if ($dropGb -le 0) { return $null }

    $statePath = Get-VarPath -Backend $Backend -Kind 'cache' -File 'disk-watch.json'
    $lastTicks = 0
    try {
        if (Test-PathSafe $statePath) {
            $j = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
            $lastTicks = [long]$j.lastAt
        }
    } catch { }
    $nowUtc = [datetime]::UtcNow
    if ($lastTicks -and ($nowUtc - [datetime]$lastTicks).TotalHours -lt $minHours) { return $null }

    $fall = Get-DiskFreeFall -Backend $Backend -Hours $minHours
    if ($null -eq $fall -or $fall -lt $dropGb) { return $null }

    # AND NOW, MAY WE? An installation holding the machine, or a game: an analysis walks the whole disk, and that is
    # felt. Reached only when there is something to start, so its cost is paid once a day instead of twice a minute.
    foreach ($held in @(Get-HeldResources -Backend $Backend)) {
        if ("$($held.resource)" -eq 'machine') { return $null }
    }
    if (@(Get-ActiveModes -Backend $Backend).Count) { return $null }

    $fr = [Globalization.CultureInfo]::GetCultureInfo('fr-FR')
    $depth = 3; $top = 10
    try { $depth = [int](Get-ModuleSetting -Unit 'system' -Key 'DiskScanDepth' -Backend $Backend) } catch { }
    try { $top = [int](Get-ModuleSetting -Unit 'system' -Key 'DiskScanTop' -Backend $Backend) } catch { }
    if (-not $depth) { $depth = 3 }
    if (-not $top) { $top = 10 }
    $started = $false
    try {
        $started = [bool](Start-Operation -Module 'storage' -Action 'disk-analyze' -Label 'Analyse automatique du disque' `
                              -Probes @('disk.probe.ps1') -Worker 'disk-scan.worker.ps1' `
                              -ArgsMap @{ root = 'C:\'; depth = $depth; top = $top } -Backend $Backend)
    } catch { }
    # THE DATE IS WRITTEN EVEN IF THE START FAILED: otherwise a refusal would be retried every thirty seconds.
    try { Set-Content -LiteralPath $statePath -Value (@{ lastAt = $nowUtc.Ticks; fall = $fall; started = $started } | ConvertTo-Json -Compress) -Encoding UTF8 } catch { }
    try {
        Write-Log -Backend $Backend -Name 'state' -Level $(if ($started) { 'INFO' } else { 'WARN' }) -Message (
            "chute d'espace : " + $fall.ToString('N1', $fr) + " Go en " + $minHours + " h, seuil " +
            $dropGb.ToString('N1', $fr) + " Go -- analyse " + $(if ($started) { 'lancee' } else { 'non lancee' }))
    } catch { }
    if (-not $started) { return $null }
    return [pscustomobject]@{ FallGb = $fall; At = $nowUtc }
}

<#
    THE VERDICT ON A FACT THAT COMES FROM A LOG (D127) -- written once, for every card that reads one.

    The log says what HAPPENED; a card says what IS. Three things decide, in this order:

      1. THE MEASURE OF THE MOMENT, when the kind can be checked: it confirms, it denies, or nothing can check it.
         What is confirmed weighs whatever its age; what is denied never weighs.
      2. THE AGE, past which the fact is DECLASSED. Declassed does not mean gone (owner, 30/09): the line stays where
         it was, with its state and its figures, and only stops carrying the card's status.
      3. THE RECURRENCE, which is itself a fact of today. "Three times in seven days" is not an accident, and a line
         that says it teaches more than a line that hides it -- so it is said, always, as soon as there is more than
         one.

    Returns Said (what the line reads), Weight ('ok' when it no longer carries the card) and Recurrence.
#>
function Get-JournalFactVerdict {
    param(
        [Parameter(Mandatory)][datetime]$LastAt,
        [int]$Count = 1,
        [int]$WindowDays = 0,
        # 'en cours', 'termine', 'passe' (a past fact by nature) or 'inconnu'.
        [string]$Still = 'inconnu',
        [string]$Level = 'warn',
        [int]$HighlightMinutes = 60
    )
    $minutes = [int][math]::Floor(((Get-Date) - $LastAt).TotalMinutes)
    if ($minutes -lt 0) { $minutes = 0 }
    $recent = ($HighlightMinutes -le 0 -or $minutes -lt $HighlightMinutes)
    $ago = if ($minutes -lt 60) { "il y a $minutes min" }
           elseif ($minutes -lt 2880) { 'il y a ' + [int][math]::Floor($minutes / 60) + ' h' }
           else { 'il y a ' + [int][math]::Floor($minutes / 1440) + ' j' }
    $recurrence = if ($Count -ge 2 -and $WindowDays -gt 0) {
                      "$Count fois en " + $WindowDays + $(if ($WindowDays -gt 1) { ' jours' } else { ' jour' }) + ", la dernière $ago"
                  } elseif ($Count -ge 2) { "$Count fois, la dernière $ago" } else { $ago }
    $said = switch ($Still) {
        'en cours' { 'en cours' }
        'termine'  { "ce n'est plus le cas" }
        'passe'    { 'arrivé' }
        default    { $(if ($recent) { "on ne sait pas si c'est encore le cas" } else { 'arrivé' }) }
    }
    $weight = if ($Still -eq 'en cours') { $Level }
              elseif ($Still -eq 'termine') { 'ok' }
              elseif ($recent) { $Level }
              else { 'ok' }
    return [pscustomobject]@{ Said = $said; Weight = $weight; Recurrence = $recurrence; Recent = $recent; Minutes = $minutes }
}




function Invoke-WatchPass {
    param([string]$Backend = (Get-BackendRoot))
    <#
        SILENT WHILE AN INSTALLATION RUNS -- the target said so, the code did not.

        An update replaces the files under the watch's feet and restarts the server: the
        resident is not armed yet, so the game sentinel reads "inconnu", then "aucun" a
        minute later. Two alerts, on every single deployment, describing nothing but our own
        work -- measured on 03/09 at 09:39 and 09:40. An alert series that fills up with the
        deployments teaches its reader to ignore it.

        The lock already exists and already says it: an installation holds the resource
        'machine'. We ask it, and we say nothing at all -- no reading, no memory write, no
        event. What the pass would have seen is not lost: it is read at the next pass, once
        the machine belongs to us again.
    #>
    foreach ($held in @(Get-HeldResources -Backend $Backend)) {
        if ("$($held.resource)" -eq 'machine') { return $null }
    }
    $memoryPath = Get-WatchMemoryPath -Backend $Backend
    $memory = @{}
    if (Test-PathSafe $memoryPath) {
        try { $j = Get-Content $memoryPath -Raw | ConvertFrom-Json; foreach ($p in $j.PSObject.Properties) { $memory[$p.Name] = $p.Value } } catch { }
    }
    $now = [datetime]::UtcNow
    $events = @()
    $toRecompute = @()
    $changed = $false

    foreach ($w in @(Get-WatchDeclarations -Backend $Backend)) {
        $known = $memory[$w.Key]
        $due = $true
        if ($known -and $known.at) {
            try { $due = ($now - (ConvertTo-UtcDate $known.at)).TotalSeconds -ge $w.Seconds } catch { }
        }
        if (-not $due) { continue }

        $value = $null
        try { $value = "$(& $w.Script 2>$null | Select-Object -Last 1)".Trim() }
        catch {
            # A READING THAT FAILS IS A VALUE LIKE ANY OTHER: "we do not know" is a state,
            # and its appearance deserves an event as much as any other change.
            #
            # BUT THE VALUE STAYS "erreur", WITHOUT THE MESSAGE. A message often carries a
            # delay, a time or an identifier: it changes at every pass, every pass then
            # passes for a change, and a breakdown that lasts writes one history line a
            # minute -- thousands of lines all saying the same thing. The detail goes to the
            # log, where it costs nothing and where it is looked for when needed.
            $value = 'erreur'
            try { Write-Log -Backend $Backend -Name 'state' -Level 'WARN' -NoEcho `
                            -Message ("veille : " + $w.Key + " a echoue -- " + $_.Exception.Message) } catch { }
        }

        $before = $(if ($known) { "$($known.value)" } else { $null })
        $memory[$w.Key] = @{ value = $value; at = $now.ToString('o') }
        $changed = $true
        # A READING THAT CHANGES MAKES A LINE OF HISTORY. The watch's memory keeps only the
        # last state -- it answers "where are we?", never "since when?" nor "how many times
        # tonight?". The history keeps the succession of states AND what each one triggered:
        # it is the trace of the alert.
        # The very first reading is written down too, or the series begins in a void.
        if ($null -eq $before -or $before -ne $value) {
            Write-SentinelSample -Backend $Backend -Key $w.Key -From $before -To $value -Cards @($w.Cards)
        }
        if ($null -ne $before -and $before -ne $value) {
            $events += [pscustomobject]@{ Key = $w.Key; Label = $w.Label; From = $before; To = $value; Cards = @($w.Cards) }
            $toRecompute += @($w.Cards)
        }
    }

    if ($changed) {
        try {
            $tmp = "$memoryPath.tmp"
            ($memory | ConvertTo-Json -Depth 6) | Out-File -FilePath $tmp -Encoding UTF8
            Move-Item -Path $tmp -Destination $memoryPath -Force
        } catch { }
    }

    foreach ($e in $events) {
        Write-Log -Backend $Backend -Name 'state' -NoEcho `
                  -Message ("veille : " + $e.Label + " passe de « " + $e.From + " » a « " + $e.To + " »")
    }

    # THE CARDS NAMED, THROUGH THE EXISTING PATH. We aim at the PROBES of the card's folder:
    # the same resolution a card's button uses.
    <#
        A SENTINEL THAT CHANGED ASKS, IT DOES NOT COMPUTE. Computing here held the watch loop for as long as the card
        took -- thirteen seconds for the deployment one -- while the scheduler, one line below, is made for exactly
        this. The card is marked due and taken at this very pass.
    #>
    $cards = @($toRecompute | Where-Object { $_ } | Select-Object -Unique)
    foreach ($card in $cards) {
        $probes = @()
        foreach ($d in @(Get-RefreshDeclarations -Backend $Backend)) {
            if (@($d.Cards) -contains $card) { $probes += $d.Probe }
        }
        if ($probes.Count) { try { Reset-RefreshDue -Backend $Backend -Probes $probes } catch { } }
        else { try { $null = Get-State -Backend $Backend -ForceModule $card -WaitSeconds 30 } catch { } }
    }
    # AND THE SCHEDULER'S PASS (D124): a change is not the only reason to compute. What must be sampled is sampled
    # because the server watches, not because someone is looking.
    Invoke-WatchTask -Name 'scheduler' -Label (Get-Label 'common.veille-ordonnanceur') -MaxSeconds 10 -Backend $Backend -Body {
        try { $null = Invoke-RefreshPass -Backend $Backend } catch { }
    }
    # AND ITS OWN DOOR: a listener that never came back after a sleep left the panel mute for thirteen hours.
    Invoke-WatchTask -Name 'porte' -Label (Get-Label 'common.veille-porte') -MaxSeconds 10 -Backend $Backend -Body {
        try { $null = Invoke-ServerDoorWatch -Backend $Backend } catch { }
    }
    # AND THE DISK, when it empties faster than anyone would notice.
    Invoke-WatchTask -Name 'disk' -Label (Get-Label 'common.veille-disque') -MaxSeconds 5 -Backend $Backend -Body {
        try { $null = Invoke-DiskWatch -Backend $Backend } catch { }
    }
    # AND WHAT WSL HOLDS INSIDE, which only a session can see.
    Invoke-WatchTask -Name 'wsl' -Label (Get-Label 'common.veille-wsl') -MaxSeconds 25 -Backend $Backend -Body {
        try { $null = Update-WslUsage -Backend $Backend } catch { }
    }
    # AND WHICH PACKAGE MANAGERS EACH ACCOUNT HAS, for the same reason: one installed in a profile is invisible from
    # the service account, and winget was missing from the panel until 05/10 for exactly that.
    Invoke-WatchTask -Name 'packages' -Label (Get-Label 'common.veille-paquets') -MaxSeconds 65 -Backend $Backend -Body {
        try { $null = Update-PkgInventory -Backend $Backend } catch { }
    }
    # AND THE EPHEMERAL PORTS, read every pass, written only when they fill or right after Windows complains.
    Invoke-WatchTask -Name 'ports' -Label (Get-Label 'common.veille-ports') -MaxSeconds 5 -Backend $Backend -Body {
        try { $null = Invoke-PortWatch -Backend $Backend } catch { }
    }
    # AND WHO HOLDS THEM, which only the slow reading can say. It runs AFTER the pass above, so that a complaint
    # seen there is served here, in the same round. Its ceiling is fifteen seconds for a reading measured at 7,6:
    # that reading grows with the leak, and if it ever overruns, that is worth an error line of its own.
    Invoke-WatchTask -Name 'port-holdings' -Label (Get-Label 'common.veille-ports-tenus') -MaxSeconds 15 -Backend $Backend -Body {
        try { $null = Update-PortHoldings -Backend $Backend } catch { }
    }
    return $events
}

