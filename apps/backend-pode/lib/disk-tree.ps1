# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: format, paths, settings, store, var
<#
    Intent: WALKING THE DISK ONE LEVEL AT A TIME (D60). The interface never receives a whole tree -- it asks for
    one level and asks again when the user unfolds -- because a complete tree is a JSON that grows without limit
    and a card carrying what nobody will look at. Two sources, in order: the cache of the last analysis, then a
    partial walk on demand, which is remembered so that unfolding the same folder twice does not walk it twice.
    Usage: dot-sourced by common.ps1, never run on its own. The subject is the TREE: what a disk is worth over
    time -- its free fall, its watch -- belongs to the surveillance, not here (S28).
#>

# --- THE DISK TREE, LEVEL BY LEVEL (D60, revised on 26/08) --------------------
# The interface NEVER receives the whole tree: it asks for ONE level, and asks again when the
# user unfolds. The owner's requirement -- a complete tree is a JSON that grows without
# limit, and a card carrying what nobody will look at.
#
# Two sources, in this order:
#   1. the CACHE of the last analysis (var/cache/diskscan.json): already computed, free;
#   2. a PARTIAL COMPUTATION on demand, when the level asked for lies beyond what the
#      analysis kept. Only the sub-tree asked for is then walked.
# What is computed on demand is remembered (diskscan-levels.json): unfolding the same folder
# twice does not walk it twice.
$script:SEP = [string][char]92

# The weighing of one folder used to live here, as Measure-FolderQuick, called once per child with its own
# eight-second ceiling. It now runs inside the parallel block below, which cannot see a function of this file:
# a `-Parallel` scriptblock gets a runspace of its own. Its body is plain .NET and needed nothing else.

<#
    WHAT NO LONGER EXISTS IS NEVER SHOWN.

    Both roads out of this piece answer from something written earlier -- the analysis, or the memory of a level
    walked on demand -- and neither looked at the disk again. A folder deleted since was displayed as if it were
    there, with its size, and unfolding it answered "Dossier introuvable". The owner lived it on 01/12, hunting
    twenty gigabytes: deleted folders were still on display.

    It is checked HERE rather than at each caller, because every road passes through it, and it costs one
    existence test per line displayed -- ten by default (DiskScanTop), against an answer that is wrong.
#>
function Select-ExistingTreeChildren {
    param($Children, [switch]$Files, [string]$Parent)
    $out = @()
    foreach ($c in @($Children)) {
        if (-not $c) { continue }
        $p = "$($c.path)"
        # A file line carries no path of its own: it is named under the level being displayed.
        if (-not $p -and $Parent -and "$($c.n)") { $p = (Join-Path $Parent "$($c.n)") }
        if (-not $p) { continue }
        $there = $false
        try { $there = $(if ($Files) { [IO.File]::Exists($p) } else { [IO.Directory]::Exists($p) }) } catch { }
        if ($there) { $out += $c }
    }
    return @($out)
}

# The DIRECT children of $Path, from the largest to the smallest.
function Get-DiskTreeLevel {
    param(
        [Parameter(Mandatory)][string]$Path,
        [string]$Backend = (Get-BackendRoot),
        [int]$Top = 0
    )
    $stateFile = Get-VarPath -Backend $Backend -Kind 'cache' -File 'diskscan.json'
    $State = $null
    if (Test-Path -LiteralPath $stateFile) {
        try { $State = Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json } catch { }
    }
    if (-not $State -or -not $State.tree) { throw "Aucune analyse disponible : lancez d'abord l'analyse de l'espace." }

    $rootPath = if ($State.result -and $State.result.root) { "$($State.result.root)" } else { "$($State.scan.root)" }
    $total  = [long]$State.tree.s
    if ($Top -le 0) {
        $Top = [int](Get-ModuleSetting -Unit 'system' -Key 'DiskScanTop' -Backend $Backend)
        if ($Top -le 0) { $Top = 10 }
    }

    # The path asked for must belong to the analysis: we do not explore the disk on a
    # client's request, we explore the tree already analysed.
    $plein = $Path
    try { $plein = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).Path } catch { }
    if (-not $plein.ToLower().StartsWith($rootPath.ToLower())) { throw "Hors de l'analyse en cours : $Path" }

    $pct = { param($o) if ($total -gt 0) { ('{0:N1}' -f ([double]$o / $total * 100)) } else { '0,0' } }

    # 1) Does the analysis cache already hold this level?
    $noeud = $State.tree
    $coupe = $rootPath.TrimEnd([char]92).Length
    $reste = $plein.Substring([Math]::Min($coupe, $plein.Length)).Trim([char]92)
    $trouve = $true
    if ($reste) {
        foreach ($pas in ($reste.Split([char]92))) {
            if (-not $pas) { continue }
            $suivant = @($noeud.k | Where-Object { "$($_.n)" -eq $pas })[0]
            if (-not $suivant) { $trouve = $false; break }
            $noeud = $suivant
        }
    }
    if ($trouve -and $noeud -and $noeud.k -and @($noeud.k).Count) {
        $enfants = @($noeud.k | Sort-Object -Property @{ Expression = { [long]$_.s } } -Descending | ForEach-Object {
            [ordered]@{
                n = "$($_.n)"; path = (Join-Path $plein "$($_.n)")
                s = [long]$_.s; size = (Format-ByteSize ([long]$_.s))
                pct = (& $pct ([long]$_.s)); f = [int]$_.f; more = $true
            }
        })
        $files = @($noeud.t | Sort-Object -Property @{ Expression = { [long]$_.s } } -Descending | ForEach-Object {
            [ordered]@{ n = "$($_.n)"; size = (Format-ByteSize ([long]$_.s)) }
        })
        $autres = $null
        if ($noeud.o) { $autres = [ordered]@{ c = [int]$noeud.o.c; size = (Format-ByteSize ([long]$noeud.o.s)) } }
        $enfants = @(Select-ExistingTreeChildren -Children $enfants)
        $files   = @(Select-ExistingTreeChildren -Children $files -Files -Parent $plein)
        # EMPTIED BY THE CHECK, the analysis has nothing left to say about this folder: we walk it rather than
        # answer an empty level, which would read as "nothing here" when the truth is "nothing left of what was
        # written down".
        if (@($enfants).Count -or @($files).Count) {
            return [pscustomobject]@{ path = $plein; source = 'analyse'; children = $enfants; files = $files; others = $autres }
        }
    }

    # 2) A level the analysis did not keep: a PARTIAL COMPUTATION, bounded to this folder.
    $memo = Get-VarPath -Backend $Backend -Kind 'cache' -File 'diskscan-levels.json'
    $cle  = $plein.ToLower()
    # THE MEMORY HAS AN AGE, AND IT IS READ. It was written since the first day and never looked at again, so a
    # folder unfolded once was answered from it for ever -- which is how a deleted folder survived even a fresh
    # analysis. Past this delay the level is walked again; the walk is what the memory exists to spare, not to
    # replace.
    $keepMinutes = [int](Get-ModuleSetting -Unit 'system' -Key 'DiskTreeMemoryMinutes' -Backend $Backend)
    if ($keepMinutes -le 0) { $keepMinutes = 60 }
    try {
        if (Test-Path -LiteralPath $memo) {
            $m = Get-Content -LiteralPath $memo -Raw | ConvertFrom-Json
            $e = $m.PSObject.Properties | Where-Object { $_.Name -eq $cle } | Select-Object -First 1
            if ($e -and $e.Value) {
                $age = $null
                # UTC TICKS, not a formatted date: `ToString('s')` carries no time zone, and parsing it back reads
                # it as local time -- an hour of error twice a year, on a delay counted in minutes. An entry in the
                # old shape fails this conversion and is therefore treated as expired, which is what it is.
                try { if ($e.Value.at) { $age = ([datetime]::UtcNow - [datetime]([long]$e.Value.at)).TotalMinutes } } catch { }
                # NO DATE IS AN EXPIRED DATE: an entry written before this check cannot be trusted to be fresh.
                if ($null -ne $age -and $age -lt $keepMinutes) {
                    $seenKids = @(Select-ExistingTreeChildren -Children $e.Value.children)
                    $seenFiles = @(Select-ExistingTreeChildren -Children $e.Value.files -Files -Parent $plein)
                    if (@($seenKids).Count -or @($seenFiles).Count) {
                        return [pscustomobject]@{ path = $plein; source = 'memoire'; children = $seenKids; files = $seenFiles; others = $null }
                    }
                }
            }
        }
    } catch { }

    $opts = [System.IO.EnumerationOptions]::new()
    $opts.IgnoreInaccessible    = $true
    $opts.RecurseSubdirectories = $false
    $opts.AttributesToSkip      = [System.IO.FileAttributes]::ReparsePoint
    $di = $null
    try { $di = [System.IO.DirectoryInfo]::new($plein) } catch { }
    if (-not $di -or -not $di.Exists) { throw "Dossier introuvable : $plein" }

    $sous = @()
    try { $sous = @($di.EnumerateDirectories('*', $opts)) } catch { }
    <#
        FOUR AT A TIME, AND THE CEILING BELONGS TO THE LEVEL, NOT TO EACH FOLDER.

        Every child has to be measured: there is no way to know which are the biggest without weighing them, so
        the top-N cut can only come after. What was wrong was the WAITING -- eight seconds of ceiling per child,
        one after another, so a folder with thirty children could hold the interface for four minutes before
        showing anything. The ceiling is now the level's, shared, and four walks run side by side.

        Four, not more: this runs on the owner's machine while he is waiting in front of it, and a disk walk is
        bound by the disk, not by the cores -- past a handful of readers they queue on the same device anyway.
    #>
    $levelWatch = [Diagnostics.Stopwatch]::StartNew()
    $ceilingMs = 20000
    $calcules = @($sous | ForEach-Object -ThrottleLimit 4 -Parallel {
        $leftMs = $using:ceilingMs - $using:levelWatch.ElapsedMilliseconds
        # OUT OF TIME: the folder is still named, with what is known of it, and said to be partial. A level that
        # hides a child is worse than a level that admits it did not weigh it.
        if ($leftMs -le 250) {
            [ordered]@{ n = $_.Name; path = $_.FullName; s = [long]0; f = 0; more = $true; partial = $true }
            return
        }
        $o = [System.IO.EnumerationOptions]::new()
        $o.IgnoreInaccessible    = $true
        $o.RecurseSubdirectories = $true
        $o.AttributesToSkip      = [System.IO.FileAttributes]::ReparsePoint
        $size = [long]0; $nb = 0; $partial = $false
        $chrono = [Diagnostics.Stopwatch]::StartNew()
        try {
            foreach ($f in ([System.IO.DirectoryInfo]::new($_.FullName)).EnumerateFiles('*', $o)) {
                $size += [long]$f.Length
                $nb++
                if (($nb % 4096) -eq 0 -and $chrono.ElapsedMilliseconds -gt $leftMs) { $partial = $true; break }
            }
        } catch { }
        [ordered]@{ n = $_.Name; path = $_.FullName; s = $size; f = $nb; more = $true; partial = $partial }
    })
    # The sizes are dressed HERE, in this scope: a parallel block has neither Format-ByteSize nor $pct.
    $calcules = @($calcules | ForEach-Object {
        $_.size = (Format-ByteSize ([long]$_.s))
        $_.pct  = (& $pct ([long]$_.s))
        $_
    })
    $calcules = @($calcules | Sort-Object -Property @{ Expression = { [long]$_.s } } -Descending | Select-Object -First $Top)

    $fic = @()
    try {
        $fic = @($di.EnumerateFiles('*', $opts) | Sort-Object Length -Descending | Select-Object -First $Top | ForEach-Object {
            [ordered]@{ n = $_.Name; size = (Format-ByteSize ([long]$_.Length)) }
        })
    } catch { }

    try {
        Update-StateJson -Path $memo -Depth 12 -Set @{ $cle = @{ children = $calcules; files = $fic; at = ([datetime]::UtcNow).Ticks } } | Out-Null
    } catch { }
    return [pscustomobject]@{ path = $plein; source = 'calcul'; children = $calcules; files = $fic; others = $null }
}
