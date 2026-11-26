# @author Florent HAZARD <f.hazard@sowapps.com>
# @rights: admin   -- it runs readings of the library under the server's own account (D65)
<# An action: it MEASURES, under the account the server runs as, and returns the numbers.

   Intent: the door the discipline already demands. "Deploying is not a way to test" says it in as many words --
   what my session cannot see is what the service account sees, and the lesson of 06/10 was to OPEN THE DOOR, not
   to deploy again. On 25/11 I deployed four times in a row to find out which reading of the watch was slow, each
   one a two-minute wait, because every question needed its stages written into the code first. This answers the
   same kind of question in one call.
   Usage: params.what = the key of one of the measurements declared below. params.probe = a probe file name, for
   the 'probe' key only. READ ONLY: every measurement here reads, none of them writes.

   WHY A DECLARED LIST AND NOT A FUNCTION NAME. This runs elevated. A caller naming the code to execute would be a
   way in, however the request got here, so the only thing a caller may choose is a key in the table below -- and,
   for 'probe', a file that must already be one of this installation's probes. Nothing else runs. #>
param([string]$Module, [hashtable]$Params)

$backend = Split-Path $PSScriptRoot -Parent
. (Join-Path $backend 'lib/common.ps1')

$what = if ($Params -and $Params.what) { "$($Params.what)" } else { '' }

# THE AWAKE COUNTER, like everything else that times here (S22): a sleep in the middle must not be counted in.
function Measure-Part {
    param([Parameter(Mandatory)][string]$Name, [Parameter(Mandatory)][scriptblock]$Body, [int]$Times = 3)
    $ms = @()
    $count = $null
    for ($i = 0; $i -lt [Math]::Max(1, $Times); $i++) {
        $t0 = (Get-ActiveMilliseconds)
        $r = $null
        $err = ''
        try { $r = & $Body } catch { $err = "$($_.Exception.Message)" }
        $ms += [int]((Get-ActiveMilliseconds) - $t0)
        if ($null -eq $count) { $count = @($r).Count }
        if ($err) { return [pscustomobject]@{ name = $Name; error = $err; ms = $ms } }
    }
    # EVERY PASS IS GIVEN, not an average: the first one carries the loading and the cold caches, and hiding it
    # behind a mean is how a cost that only appears once gets lost.
    return [pscustomobject]@{ name = $Name; ms = $ms; min = ($ms | Measure-Object -Minimum).Minimum
                              max = ($ms | Measure-Object -Maximum).Maximum; returned = $count }
}

<#
    THE MEASUREMENTS, DECLARED. Each one reads and returns a count, so a number that looks wrong can be told from a
    reading that found nothing. Add one here rather than deploying stages into the code -- that is the whole point.
#>
$known = [ordered]@{
    'locks'         = @{ Label = 'les verrous tenus, et ce qui les resout'
                         Parts = [ordered]@{
                             'Get-HeldResources'     = { Get-HeldResources -Backend $backend }
                             'Get-OperationVarRoots' = { Get-OperationVarRoots -Backend $backend }
                             'Get-EnabledAccounts'   = { Get-EnabledAccounts -Backend $backend }
                         } }
    'account-tasks' = @{ Label = 'les taches des comptes'
                         Parts = [ordered]@{
                             'Get-TaskDetailsInFolder' = { Get-TaskDetailsInFolder -Path ([string][char]92) -Like 'Vigie*' -Backend $backend }
                             'Get-PwshProcessLines'    = { Get-PwshProcessLines }
                             'Update-AccountTasks'     = { Update-AccountTasks -Accounts @(Get-UserAccounts -Backend $backend) -Backend $backend }
                         } }
    <#
        THE MODES, AND WHAT IS INSIDE THEM. Get-ActiveModes came to 982..2 643 ms on the server on 26/11, which
        makes it the heaviest stage of the scheduler's pass now that the locks are repaired -- and 2 880 passes a
        day. Its two scripts answer in 347 and 88 ms when called from a loaded session, so the declarations and
        the invocation itself are measured beside them rather than assumed to be free.
    #>
    'modes'         = @{ Label = 'les modes, et chacun de leurs scripts'
                         Parts = [ordered]@{
                             'Get-ActiveModes'      = { Get-ActiveModes -Backend $backend }
                             'Get-ModeDeclarations' = { Get-ModeDeclarations -Backend $backend }
                             'mode:calm'            = { & (Join-Path $backend 'probes/system/calm.mode.ps1') }
                             'mode:absent'          = { & (Join-Path $backend 'probes/system/absent.mode.ps1') }
                             'mode:game'            = { Get-GameModeName -Backend $backend }
                         } }
    <#
        THE MACHINE'S PROCESSES, AND THE PRICE OF A LAZY PROPERTY.

        A Process object fetches .Path, .CommandLine and .StartTime from the kernel WHEN THEY ARE READ, one process
        at a time -- and under a service account the processes of the other sessions answer with a refusal, which
        is not free either. That is what cost 3 628 ms for fourteen processes on 25/11, and what the gaming card's
        second snapshot pays over every process on the machine. The two ways are measured side by side here, under
        the account that will pay: one property per process, against one query for all of them.
    #>
    'processes'     = @{ Label = 'les processus de la machine, et le prix d''une propriete paresseuse'
                         Parts = [ordered]@{
                             'Get-Process'          = { Get-Process -ErrorAction SilentlyContinue }
                             'un .Path par process' = {
                                 $n = 0
                                 foreach ($pr in @(Get-Process -ErrorAction SilentlyContinue)) {
                                     try { if ($pr.Path) { $n++ } } catch { }
                                 }
                                 1..$n
                             }
                             'une requete pour tous' = {
                                 @(Get-CimInstance Win32_Process -Property ProcessId, ExecutablePath -ErrorAction SilentlyContinue |
                                     Where-Object { $_.ExecutablePath })
                             }
                             'Get-ProcessMemoryUse' = { Get-ProcessMemoryUse }
                             'Get-ProcessTransferBytes' = { Get-ProcessTransferBytes }
                         } }
    'ports'         = @{ Label = 'les ports ephemeres'
                         Parts = [ordered]@{
                             'Get-EphemeralPortRanges' = { Get-EphemeralPortRanges -Backend $backend }
                             'Get-PortHoldings'        = { Get-PortHoldings -Backend $backend }
                         } }
    'refresh'       = @{ Label = 'la passe du planificateur, sans rien lancer'
                         Parts = [ordered]@{
                             'Get-RefreshDeclarations' = { Get-RefreshDeclarations -Backend $backend }
                             'Get-RefreshState'        = { Get-RefreshState -Backend $backend }
                             'Get-OpenSessionAccounts' = { Get-OpenSessionAccounts }
                         } }
}

<#
    THE SHAPE AN ACTION ANSWERS IN: @{ message; result }.

    `message` is the one line the requester sees in the operation's results; `result` is the detail. Returning
    anything else is returning nothing: the machinery reads those two keys and drops the rest -- which is exactly
    what happened to the first version of this file on 26/11, proven to work when called directly and answering
    "result": null through the server. A local test that calls the file is not a test of the contract.
#>
if (-not $what -or ($what -ne 'probe' -and -not $known.Contains($what))) {
    $keys = @(@($known.Keys) + 'probe') -join ', '
    return @{
        message = ("Mesure inconnue : « " + $what + " ». Connues : " + $keys)
        result  = @{ ok = $false; error = ("mesure inconnue : " + $what)
                     measures = @($known.Keys | ForEach-Object { @{ what = $_; label = $known[$_].Label } }) }
    }
}

$out = @()
if ($what -eq 'probe') {
    <#
        A PROBE, RUN AS THE SCHEDULER RUNS IT -- and only a probe of this installation.

        The name is matched against the files actually on disk, so nothing outside the probes folder can be named.
        The probe is then run the way Invoke-ProbeRecompute runs it: & on its file, in its own scope.
    #>
    $asked = if ($Params.probe) { "$($Params.probe)" } else { '' }
    $file = @(Get-ChildItem -LiteralPath (Join-Path $backend 'probes') -Recurse -Filter '*.probe.ps1' -File -ErrorAction SilentlyContinue |
                Where-Object { $_.FullName -notlike '*\var\*' -and $_.Name -ieq $asked })[0]
    if (-not $file) {
        $known = @(Get-ChildItem -LiteralPath (Join-Path $backend 'probes') -Recurse -Filter '*.probe.ps1' -File -ErrorAction SilentlyContinue |
                     Where-Object { $_.FullName -notlike '*\var\*' } | ForEach-Object { $_.Name } | Sort-Object)
        return @{
            message = ("Sonde inconnue : « " + $asked + " ». " + @($known).Count + " sondes installees.")
            result  = @{ ok = $false; error = ("sonde inconnue : " + $asked); probes = $known }
        }
    }
    $out += Measure-Part -Name "$($file.Name)" -Times 3 -Body ([scriptblock]::Create(('& "' + $file.FullName + '"')))
    $label = 'une sonde, lancee comme le planificateur la lance'
} else {
    $label = $known[$what].Label
    foreach ($name in $known[$what].Parts.Keys) {
        $out += Measure-Part -Name $name -Times 3 -Body $known[$what].Parts[$name]
    }
}

Write-Log -Backend $backend -Name 'diag' -Message (Get-Label 'diag-measure.mesure-prise' $what)

# THE NUMBERS IN THE MESSAGE, not only in the detail: that one line is what a reader actually sees, and a
# measurement whose figures are one level deeper is a measurement nobody reads.
$summary = @($out | ForEach-Object {
    if ($_.error) { "$($_.name)=ECHEC" } else { "$($_.name)=" + (@($_.ms) -join '/') + 'ms' }
}) -join '  '

<#
    THE ACCOUNT NAMED IS THE ONE THAT MEASURED, not the one that asked.

    Get-ActionRequester answers who is behind the request -- me, through the session cookie -- while the readings
    run in the SERVER's process, under its account. The first version therefore named the requester for numbers
    taken under VigieService: for a measuring tool, that is the one thing it must not get wrong.
#>
$measuredBy = (Get-ProcessAccount)

@{
    message = ("Mesure « " + $what + " » prise sous " + $measuredBy + " -- " + $summary)
    result  = @{ ok = $true; what = $what; label = $label; account = $measuredBy
                 requester = (Get-ActionRequester); parts = $out }
}
