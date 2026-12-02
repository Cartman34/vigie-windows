# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    Intent: the one place where everything the back end shares lives, so that no mechanism
    exists twice -- the card contract, the configuration, the token, the aggregation of the
    probes, the running of the actions, the data paths. It depends on nothing of Pode, so a
    script, a probe or a worker can load it without a server.
    Usage: dot-source it (`. (Join-Path $backend 'lib/common.ps1')`) before anything else,
    and look here FIRST for a function that already does what you are about to write; add
    one here rather than beside it, and never a second way to do the same thing.
#>

<#
    THE PIECES, SOURCED HERE, AND THIS FILE IS THEIR FACADE (S28).

    Every caller dot-sources this one file and nothing else -- a route, a probe, an action, a background task.
    What used to be 11 910 lines in one place is leaving by subject, and the callers do not change: that is what
    makes the cut provable, since the surface loaded has to stay identical.

    THE FLOOR IS FROZEN: `paths`, `format`, and the pieces that will follow them, depend on nothing of the project
    and never call upwards. Above them, subjects call each other as the subject requires, with one rule: no cycle.
#>
. "$PSScriptRoot/pieces.ps1"       # which pieces a caller needs, and the files that sit beside them
. "$PSScriptRoot/paths.ps1"         # the landmarks of the tree, and "does this path exist?"
. "$PSScriptRoot/var.ps1"           # where what the app generates may be written, and by which account
. "$PSScriptRoot/footprint.ps1"     # footprint
. "$PSScriptRoot/win-accounts.ps1"  # win-accounts
. "$PSScriptRoot/probe-file.ps1"    # probe-file
. "$PSScriptRoot/requester.ps1"     # requester
. "$PSScriptRoot/log.ps1"           # writing down what happened, in one shape
. "$PSScriptRoot/timing.ps1"        # where a computation spends its time, when it is asked to say so
. "$PSScriptRoot/lock.ps1"          # lock
. "$PSScriptRoot/property.ps1"      # writing a value on a dictionary or an object, one gesture
. "$PSScriptRoot/store.ps1"         # writing a JSON file without losing what another writer wrote
. "$PSScriptRoot/series.ps1"        # series
. "$PSScriptRoot/retention.ps1"     # retention
. "$PSScriptRoot/format.ps1"        # sizes, dates, PowerShell literals: shaping a value into text
. "$PSScriptRoot/native.ps1"        # elevation, command lines, running a native command
. "$PSScriptRoot/git.ps1"           # git
. "$PSScriptRoot/service-clone.ps1" # service-clone
. "$PSScriptRoot/install-copy.ps1"  # install-copy
. "$PSScriptRoot/privileges.ps1"    # privileges
. "$PSScriptRoot/win-acl.ps1"       # win-acl
. "$PSScriptRoot/win-tasks.ps1"     # win-tasks
. "$PSScriptRoot/task-ailment.ps1"  # task-ailment
. "$PSScriptRoot/contract.ps1"      # the shape of what the panel receives: a field, an action, a card
. "$PSScriptRoot/action-resources.ps1" # action-resources
. "$PSScriptRoot/disk-tree.ps1"     # walking the disk one level at a time (D60)
. "$PSScriptRoot/games.ps1"         # recognising a game, and the tally of a session
. "$PSScriptRoot/updates.ps1"       # updates
. "$PSScriptRoot/update-audit.ps1"  # update-audit
. "$PSScriptRoot/device-guard.ps1"  # device-guard
. "$PSScriptRoot/packages.ps1"      # packages
. "$PSScriptRoot/hardware.ps1"      # hardware
. "$PSScriptRoot/power.ps1"         # power
. "$PSScriptRoot/config.ps1"        # config
. "$PSScriptRoot/version.ps1"       # version
. "$PSScriptRoot/deployment.ps1"    # deployment
. "$PSScriptRoot/server-process.ps1" # server-process
. "$PSScriptRoot/client-app.ps1"    # client-app
. "$PSScriptRoot/notifications.ps1" # notifications
. "$PSScriptRoot/accounts.ps1"      # accounts
. "$PSScriptRoot/sessions.ps1"      # sessions
. "$PSScriptRoot/panel.ps1"         # when did someone last look at a card
. "$PSScriptRoot/rights.ps1"        # rights
. "$PSScriptRoot/settings.ps1"      # settings
. "$PSScriptRoot/stage.ps1"         # stage
. "$PSScriptRoot/audit.ps1"         # audit
. "$PSScriptRoot/elevation.ps1"     # elevation
. "$PSScriptRoot/residents.ps1"     # residents
. "$PSScriptRoot/ports.ps1"         # the ephemeral ports: the range, the occupancy, and who holds them
. "$PSScriptRoot/wsl.ps1"           # the one door to WSL: every call comes back as a state, never as prose
. "$PSScriptRoot/watch-engine.ps1"  # watch-engine
. "$PSScriptRoot/watches.ps1"       # watches
. "$PSScriptRoot/tasks.ps1"         # tasks
. "$PSScriptRoot/modes.ps1"         # which modes are active: a pace, never a verdict (D124)
. "$PSScriptRoot/scheduler.ps1"     # scheduler
. "$PSScriptRoot/probes.ps1"        # probes
. "$PSScriptRoot/measure-catalog.ps1" # the catalogue of measurements: one value, one definition (D15)
. "$PSScriptRoot/measures.ps1"      # measures
. "$PSScriptRoot/operations.ps1"    # operations
. "$PSScriptRoot/naming.ps1"        # naming
. "$PSScriptRoot/probe-cache.ps1"   # what the probes have produced, and how old it is
. "$PSScriptRoot/probe-run.ps1"     # running a probe, one at a time, and keeping its answer
. "$PSScriptRoot/card-shape.ps1"    # what a card gains before it leaves: freshness, rights, the operation on it
. "$PSScriptRoot/state.ps1"         # state


# THE LABELS ARE AVAILABLE WHEREVER common.ps1 IS -- that is, in the server, the probes, the
# actions and the workers. Without loading them here, every file would have to remember to
# load i18n.ps1, and whoever forgot would only break at run time, on the line that displays:
# the worst possible place to learn it.
# console-ui.ps1 brings the display vocabulary AND, through it, the labels: the two files are
# neighbours and one loads the other. Loading common.ps1 is therefore enough to have it all.
# Without this, a back-end file converted to Write-Ok died on "term not recognised" -- at run
# time, on its display line.
# The five files are named in ONE place, pieces.ps1, which a caller wanting only a few pieces reads too: the
# facade and that caller must load the same readings, in the same order, or one of them breaks on a name the other
# has. What each file brings is written beside it, there.
foreach ($sideFile in (Get-VigieSideFiles -LibDir $PSScriptRoot)) { . $sideFile }






























































































































































































































































# The account that ASKS for the action. Today the server runs inside its user's session, so it is that user. When
# the server becomes a machine task serving several accounts, only THIS function will change -- the rest of the
# chain already speaks of a "requester" and not of "me".
<#
    WHO IS ASKING? The account behind the request, not the account running the server.

    This function used to return the identity of the PROCESS -- that is, always the server's. As long as there was
    one server per session, that was true only by accident. With a single server for the machine it is wrong for
    everybody but him: an action asked for by Famille would be logged in fhaza's name, and run on HIS desktop.

    The order of the proofs:
      1. the session cookie, when the request comes from an identified page -- the only source that really says
         WHO is looking;
      2. failing that, the identity of the process: a local script, a scheduled task, a diagnosis. It is then the
         server's account, and it is accurate.

    THE NAME IS RETURNED WITHOUT ITS DOMAIN. "HYPERION\fhaza" does not join onto a profile path:
    Get-AccountVarRoot would draw "C:\Users\HYPERION\fhaza" from it.
#>



<#
    WHO IS ASKING -- or NOBODY.

    Get-ActionRequester must always return a name: it signs the audit log, and an anonymous trace is worth nothing.
    It therefore falls back on the process's account when no session is open.

    THAT IS EXACTLY WHAT IS WRONG for everything that speaks of "you". A page opened without a ticket (a bookmark,
    a reload) has no cookie: the fallback then designates the service's account, and the Accounts card shows "YOU"
    on VigieService -- observed on 29/08.

    This function falls back on nothing: no session, no person. It is up to the caller to say what "nobody" means
    where it stands -- often "no account is you", sometimes "everybody is warned".
#>



<#
    THE ACCOUNT THE CURRENT COMPUTATION IS FOR -- one door, and probes know no other.

    `Get-RequesterAccount` reads the session cookie of a WEB REQUEST. It therefore answers nothing at all when the
    SCHEDULER computes (D124), which has no requester: the refresh worker runs outside any request. A per-account
    probe that asked it directly saw $null half the time, and silently dropped what belongs to an account -- measured
    on 06/10, the winget card vanished from the panel for the very account that owns winget.

    `Get-State` says who it computes for, here, before running the probes; the cookie remains the fallback for code
    that runs inside a request without going through Get-State.
#>
<#
    AND IT IS A GLOBAL, WHICH IS NOT A SHORTCUT: a script variable cannot cross into a probe.

    Every probe begins by dot-sourcing this library into ITS OWN script scope. That re-runs the line below and
    redefines this function there, so a `$script:` variable set by Get-State was invisible to the probe -- the probe
    read its own copy, freshly reset to $null. Measured on 06/10: the scheduler computed the packages card for
    `fhaza`, the account's inventory held winget, and the card came out without it. Each link worked alone; the chain
    did not.

    Get-State therefore sets it in the global scope, right before running each probe, and clears it after. The window
    is inside the single-flight mutex that already serialises recomputation.
#>
if (-not (Get-Variable -Name 'VigieStateAccount' -Scope Global -ErrorAction SilentlyContinue)) {
    $global:VigieStateAccount = $null
}












