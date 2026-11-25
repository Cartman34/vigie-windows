# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: log, native, paths, settings
<#
    Intent: WHERE A COMPUTATION SPENDS ITS TIME, said by the computation itself, and only when it is asked to.

    Why it exists. On 17/11 the network probe took 1 232 ms run from the developer's account and 15 621 ms run by
    the server, same code, same machine, the same minute. Nothing in the logs could say which reading made the
    difference: the probe announced its total and nothing else, so the only way to know was to guess, and a guess
    moves code for no reason. A reading that costs seven seconds on one account and two hundred milliseconds on
    another is not an exception -- the server runs under a service account with no loaded profile, and several
    Windows readings behave differently there.

    OFF BY DEFAULT, AND SWITCHED WITHOUT A DEPLOYMENT. The switch is an ordinary setting (debug.StageTiming), so
    the panel can flip it, and so can the diag-stage-timing action from a script. When it is off, Start-StageWatch
    answers $null and everything else returns at once: a stage costs one test on a variable.

    Usage:
        $stages = Start-StageWatch -What 'net.probe' -Backend $backend
        ... one reading ...
        Add-StageTime -Watch $stages -Name 'adapters'
        ... and at the end ...
        Write-StageTimes -Watch $stages
#>

<#
    THE SWITCH, READ ONCE PER PROCESS.

    A scheduled computation lives for one card and then dies, so once is enough. And a setting read at every stage
    would weigh on the very thing it measures: Get-ModuleSetting opens the overrides and the module's manifest.
#>
function Test-StageTiming {
    param([string]$Backend = (Get-BackendRoot))
    if ($null -ne $script:StageTimingOn) { return $script:StageTimingOn }
    $on = $false
    try { $on = [bool](Get-ModuleSetting -Unit 'debug' -Key 'StageTiming' -Backend $Backend) } catch { }
    $script:StageTimingOn = $on
    return $on
}

<#
    -ALWAYS: A WATCH THAT DOES NOT WAIT TO BE SWITCHED ON.

    Some work has to be able to explain an overrun the first time it happens, not the next time after someone has
    thought to switch a setting on -- the scheduler's pass overran three times a day for weeks and nobody could
    say on what. Those callers keep the watch always, and pass -OnlyOverMs to Write-StageTimes so the line
    appears only when there is something to explain. The cost is a stopwatch and a handful of list additions.
#>
function Start-StageWatch {
    param([Parameter(Mandatory)][string]$What, [string]$Backend = (Get-BackendRoot), [switch]$Always)
    if (-not $Always -and -not (Test-StageTiming -Backend $Backend)) { return $null }
    <#
        THE TIME THE MACHINE WAS AWAKE, NOT THE TIME ON THE WALL.

        A Stopwatch counts the sleep. One pass of the scheduler was credited with 76 339 998 ms -- twenty-one
        hours -- because the machine went to sleep in the middle of it, read on 25/11. The project had already
        settled this once, for the overrun lines (S22, 16/10): the same counter, for the same reason.
    #>
    return [pscustomobject]@{
        What    = $What
        Backend = $Backend
        Started = (Get-ActiveMilliseconds)
        Stages  = [System.Collections.ArrayList]::new()
        Taken   = 0.0
    }
}

# ONE STAGE ENDS HERE: what has run since the previous mark. The caller names what it just did, not what it is
# about to do -- a name read after the fact is the one that answers "which reading cost that?".
function Add-StageTime {
    param($Watch, [Parameter(Mandatory)][string]$Name)
    if (-not $Watch) { return }
    $now = (Get-ActiveMilliseconds) - $Watch.Started
    $null = $Watch.Stages.Add([pscustomobject]@{ Name = $Name; Ms = ($now - $Watch.Taken) })
    $Watch.Taken = $now
}

# AND THE LINE, in the shape the page assembly already uses ("phases : lecture-cache=22ms assemblage=1909ms"), so
# that both read the same way in the same journal. NoEcho: this is for the log, not for a console nobody watches.
function Write-StageTimes {
    param(
        $Watch,
        # BELOW THIS, NOTHING IS WRITTEN unless the setting is on: the line is there to explain an overrun, and one
        # line per ordinary pass would bury the passes that matter. 0 writes every time.
        [int]$OnlyOverMs = 0
    )
    if (-not $Watch -or -not $Watch.Stages.Count) { return }
    $total = (Get-ActiveMilliseconds) - $Watch.Started
    if ($OnlyOverMs -gt 0 -and $total -lt $OnlyOverMs -and -not (Test-StageTiming -Backend $Watch.Backend)) { return }
    $parts = @($Watch.Stages | ForEach-Object { "$($_.Name)=$([int]$_.Ms)ms" })
    # What is left is what the stages did not name: the building of the fields, and whatever has no mark yet.
    $named = 0.0
    foreach ($s in $Watch.Stages) { $named += [double]$s.Ms }
    if (($total - $named) -ge 1) { $parts += ('reste=' + [int]($total - $named) + 'ms') }
    try {
        Write-Log -Backend $Watch.Backend -Name 'state' -NoEcho `
                  -Message ('etapes ' + $Watch.What + ' : ' + ($parts -join ' ') + ' total=' + [int]$total + 'ms')
    } catch { }
}
