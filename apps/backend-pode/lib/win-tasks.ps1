# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: floor
# @uses: log, native, paths
<#
    Intent: THE WINDOWS TASK SCHEDULER, READ FAST: the tasks of ONE folder, through the scheduler's own interface. Get-ScheduledTask -TaskPath walks the whole tree on every call -- 6 682 ms for four folders, measured on 29/09 -- and the same six tasks are read in 43 ms here. Vigie's own tasks are another subject (tasks.ps1), and the cadence of the cards yet another (scheduler.ps1).
    Usage: dot-sourced by common.ps1, never run on its own.
#>

# The REAL and complete state of the Windows Update locking. READ ONLY.
#
# It is the single state reading of this subject: the probe displays it, the actions use it to
# say what was OBSERVED after acting (D43), and the audit takes it as it stands.
#
# `locked` means the lock is COMPLETE: automatic updates off AND the permission lock laid.
# The two halves answer different questions and are never conflated.
<#
    THE TASKS OF ONE FOLDER, IN FORTY MILLISECONDS INSTEAD OF SIX SECONDS AND A HALF.

    Get-ScheduledTask -TaskPath walks the whole tree on each call: four folders cost 6 682 ms, measured on 29/09, and
    that alone was almost all of the Windows Update lock card. The Task Scheduler's own interface opens a folder and
    lists it: 43 ms for the same six tasks, the same names, the same states.

    The state is given as a number by that interface; it is translated to the words the rest of the code already uses.
    A folder we may not read answers nothing, which is exactly what the cmdlet did -- and here it IS the information:
    the lock is on.
#>
$script:TaskStateNames = @{ 0 = 'Unknown'; 1 = 'Disabled'; 2 = 'Queued'; 3 = 'Ready'; 4 = 'Running' }

# THE SERVICE, ONCE PER PROCESS. Only ITS failure is a reason to fall back on the cmdlet: a FOLDER that refuses is an
# answer, not a breakdown.
<#
    AND IF IT CANNOT BE HAD, IT SAYS SO -- because the fallback is not cheap.

    Without this interface the readers fall back on Get-ScheduledTask, which walks the machine's 222 tasks before
    filtering: 1 700 to 3 300 ms per call, against 43 for the folder read. On 25/11 Update-AccountTasks took
    3 357 ms on the server where it takes 66 here -- a figure the shape of exactly one such fallback, and nothing
    in the journal could tell a fallback from a slow interface. A refusal costing three seconds a round is a fact,
    not a detail, so it is written down once per process.
#>
function Get-TaskSchedulerService {
    param([string]$Backend = (Get-BackendRoot))
    if (-not $script:TaskService) {
        try {
            $svc = New-Object -ComObject Schedule.Service
            $svc.Connect()
            $script:TaskService = $svc
        } catch {
            $script:TaskService = $null
            # ONCE PER PROCESS. The flag lives in the scope of the script running, so a server route that loads the
            # library afresh writes its own line -- which is the right side to err on for something this costly.
            if (-not $script:TaskServiceRefused) {
                $script:TaskServiceRefused = $true
                try {
                    Write-Log -Backend $Backend -Name 'state' -Level 'WARN' -NoEcho -Message (
                        "planificateur : interface Schedule.Service indisponible (" + $_.Exception.Message +
                        ") -- repli sur Get-ScheduledTask, environ 1 700 ms par appel")
                } catch { }
            }
        }
    }
    return $script:TaskService
}

function Get-TasksInFolder {
    param([Parameter(Mandatory)][string]$Path)
    $out = @()
    $null = Get-TaskSchedulerService
    if ($script:TaskService) {
        try {
            $folder = $script:TaskService.GetFolder($Path.TrimEnd([char]92))
            foreach ($task in $folder.GetTasks(1)) {
                $state = $script:TaskStateNames[[int]$task.State]
                if (-not $state) { $state = "$($task.State)" }
                $out += [pscustomobject]@{ path = $Path; name = "$($task.Name)"; state = $state }
            }
        } catch {
            <#
                A FOLDER WE CANNOT OPEN HAS NOTHING TO SAY, and that silence IS the information: it is what the ACL
                lock does to UpdateOrchestrator. Falling back to the cmdlet here cost 3 400 ms per pass to be told
                the same nothing (measured 29/09) -- the whole gain of this function, spent on a refusal.
            #>
        }
        return $out
    }
    # NO SERVICE AT ALL: the cmdlet, slow but present.
    try {
        foreach ($t in (Get-ScheduledTask -TaskPath $Path -ErrorAction Ignore)) {
            $out += [pscustomobject]@{ path = "$($t.TaskPath)"; name = "$($t.TaskName)"; state = "$($t.State)" }
        }
    } catch { }
    return $out
}

<#
    A TASK'S PRINCIPAL IS A SID HERE AND A NAME THERE.

    The scheduler's interface returns what was REGISTERED: a task registered by SID gives a SID, where
    Get-ScheduledTask always shows "MACHINE\account". Everything that reads a principal here compares ACCOUNT NAMES,
    so the SID is translated. One that cannot be translated is returned as it stands: an unreadable principal is not a
    reason to lose the task.
#>
function Resolve-TaskPrincipalName {
    param([string]$UserId)
    if (-not $UserId -or "$UserId" -notlike 'S-1-*') { return $UserId }
    try {
        return (New-Object System.Security.Principal.SecurityIdentifier("$UserId")).Translate(
                   [System.Security.Principal.NTAccount]).Value
    } catch { return $UserId }
}

<#
    THE SAME FOLDER, WITH WHAT EACH TASK IS MADE OF -- AND STILL NOT THROUGH THE CMDLET.

    Get-ScheduledTask costs 1 700 ms WHATEVER is asked of it: by exact name, by -TaskPath, even for a task that does
    not exist (measured on 15/11, 222 tasks on this machine). It walks the tree first and filters afterwards. The
    accounts' inventory called it at EVERY reading, so every watch task that reads a mark paid it -- watch:disk spent
    9 s of its 5 s ceiling deciding to do nothing at all.

    The scheduler's interface opens the folder and hands over, with the task, its definition as XML and its last run:
    43 ms for the seventeen tasks of the root folder, against 1 700, for the same names, states and figures.

    The objects are shaped LIKE THE CMDLET'S for the fields Vigie reads -- TaskName, State as a word,
    Principal.UserId, Actions[0].Execute and .Arguments -- so the readers of task-ailment.ps1 take either without
    knowing which. LastRunTime and LastTaskResult travel WITH them: through the cmdlet those two needed a second call,
    Get-ScheduledTaskInfo, costing as much again.

    -Like spares the XML of the tasks nobody asked about; the caller filters precisely afterwards.
#>
function Get-TaskDetailsInFolder {
    param([Parameter(Mandatory)][string]$Path, [string]$Like, [string]$Backend = (Get-BackendRoot))
    $out = @()
    $svc = Get-TaskSchedulerService -Backend $Backend
    if (-not $svc) {
        # NO SERVICE AT ALL: the cmdlet, slow but present. Its objects already carry every field above except the last
        # run, which its readers then fetch for themselves -- which is what they did before this function existed.
        try {
            foreach ($t in (Get-ScheduledTask -TaskPath $Path -ErrorAction Ignore)) {
                if ($Like -and "$($t.TaskName)" -notlike $Like) { continue }
                $out += $t
            }
        } catch { }
        return $out
    }
    <#
        AND IT SAYS WHERE ITS TIME WENT, past two seconds.

        This read answers in 4 to 44 ms here and took 3 357 ms on the server on 25/11, under the service account.
        The fallback was ruled out first -- it names itself now, and it stayed silent -- so the interface answers
        and the time is spent inside these four parts. Which one is a question for the machine that is slow, not
        for the one that is fast: session 0 is not this session, and the only call here that leaves the process
        for anything but the scheduler is the SID translation.

        This piece is floor: no stage watch, which is a subject. `log` and `native` are floor, and the awake
        counter plus one line are all this needs.
    #>
    $t0 = (Get-ActiveMilliseconds)
    $msFolder = 0; $msNames = 0; $msXml = 0; $msPrincipal = 0
    $folder = $null
    try { $folder = $svc.GetFolder($Path.TrimEnd([char]92)) } catch { return $out }
    $tasks = @()
    try { $tasks = @($folder.GetTasks(1)) } catch { return $out }
    $msFolder = (Get-ActiveMilliseconds) - $t0
    foreach ($task in $tasks) {
        $tName = (Get-ActiveMilliseconds)
        $name = "$($task.Name)"
        $msNames += (Get-ActiveMilliseconds) - $tName
        if ($Like -and $name -notlike $Like) { continue }
        $tXml = (Get-ActiveMilliseconds)
        $x = $null
        try { $x = [xml]$task.Xml } catch { continue }
        $msXml += (Get-ActiveMilliseconds) - $tXml
        $actions = @()
        foreach ($exec in @($x.Task.Actions.Exec)) {
            if (-not $exec) { continue }
            $actions += [pscustomobject]@{ Execute = "$($exec.Command)"; Arguments = "$($exec.Arguments)" }
        }
        $state = $script:TaskStateNames[[int]$task.State]
        if (-not $state) { $state = "$($task.State)" }
        # THE RESULT CODE IS SIGNED HERE AND UNSIGNED THERE. The interface returns a signed 32-bit integer, so
        # 0x800710E0 arrives as -2 147 020 576 where Get-ScheduledTaskInfo says 2 147 946 720 -- verified on the same
        # task, 15/11. Its readers compare it to the codes Windows documents, which are unsigned: it is brought back
        # to that form here, once, rather than in each of them.
        $code = [long]$task.LastTaskResult
        if ($code -lt 0) { $code += 4294967296 }
        $tPrincipal = (Get-ActiveMilliseconds)
        $principal = Resolve-TaskPrincipalName -UserId "$($x.Task.Principals.Principal.UserId)"
        $msPrincipal += (Get-ActiveMilliseconds) - $tPrincipal
        $out += [pscustomobject]@{
            TaskName       = $name
            TaskPath       = $Path
            State          = $state
            Principal      = [pscustomobject]@{ UserId = $principal }
            Actions        = $actions
            LastRunTime    = $task.LastRunTime
            LastTaskResult = $code
        }
    }
    $total = (Get-ActiveMilliseconds) - $t0
    # PAST EIGHT HUNDRED MILLISECONDS. Two seconds was the first threshold and it hid what it was meant to show:
    # after the repair of 25/11 the whole of Update-AccountTasks came to 1 619 ms, so a folder read of 1 500 would
    # have stayed silent. It is still read three times a round, which is why it is not zero.
    if ($total -ge 800) {
        try {
            Write-Log -Backend $Backend -Name 'state' -Level 'WARN' -NoEcho -Message (
                "planificateur : lecture du dossier " + $Path + " en " + [int]$total + " ms -- dossier=" +
                [int]$msFolder + "ms noms=" + [int]$msNames + "ms xml=" + [int]$msXml + "ms principal=" +
                [int]$msPrincipal + "ms, " + @($tasks).Count + " tache(s) vues, " + @($out).Count + " retenue(s)")
        } catch { }
    }
    return $out
}

<#
    IS THAT TASK REALLY RUNNING?

    A scheduled task killed by a shutdown can stay in state Running with no process left.
    Declared MultipleInstances=IgnoreNew, it then IGNORES every logon trigger: the account
    never gets Vigie again, and rebooting does not clear it. Measured on 04/09 -- « Vigie -
    Famille » still Running at 22:15, last run 18:38, no process, no icon on that session.

    So we do not believe the state: we look for the process the task launches, owned by the
    account the task runs as. No process, no run.
#>
<#
    THE PWSH PROCESSES, THEIR COMMAND LINES AND THEIR OWNERS -- ASKED ONCE, NOT ONCE PER ACCOUNT.

    Each account whose task Windows reports as Running asks the question, and on 25/11 each one paid for its own
    pair of readings: Famille=697ms fhaza=766ms, read in the stages of Update-AccountTasks, for a folder read of
    18 ms. The answer is the same for all of them -- it is the machine's process list.

    KEPT FOR TWO SECONDS, and that number is not a compromise: the question is "is a client app running", a client
    app beats every eight seconds, and one round of the watch lasts far less than two seconds. Two accounts in the
    same round therefore read the machine once.

    AND IF THE MEMORY DOES NOT HOLD, NOTHING BREAKS. A `$script:` variable is read in the scope of the script
    RUNNING, not the one that defined the function (learned on 15/11, on the probes): a caller that loads the
    library afresh gets an empty memory and pays the readings again. That is slower, never wrong -- which is why a
    memory is acceptable here and would not be for a verdict.
#>
function Get-PwshProcessLines {
    $nowMs = (Get-ActiveMilliseconds)
    if ($script:PwshLines -and ($nowMs - [double]$script:PwshLinesAt) -lt 2000) { return $script:PwshLines }
    $out = @{}
    foreach ($p in @(Get-CimInstance Win32_Process -Filter "Name='pwsh.exe'" -ErrorAction SilentlyContinue)) {
        $out[[int]$p.ProcessId] = [pscustomobject]@{ Line = "$($p.CommandLine)"; Owner = '' }
    }
    foreach ($p in @(Get-Process -Name 'pwsh' -IncludeUserName -ErrorAction SilentlyContinue)) {
        $id = [int]$p.Id
        if (-not $out.ContainsKey($id)) { continue }
        $out[$id].Owner = ("$($p.UserName)" -split [regex]::Escape([string][char]92))[-1]
    }
    $script:PwshLines = $out
    $script:PwshLinesAt = $nowMs
    return $out
}

function Test-VigieTaskProcessAlive {
    param([Parameter(Mandatory)]$Task)
    $action = @($Task.Actions)[0]
    $file = $null
    if ("$($action.Arguments)" -match '-File\s+"([^"]+)"') { $file = $Matches[1] }
    if (-not $file) { return $true }   # rien a comparer : on ne conclut pas
    $wanted = (Split-Path $file -Leaf)
    $owner = ("$($Task.Principal.UserId)" -split [regex]::Escape([string][char]92))[-1]
    <#
        TWO READINGS FOR EVERY PROCESS, NEVER ONE READING PER PROCESS.

        It called GetOwner on each pwsh that matched -- one WMI round trip per process. Run by an elevated server
        that sees every account's processes, that is where the watch spent its time: 3 357 to 4 095 ms inside
        Update-AccountTasks on 25/11, against 66 ms for the same work from a session with nothing to examine. Four
        deployments were needed to get here, each ruling out what it was not: the accounts cache, the scheduler's
        fallback, the folder read.

        AND THE OBVIOUS REPAIR IS A TRAP. Get-Process -IncludeUserName carries both the owner and the command
        line, so it looks like one reading -- but .CommandLine on a Process object is fetched lazily, per process,
        and costs 259 ms EACH: 3 628 ms for fourteen, measured on 25/11. That is the same bug wearing another
        hat.

        So each thing is asked once, for everybody, and the two are joined on the process id: Win32_Process gives
        every command line in one query (342 ms), Get-Process -IncludeUserName every owner in one reading (19 ms).
        The verdict is unchanged, and so is its rule -- no readable owner, no verdict.
    #>
    $seen = Get-PwshProcessLines
    foreach ($id in $seen.Keys) {
        if ($seen[$id].Line -notlike ('*' + $wanted + '*')) { continue }
        $who = "$($seen[$id].Owner)"
        # NO READABLE OWNER, NO VERDICT: a process we can see without knowing whose it is
        # remains a reason to stay silent.
        if (-not $who -or $who -eq $owner) { return $true }
    }
    return $false
}

function New-VigieClientAction {
    param([Parameter(Mandatory)][string]$Pwsh, [Parameter(Mandatory)][string]$Client)
    $arg = '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $Client + '"'
    $conhost = Get-HeadlessConsolePath
    if ($conhost) { return (New-ScheduledTaskAction -Execute $conhost -Argument ('--headless "' + $Pwsh + '" ' + $arg)) }
    return (New-ScheduledTaskAction -Execute $Pwsh -Argument $arg)
}

<#
    HOW A CLIENT APP IS STARTED -- written ONCE, used by everyone who builds that task.

    It was written in three places: the installer, the repair of the legacy task, and the enabling of an account. On
    29/09 I changed one of them and the two others kept the old line, so the fault stayed exactly where it had been
    reported. Three copies of a launch line is three launch lines.

    conhost --headless creates the console WITHOUT a window. "-WindowStyle Hidden" only hides one that Windows has
    already made: unnoticed on an administrator account, an empty terminal at every logon on a standard one, and a
    flash that steals the focus whenever a deployment restarts a client app.
#>
function Get-HeadlessConsolePath {
    $conhost = Join-Path $env:SystemRoot 'System32\conhost.exe'
    if (Test-PathSafe $conhost) { return $conhost }
    return $null
}
