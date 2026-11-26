# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: format, paths, settings, var
<#
    Intent: WHAT A PROBE FILE DECLARES, read without running it: whether it keeps one result per account, the key its result is filed under, the stamp of its newest result, and the delay that applies to it right now. Questions only -- erasing a result or recording a run is probes.ps1.
    Usage: dot-sourced by common.ps1, never run on its own.
#>

<#
    THE MODULE MANIFESTS, IMPORTED ONCE AND KEPT WHILE THEY DO NOT MOVE.

    Import-PowerShellDataFile over the eight module.psd1 came to 227..289 ms on the server, read through
    diag-measure on 26/11 -- and four readings ask for a section of them at every pass: which modes are active,
    what the scheduler must compute, what the watch must sample, and the rows of the self-watch card. In a probe's
    worker, cold, the same import was 857 ms of that probe's 4 368.

    THE IMPRINT IS WHAT MAKES THE MEMORY SAFE, not a delay. A manifest moves at a deployment, and a deployment
    replaces the server -- but an imprint costs eight file dates and cannot be stale, where a delay can. The two
    files that switch a module off are in it too: a module turned off must disappear from the next reading.
#>
function Get-UnitManifestStamp {
    param([Parameter(Mandatory)][string[]]$Files)
    $marks = @()
    foreach ($f in $Files) {
        $ticks = 0
        try { if ([IO.File]::Exists($f)) { $ticks = ([IO.File]::GetLastWriteTimeUtc($f)).Ticks } } catch { }
        $marks += ($f + '=' + $ticks)
    }
    return ($marks -join ';')
}

function Get-UnitManifests {
    param([string]$Backend = (Get-BackendRoot))
    $probesDir = Join-Path $Backend 'probes'
    if (-not (Test-PathSafe $probesDir)) { return @() }
    $dirs = @(Get-ChildItem -LiteralPath $probesDir -Directory -ErrorAction SilentlyContinue)
    $files = @($dirs | ForEach-Object { Join-Path $_.FullName 'module.psd1' })
    $files += @((Get-UnitsLocalPath), (Get-MachineConfigPath -File 'modules.local.psd1'))
    $stamp = Get-UnitManifestStamp -Files $files
    if ($null -ne $script:UnitManifests -and "$script:UnitManifestsStamp" -eq $stamp) { return $script:UnitManifests }
    $off = @(Get-InactiveUnits -Backend $Backend)
    $out = @()
    foreach ($dir in $dirs) {
        if ($off -contains $dir.Name) { continue }
        $decl = $null
        try { $decl = Import-PowerShellDataFile -Path (Join-Path $dir.FullName 'module.psd1') } catch { }
        if (-not $decl) { continue }
        $out += [pscustomobject]@{ Unit = $dir.Name; Dir = $dir.FullName; Declaration = $decl }
    }
    $script:UnitManifests = $out
    $script:UnitManifestsStamp = $stamp
    return $out
}

<#
    ONE DISCOVERY FOR EVERY DECLARATION. Sentinels, modes and computations are all sections of the same module.psd1,
    read the same way, with inactive modules left out the same way. Written three times, it would drift three ways.
#>
function Get-UnitDeclarations {
    param([Parameter(Mandatory)][string]$Section, [string]$Backend = (Get-BackendRoot))
    $out = @()
    foreach ($m in @(Get-UnitManifests -Backend $Backend)) {
        if (-not $m.Declaration[$Section]) { continue }
        foreach ($entry in @($m.Declaration[$Section])) {
            if (-not $entry) { continue }
            $out += [pscustomobject]@{ Unit = $m.Unit; Dir = $m.Dir; Entry = $entry }
        }
    }
    return $out
}

<#
    THE MODES. Today "in a game" and "not in a game"; tomorrow whatever a module declares -- nothing here knows about
    games. Several modes can be active at once.

    A mode reads a SENTINEL by default, and that is the DRY answer: the watch loop already reads them, their last value
    is already in memory, and a mode then costs nothing at all. A module needing its own reading declares Script
    instead, and gets a <key>.mode.ps1 read like a sentinel.
#>

<#
    IS A CARD THE SAME FOR EVERYONE?

    Most are: disk space, updates and the firewall do not depend on who is looking. But the
    accounts card marks one name as being the reader's own -- and that rendering goes into
    state-cache.json, which is SHARED. So the first person to open Vigie left that mark
    there, and it was served to everyone else.

    A probe declares it in its module.psd1:  PerAccount = $true.

    Declaring beats guessing: one cannot read inside a rendering to tell whether it depends on
    the person, and assuming it for all of them would cost one recomputation per account for
    nothing. check-probes verifies that the ones speaking of the requester have declared it.
#>
$script:ProbePerAccount = @{}
function Test-ProbeIsPerAccount {
    param([Parameter(Mandatory)][string]$ProbeFile)
    $folder = Split-Path $ProbeFile -Parent
    if ($script:ProbePerAccount.ContainsKey($folder)) { return $script:ProbePerAccount[$folder] }
    $answer = $false
    try {
        $decl = Join-Path $folder 'module.psd1'
        if (Test-Path -LiteralPath $decl) {
            $d = Import-PowerShellDataFile -LiteralPath $decl -ErrorAction Stop
            $answer = [bool]$d.PerAccount
        }
    } catch { }
    $script:ProbePerAccount[$folder] = $answer
    return $answer
}

<#
    THE CACHE KEY: the probe's name, and the account when the rendering depends on it.

    "accounts.probe.ps1@Famille" and "accounts.probe.ps1@fhaza" live side by side in the same
    file without treading on each other. With no requester identified the key is "@?": an
    anonymous session has an entry of its own, where nobody is the reader.
#>
function Get-ProbeCacheKey {
    param([Parameter(Mandatory)][string]$ProbeFile, [string]$Account)
    $leaf = Split-Path $ProbeFile -Leaf
    if (-not (Test-ProbeIsPerAccount -ProbeFile $ProbeFile)) { return $leaf }
    return ($leaf + '@' + $(if ($Account) { $Account } else { '?' }))
}

<#
    WHEN WAS THIS COMPUTATION'S RESULT LAST WRITTEN? The scheduler needs it to tell a computation that FAILED from one
    that merely returned a card in error: a card saying "no internet" is a result, an exception is not. Get-State
    swallows a probe's error to keep serving the others, so the proof of a failure is that the cache did not move.
#>
function Get-ProbeCacheStamp {
    # ACCOUNT: the entry of THAT account alone. The scheduler now computes per account for a per-account probe, so
    # the proof that ITS computation wrote something is its own entry, not the newest of all.
    param([string]$Backend = (Get-BackendRoot), [Parameter(Mandatory)][string]$Probe, [string]$Account)
    try {
        $path = Get-VarPath -Backend $Backend -Kind 'cache' -File 'state-cache.json'
        if (-not (Test-PathSafe $path)) { return '' }
        <#
            THE MOST RECENT OF THE MATCHING ENTRIES, never the first one met.

            A probe whose rendering depends on who looks has ONE entry PER ACCOUNT (D109): accounts.probe.ps1@fhaza,
            accounts.probe.ps1@Famille. The scheduler computes with no requester, so it writes its own entry -- and
            this function was answering with whichever entry came first in the file. It was therefore comparing the
            stamp of SOMEONE ELSE'S entry before and after, saw it unchanged, and the worker concluded "the
            computation wrote nothing". Measured on 30/09: the accounts card had failed eight times in a row that
            way, while its computation was working perfectly.

            The proof that a computation wrote something is that the NEWEST stamp moved, whoever it belongs to.
        #>
        $j = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
        $newest = $null
        $newestAt = $null
        foreach ($pr in $j.PSObject.Properties) {
            $name = "$($pr.Name)"
            if ($Account) {
                if ($name -ne ($Probe + '@' + $Account)) { continue }
            } elseif (-not ($name -eq $Probe -or $name.StartsWith($Probe + '@'))) { continue }
            $raw = "$($pr.Value.at)"
            if (-not $raw) { continue }
            $when = $null
            try { $when = ConvertTo-UtcDate $raw } catch { }
            if (-not $when) { if (-not $newest) { $newest = $raw }; continue }
            if (-not $newestAt -or $when -gt $newestAt) { $newestAt = $when; $newest = $raw }
        }
        if ($newest) { return $newest }
    } catch { }
    return ''
}

# --- Aggregating the probes (logged) ----------------------------------------
# How long a probe's cache stays valid, in seconds: short for what moves fast, long for what
# is stable.
# THE GAME MODE: WHILE A GAME RUNS, VIGIE STEPS BACK.
#
# Measured on 28/09, an ACOdyssey session of 77 minutes: 383 card recomputations, 1582 s of processing, 34 % of one
# core without pause -- 400 s for the packages card alone (winget, choco, pip), 301 s for the gaming card, 213 s for
# the network. The game stuttered, and Vigie had its share in it. Every request from the interface hands one stale
# probe to a background task; with caches of five seconds, everything is always stale.
#
# During a game, the cards that speak of the game keep their pace; the others go to a quarter of an hour at least,
# and the heavy ones to an hour. An explicit request (the card's refresh button) always goes through: the game mode
# slows the background down, it forbids nothing.
# THE CARDS THAT STILL WATCH THE GAME, each with the pace it keeps while playing. They are the only ones left
# quick, so they would otherwise run far more often than before -- the opposite of the aim: the gaming card costs
# 5.5 s per recomputation (244 times on 28/09, 22 minutes of processor for the day alone).
$script:GameModeUseful = @{ 'gaming.probe.ps1' = 30; 'perf.probe.ps1' = 20; 'self.probe.ps1' = 120; 'vigie.probe.ps1' = 300 }

$script:GameModeHeavy  = @('packages.probe.ps1', 'deployment.probe.ps1', 'lock.probe.ps1', 'pending.probe.ps1',
                           'accounts.probe.ps1', 'history.probe.ps1', 'wsl.probe.ps1', 'os.probe.ps1')

<#
    WHAT A CARD COSTS DECIDES HOW LONG IT KEEPS.

    Every request from the interface hands ONE stale probe to a background task. With a cache of five seconds, a
    card is stale at almost every request, and the cheapness of the reading stops mattering: measured over the day
    of 28/09, the packages card was recomputed 305 times for 1128 s of processing (3.7 s each, winget, choco, pip)
    and the network card 171 times for 713 s. Nobody asked for winget five times a minute.

    The durations below therefore follow the COST, not the wish: a card that takes seconds keeps for minutes. What
    keeps the cards honest is elsewhere and untouched -- an action invalidates the cards it changes, the refresh
    button forces a recomputation, and a sentinel recalculates its cards the moment its value moves (connection,
    power, game). The storage card is the exception: while an analysis runs, it carries its progress, and a
    progress shown once a minute is not a progress.
#>
$script:ProbeTtls = @{
    # 15, not 8: the card costs 1.1 s per recomputation, and nobody reads the processor load eight times a minute.
    'perf.probe.ps1'    = 15
    # 60, not 15: the probe takes 4.2 s (connection test with timeouts), and the 'internet' sentinel recalculates
    # this card the moment the connection moves.
    'net.probe.ps1'     = 60
    # 60, not 600: the card carries the memory of the virtual machine, which moves by gigabytes; the probe costs 0.1 s.
    'wsl.probe.ps1'     = 60
    # 60 at rest, 5 while a space analysis runs (Get-ProbeTtlNow): the card carries its progress (D60), and a
    # progress refreshed once a minute is not a progress.
    'disk.probe.ps1'    = 60
    # 300, not 5: winget, choco and pip are questioned each time, 3.7 s per pass. An upgrade invalidates this card
    # itself (result.invalidate), so nothing waits five minutes to be seen.
    'packages.probe.ps1' = 300
    # 60: the 'power' sentinel already recalculates this card whenever the current changes direction.
    'power.probe.ps1'   = 60
    'history.probe.ps1' = 120
    'firewall.probe.ps1'= 120
    'defender.probe.ps1'= 300
    'vbs.probe.ps1'     = 300
    'lock.probe.ps1'    = 600
    'pending.probe.ps1' = 900
    # ACCOUNTS CHANGE RARELY: creating a Windows account does not happen within the day. One
    # hour, and the refresh button of that card for whoever has just created one.
    'accounts.probe.ps1' = 3600
    # THE DEPLOYMENT, on the other hand, MUST SEE A COMMIT ARRIVE -- and it is deferrable, so
    # this short delay costs the request nothing: it leaves with the value already known.
    'deployment.probe.ps1' = 60
    'os.probe.ps1'      = 3600
    # THE SYSTEM LOG: read in 0.08 s, and a serious error must show within the minute.
    'events.probe.ps1'  = 60
    # VIGIE'S OWN PROCESSES: a runaway must show within the minute, and the reading costs a few milliseconds.
    'self.probe.ps1'    = 30
    # 30, not 10: 5.5 s per recomputation on 28/09 -- the most expensive card of all, and the one a game keeps quick.
    'gaming.probe.ps1'  = 30
}

$script:GameModeFloor  = 900      # the other cards: a quarter of an hour at least
$script:GameModeHeavyTtl = 3600   # the heavy ones: one hour

# A probe's cache duration at this instant, game mode included. With no game running, it is the table below.
# -Base gives the duration OUTSIDE any game: comparing the two says whether a card is held back, and the card then
# says so itself rather than leaving the reader with a figure quietly twenty minutes old (28/09).
function Get-ProbeTtlNow {
    param([Parameter(Mandatory)][string]$Name, [int]$Default = 30, [string]$Backend = (Get-BackendRoot), [switch]$InGame, [switch]$Base)
    if ($Base) { return $(if ($script:ProbeTtls.ContainsKey($Name)) { [int]$script:ProbeTtls[$Name] } else { $Default }) }
    $ttl = $(if ($script:ProbeTtls.ContainsKey($Name)) { [int]$script:ProbeTtls[$Name] } else { $Default })
    # THE STORAGE CARD FOLLOWS ITS ANALYSIS: while the scan writes its progress, the card must show it moving.
    if ($Name -eq 'disk.probe.ps1') {
        try {
            $scanFile = Get-VarPath -Backend $Backend -Kind 'cache' -File 'diskscan.json'
            if ((Test-PathSafe $scanFile) -and (([datetime]::UtcNow - (Get-Item -LiteralPath $scanFile).LastWriteTimeUtc).TotalMinutes -lt 2)) { return 5 }
        } catch { }
    }
    if (-not $InGame) { return $ttl }
    if ($script:GameModeUseful.ContainsKey($Name)) { return [Math]::Max($ttl, [int]$script:GameModeUseful[$Name]) }
    if ($script:GameModeHeavy -contains $Name) { return [Math]::Max($ttl, $script:GameModeHeavyTtl) }
    return [Math]::Max($ttl * 20, $script:GameModeFloor)
}
