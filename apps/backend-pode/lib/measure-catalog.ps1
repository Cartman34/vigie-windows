# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: format, games
<#
    Intent: THE CATALOGUE OF MEASUREMENTS -- one value, one definition (D15). For each of them: the source probe,
    its nature, its unit, the minimum interval and the extractor that reads the value from the modules the probe
    returned. A piece of its own, because of WHERE it has to be readable: `measures` samples it after every
    recomputation and `series` reads each measurement's cadence, and a caller that loads only the pieces it uses
    (pieces.ps1) must get it with them. It lived in `common.ps1`, which such a caller never loads: the history
    then stopped being written, in silence, since sampling is best effort by design (seen on 15/11, while
    narrowing the worker of a scheduled computation).
    Usage: dot-sourced by common.ps1 or through pieces.ps1, never run on its own. The EXTRACTORS are what makes
    this a subject and not a table: they call the game session, so nothing below `games` may depend on this piece.
    `series` reads the variable without calling into here, which is why it stays where it is.
#>

# --- The history of measurements (series) -------------------------------------
# Values already computed by the probes are noted IN PASSING: the only hook is a probe's
# successful recomputation inside Get-State -- no probe writes by itself, and the history has
# no cadence of its own. Storage: one JSONL file per measurement in var/history/ (distinct
# from var/cache/: a lost history does not recompute itself). Best effort: a write error is
# logged and never makes a recomputation fail.
#
# THE catalogue of measurements (D15: one value, one definition). For each of them: the
# source probe, its nature (gauge/event), its unit, the default minimum interval (which the
# configuration can override, see Get-HistoryConfig) and the extractor, which reads the value
# from the MODULES THE PROBE RETURNED -- never by running anything again.
# The extractor returns $null (nothing to note) or @{ v = <value>; key = <optional token> }.
# `key` serves measurements tied to an external one: a point is written only when it changes.
# For instance net.latency only has a NEW value when `measAt` moves, whatever the number of
# recomputations of the probe between two throughput or latency measurements.
$script:MeasureCatalog = @{
    <#
        VIGIE MEASURES HERSELF.

        On 16/10 the owner asked whether 325 Mo for the server app was a lot, and whether it GROWS. Nothing could
        answer: the catalogue held the machine's processor, memory, commit, latency, free space and the game's
        graphics card -- nothing about Vigie. A reading taken in a message answers for one instant and dies with
        the message; a series answers for good, and survives a restart.

        The card already measures it (`vigie-self`, field `memory`, the sum over every process of Vigie). All that
        was missing was to keep it. Tolerance of twenty megabytes: below that, the figure has not moved for anyone
        reading it, and the history does not swell for nothing.

        It depends on the `debug` module being enabled, since that is the card which measures. Disabled, the series
        simply has no points -- which is honest, and visible.
    #>
    'vigie.memory' = @{
        Probe = 'self.probe.ps1'; Kind = 'gauge'; Unit = 'Mo'; IntervalMinutes = 10; Tolerance = 20
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'vigie-self' } | Select-Object -First 1
            if (-not $m) { return $null }
            $f = @($m.fields) | Where-Object { "$($_.key)" -eq 'memory' } | Select-Object -First 1
            if ($null -eq $f -or $null -eq $f.value) { return $null }
            $v = 0.0
            if (-not [double]::TryParse("$($f.value)", [Globalization.NumberStyles]::Float,
                    [Globalization.CultureInfo]::InvariantCulture, [ref]$v)) { return $null }
            return @{ v = $v }
        }
    }
    'disk.free' = @{
        # Tolerance: one gigabyte. Below that, free space has not moved for whoever reads it.
        Probe = 'disk.probe.ps1'; Kind = 'gauge'; Unit = 'Go'; IntervalMinutes = 30; Tolerance = 1
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'storage' } | Select-Object -First 1
            if (-not $m) { return $null }
            $f = @($m.fields) | Where-Object { "$($_.key)" -eq 'free' } | Select-Object -First 1
            if ($null -eq $f -or $null -eq $f.value) { return $null }
            $v = 0.0
            if (-not [double]::TryParse("$($f.value)", [Globalization.NumberStyles]::Float,
                    [Globalization.CultureInfo]::InvariantCulture, [ref]$v)) { return $null }
            return @{ v = $v }
        }
    }
    # A game session (the gaming module): noted ONLY while a game runs -- the very presence of
    # the points tells the session (start, end, intensity). The game's name travels with each
    # point (field n), to answer "why was it slow last night?" without displaying anything
    # (Q2: recording only).
    'game.gpu' = @{
        # Tolerance: five points. A GPU swinging between 22 and 25 % tells nothing -- that is
        # the noise of an instantaneous measurement, not a variation of the game.
        Probe = 'gaming.probe.ps1'; Kind = 'gauge'; Unit = '%'; IntervalMinutes = 1; Tolerance = 5
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'gaming' } | Select-Object -First 1
            if (-not $m) { return $null }
            $g = @($m.fields) | Where-Object { "$($_.key)" -eq 'game' } | Select-Object -First 1
            $r = @($m.fields) | Where-Object { "$($_.key)" -eq 'game-res' } | Select-Object -First 1
            if (-not $g -or "$($g.value)" -eq 'aucun' -or -not $r) { return $null }
            if ("$($r.value)" -notmatch 'GPU\s+([0-9]+(?:[.,][0-9]+)?)\s*%') { return $null }
            return @{ v = [double](($Matches[1]) -replace ',', '.'); n = "$($g.value)" }
        }
    }
    'game.vram' = @{
        # Tolerance: two hundred megabytes, the precision of what is displayed.
        Probe = 'gaming.probe.ps1'; Kind = 'gauge'; Unit = 'Go'; IntervalMinutes = 1; Tolerance = 0.2
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'gaming' } | Select-Object -First 1
            if (-not $m) { return $null }
            $g = @($m.fields) | Where-Object { "$($_.key)" -eq 'game' } | Select-Object -First 1
            $r = @($m.fields) | Where-Object { "$($_.key)" -eq 'game-res' } | Select-Object -First 1
            if (-not $g -or "$($g.value)" -eq 'aucun' -or -not $r) { return $null }
            if ("$($r.value)" -notmatch 'VRAM\s+([0-9]+(?:[.,][0-9]+)?)\s*Go') { return $null }
            return @{ v = [double](($Matches[1]) -replace ',', '.'); n = "$($g.value)" }
        }
    }
    'game.hogs' = @{
        Probe = 'gaming.probe.ps1'; Kind = 'gauge'; Unit = 'applis'; IntervalMinutes = 1
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'gaming' } | Select-Object -First 1
            if (-not $m) { return $null }
            $g = @($m.fields) | Where-Object { "$($_.key)" -eq 'game' } | Select-Object -First 1
            $h = @($m.fields) | Where-Object { "$($_.key)" -eq 'hogs' } | Select-Object -First 1
            if (-not $g -or "$($g.value)" -eq 'aucun' -or -not $h) { return $null }
            # THE VALUE NAMES, IT NO LONGER COUNTS: it reads "Chrome and 2 more" in French since 06/09, while the extractor
            # looked for a leading number -- so the history of 28/09 read zero greedy application for a whole
            # session. The count is read from the sentence, and the NAMES travel with the point.
            $text = "$($h.value)"
            $n = 0
            if ($text -match '^([0-9]+)') { $n = [int]$Matches[1] }
            elseif ($text -match '^Aucune') { $n = 0 }
            elseif ($text -match 'et\s+([0-9]+)\s+autres') { $n = [int]$Matches[1] + 1 }
            elseif ($text -match '\set\s') { $n = 2 }
            elseif ($text.Trim()) { $n = 1 }
            return @{ v = [double]$n; n = $(if ($n) { $text } else { "$($g.value)" }) }
        }
    }
    <#
        WHAT THE COMPUTER WAS DOING, NOT ONLY THE GAME.

        On 28/09 a game stuttered for 77 minutes and nothing could say why: the game's GPU and VRAM were recorded,
        the processor, the memory in use and the committed memory were not. These three follow the Resources card,
        at all times -- they serve any enquiry, not only games -- and every point carries THE NAME OF THE GAME
        running when there is one: the series is then read session by session.
    #>
    'perf.cpu' = @{
        # One point every five minutes at rest, every minute while a game runs: these series serve an enquiry,
        # and nobody needs the processor load of every second (owner, 28/09).
        Probe = 'perf.probe.ps1'; IntervalMinutesInGame = 1; Kind = 'gauge'; Unit = '%'; IntervalMinutes = 5; Tolerance = 10
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'perf' } | Select-Object -First 1
            if (-not $m) { return $null }
            $f = @($m.fields) | Where-Object { "$($_.key)" -eq 'cpu' } | Select-Object -First 1
            if (-not $f -or $null -eq $f.value) { return $null }
            $point = @{ v = [double]$f.value }
            $game = Get-GameModeName
            if ($game) { $point.n = $game }
            return $point
        }
    }
    'perf.ram' = @{
        # One point every five minutes at rest, every minute while a game runs: these series serve an enquiry,
        # and nobody needs the processor load of every second (owner, 28/09).
        Probe = 'perf.probe.ps1'; IntervalMinutesInGame = 1; Kind = 'gauge'; Unit = '%'; IntervalMinutes = 5; Tolerance = 2
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'perf' } | Select-Object -First 1
            if (-not $m) { return $null }
            $f = @($m.fields) | Where-Object { "$($_.key)" -eq 'ramUsed' } | Select-Object -First 1
            if (-not $f) { return $null }
            if ("$($f.value)" -notmatch '\(([0-9]+)\s*%\)') { return $null }
            $point = @{ v = [double]$Matches[1] }
            $game = Get-GameModeName
            if ($game) { $point.n = $game }
            return $point
        }
    }
    'perf.commit' = @{
        # One point every five minutes at rest, every minute while a game runs: these series serve an enquiry,
        # and nobody needs the processor load of every second (owner, 28/09).
        Probe = 'perf.probe.ps1'; IntervalMinutesInGame = 1; Kind = 'gauge'; Unit = 'Go'; IntervalMinutes = 5; Tolerance = 1
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'perf' } | Select-Object -First 1
            if (-not $m) { return $null }
            $f = @($m.fields) | Where-Object { "$($_.key)" -eq 'commit' } | Select-Object -First 1
            if (-not $f) { return $null }
            if ("$($f.value)" -notmatch '^([0-9]+(?:[.,][0-9]+)?)\s*Go') { return $null }
            $point = @{ v = [double](($Matches[1]) -replace ',', '.') }
            $game = Get-GameModeName
            if ($game) { $point.n = $game }
            return $point
        }
    }
    'net.latency' = @{
        # Tolerance: five milliseconds. Below that, it is the normal variation of a ping.
        Probe = 'net.probe.ps1'; Kind = 'gauge'; Unit = 'ms'; IntervalMinutes = 0; Tolerance = 5
        Extract = {
            param($Modules)
            $m = @($Modules) | Where-Object { "$($_.id)" -eq 'net' } | Select-Object -First 1
            if (-not $m) { return $null }
            $lat = @($m.fields) | Where-Object { "$($_.key)" -eq 'latency' } | Select-Object -First 1
            $mea = @($m.fields) | Where-Object { "$($_.key)" -eq 'measAt' }  | Select-Object -First 1
            # No date field means latency never measured: nothing to note.
            if (-not $lat -or -not $mea -or $null -eq $mea.value) { return $null }
            # The displayed value is text ("23 ms"): the number is extracted from it.
            if ("$($lat.value)" -notmatch '^\s*([0-9]+(?:[.,][0-9]+)?)\s*ms') { return $null }
            $v = [double](($Matches[1]) -replace ',', '.')
            # The key is the measurement's date, NORMALISED: ConvertFrom-Json returns
            # sometimes a string, sometimes a [datetime] (D44) -- comparing the raw forms
            # would write a point at every recomputation.
            $key = $null
            try { $key = (ConvertTo-UtcDate $mea.value).ToString('o') } catch { return $null }
            return @{ v = $v; key = $key }
        }
    }
}

<#
    THE CATALOGUE, ASKED FOR RATHER THAN REACHED INTO.

    `measures` asks for it here, so the dependency is a CALL and `@uses:` can carry it -- which is what makes
    pieces.ps1 pull this piece in for a caller that loads only what it uses. A variable read across pieces
    declares nothing and would have left the catalogue behind, in silence.

    `series` reads the variable instead, and deliberately: it only needs each measurement's cadence, and it sits
    BELOW `games`, which the extractors above call. Asking from there would close a circuit games -> series ->
    games, which check-layers refuses -- rightly.
#>
function Get-MeasureCatalog { return $script:MeasureCatalog }
