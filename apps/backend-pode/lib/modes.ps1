# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: native, paths, probe-file, store, var, watch-engine
<#
    Intent: WHICH MODES ARE ACTIVE RIGHT NOW, and what the pass left behind for whoever only displays them. A mode
    is a PACE, never a verdict (D124): it says how often a computation is worth taking, and several can hold at
    once -- in a game, on a quiet machine, with nobody looking.
    Usage: dot-sourced by common.ps1, never run on its own. Carved out of scheduler.ps1 on 26/11, which had passed
    its ceiling: the modes are a subject of their own, and the pass is another.
#>

$script:ModeOffValues = @('', 'non', 'no', 'aucun', 'inconnu', 'erreur', '0', 'false')

function Get-ModeDeclarations {
    param([string]$Backend = (Get-BackendRoot))
    $out = @()
    foreach ($d in @(Get-UnitDeclarations -Section 'Modes' -Backend $Backend)) {
        $key = "$($d.Entry.Key)"
        if (-not $key) { continue }
        $script = $null
        if ($d.Entry.Script) {
            $script = Join-Path $d.Dir "$($d.Entry.Script)"
            if (-not (Test-PathSafe $script)) { continue }
        }
        $off = @($script:ModeOffValues)
        if ($d.Entry.Off) { $off = @(@($d.Entry.Off) | ForEach-Object { "$_".ToLowerInvariant() }) + @('') }
        $out += [pscustomobject]@{
            Unit     = $d.Unit
            Key      = $key
            Label    = $(if ($d.Entry.Label) { "$($d.Entry.Label)" } else { $key })
            Sentinel = $(if ($d.Entry.Sentinel) { "$($d.Entry.Sentinel)" } else { $null })
            Script   = $script
            Off      = $off
        }
    }
    return $out
}

<#
    WHICH MODES ARE ACTIVE -- ASKED ONCE A ROUND, NOT ONCE PER CALLER.

    Four places ask: the scheduler's pass, its rows, the shape of a card, and the disk watch. Each one paid for
    the whole answer, and the answer costs what its scripts cost: 982 to 2 643 ms on the server on 26/11, read
    through diag-measure, which made it the heaviest stage of the pass once the locks were repaired. Decomposed
    the same day: declarations 45 ms, `calm` 341..482 (of which 250 are its processor sample, and that sample is
    the measurement -- it is not waste), `absent` 167..178, `game` 0..15.

    KEPT FOR TWO SECONDS, for the same reason and with the same guarantee as the machine's process list: the
    fastest consumer of a mode is a round of the watch, which comes every thirty seconds, and a `$script:` memory
    that does not hold (the scope rule of 15/11) simply means paying again -- slower, never wrong. A mode is a
    pace, never a verdict, which is what makes a memory acceptable here.
#>
function Get-ActiveModes {
    param([string]$Backend = (Get-BackendRoot), [switch]$Fresh)
    $nowMs = (Get-ActiveMilliseconds)
    if (-not $Fresh -and $null -ne $script:ActiveModes -and ($nowMs - [double]$script:ActiveModesAt) -lt 2000) {
        return $script:ActiveModes
    }
    $active = @()
    $memory = $null
    # EACH SCRIPT IS RUN ONCE A ROUND, NOT ONCE PER MODE IT ANSWERS FOR. What a mode costs is not its reading but
    # its loading: run by `& file.ps1` it gets its own scope, so its pieces are read again at every call -- 56 to
    # 170 ms measured on 01/12 for the fourteen files the `system` modes pull in, and two modes declaring the same
    # script paid it twice. Asked by the owner on 01/12: one single script to settle the activity is the logical
    # thing.
    $given = @{}
    foreach ($m in @(Get-ModeDeclarations -Backend $Backend)) {
        $value = $null
        if ($m.Sentinel) {
            if ($null -eq $memory) {
                $memory = @{}
                try {
                    $path = Get-WatchMemoryPath -Backend $Backend
                    if (Test-PathSafe $path) {
                        $j = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
                        foreach ($pr in $j.PSObject.Properties) { $memory[$pr.Name] = "$($pr.Value.value)" }
                    }
                } catch { }
            }
            $value = "$($memory[$m.Sentinel])"
        } elseif ($m.Script) {
            if (-not $given.ContainsKey($m.Script)) {
                $answer = $null
                try { $answer = & $m.Script 2>$null | Select-Object -Last 1 } catch { }
                $given[$m.Script] = $answer
            }
            $answer = $given[$m.Script]
            # A TABLE ANSWERS FOR SEVERAL KEYS, a line for one -- and a one-mode script keeps the simpler form.
            if ($answer -is [System.Collections.IDictionary]) { $value = "$($answer[$m.Key])" }
            else { $value = "$answer".Trim() }
        }
        if ($m.Off -notcontains "$value".Trim().ToLowerInvariant()) { $active += $m.Key }
    }
    $script:ActiveModes = $active
    $script:ActiveModesAt = $nowMs
    return $active
}

<#
    WHAT THE LAST PASS FOUND ACTIVE, FOR WHOEVER ONLY DISPLAYS IT.

    A card must never pay for a reading the watch has already taken -- the owner's rule of 25/11. The self-watch
    card says "every 300 s" beside each computation, and to do that Get-RefreshRows asked which modes are active:
    in the card's own worker that answer is cold, and it cost 911 ms of the 4 368 the whole card took, measured on
    26/11. The pass writes what it found; a card reads it.

    AND IT IS NOT A CACHE OF THE VERDICT. Nothing decides on this file: the pass itself always asks for the real
    thing. Past five minutes it is ignored and the reader asks -- a server that has stopped must not make a card
    show a pace that is no longer anybody's.
#>
function Get-RecordedModesPath {
    param([string]$Backend = (Get-BackendRoot))
    Get-VarPath -Backend $Backend -Kind 'cache' -File 'modes.json'
}

function Set-RecordedModes {
    param([string]$Backend = (Get-BackendRoot), [string[]]$Modes = @())
    try {
        $null = Update-StateJson -Path (Get-RecordedModesPath -Backend $Backend) `
                -Set @{ modes = @($Modes); at = ([datetime]::UtcNow).Ticks }
    } catch { }
}

function Get-RecordedModes {
    param([string]$Backend = (Get-BackendRoot), [int]$MaxMinutes = 5)
    $path = Get-RecordedModesPath -Backend $Backend
    if (-not (Test-PathSafe $path)) { return $null }
    try {
        $j = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $j -or -not $j.at) { return $null }
        if (([datetime]::UtcNow - [datetime]([long]$j.at)).TotalMinutes -ge $MaxMinutes) { return $null }
        return @(@($j.modes) | Where-Object { $_ } | ForEach-Object { "$_" })
    } catch { return $null }
}
