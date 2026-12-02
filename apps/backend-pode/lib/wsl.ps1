# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: native
<#
    Intent: THE ONE DOOR TO WSL. Every call to wsl.exe in the product passes through here and comes back as a
    STATE, never as a text to be guessed at: present or absent, running or stopped, answered or timed out, root
    granted or refused. A caller that reads prose decides nothing; a caller that reads a state can say what is
    wrong on a card and offer the right button.
    Usage: dot-sourced by common.ps1 or named in a piece list. It never STARTS a distribution: booting a virtual
    machine to take a reading costs more than the reading. The caller that exists to start it says so itself.

    WHY A DOOR AT ALL. Four files called wsl.exe their own way -- one with Start-Job and a Wait-Job, one with
    Invoke-Native, one with the call operator and a redirection -- and none of them could tell a refusal from a
    silence. A command that answers nothing and a command that is forbidden look identical in a captured string,
    and a card that cannot tell them apart says "Rien a signaler" in both cases. That is the defect this file
    exists to make impossible.
#>

<#
    THE STATES, AND WHY THEY ARE NAMED RATHER THAN DEDUCED.

      ok            the command ran and succeeded.
      absent        wsl.exe is not on this machine, or not for this account.
      stopped       no distribution is running, and the caller needed one that was.
      timeout       the deadline passed and the process was killed. A cold virtual machine can be slow; a WSL
                    that no longer answers looks exactly the same, and only repetition tells them apart.
      root-refused  wsl.exe ran but did not give root. The distribution, its /etc/wsl.conf or a Windows policy
                    can all refuse it, and the repair that needs root must then say so instead of failing mute.
      distro-missing  the distribution asked for is not registered for this account.
      failed        it ran, and said no. The output carries WSL's own words, which is what the card repeats.
#>
$script:VigieWslStates = @('ok', 'absent', 'stopped', 'timeout', 'root-refused', 'distro-missing', 'failed')

<#
    WSL NAMES ITS OWN FAILURES, AND THAT NAME IS WORTH MORE THAN ITS SENTENCE.

    Every refusal ends with a line of the form "Code d'erreur : Wsl/Service/WSL_E_DISTRO_NOT_FOUND". The sentence
    above it is translated, re-worded between versions and decoded through whatever code page the console had;
    the code is none of those things. It is read first, and the prose only serves as a fallback.
#>
function Get-WslErrorCode {
    param([string]$Output)
    if ("$Output" -match '(WSL_E_[A-Z0-9_]+)') { return $Matches[1] }
    return ''
}

function Test-WslPresent {
    return [bool](Get-Command 'wsl.exe' -ErrorAction SilentlyContinue)
}

# The virtual machine, not the distributions: it is what holds the memory, and what a stop takes down.
function Test-WslVmRunning {
    return [bool](Get-Process -Name 'vmmemWSL', 'vmmem', 'wslservice' -ErrorAction SilentlyContinue)
}

<#
    EVERY CALL, AND ITS DEADLINE.

    No call without one. A wsl.exe that hangs holds the process that launched it, and that process is a probe, a
    client task or an action -- all three of which something else is waiting on. The deadline is the caller's
    choice because the right value is not the same for a question (--status, immediate) and for a repair (an
    interface coming back up, seconds).
#>
function Invoke-WslCommand {
    param(
        [Parameter(Mandatory)][string[]]$Arguments,
        [int]$TimeoutSeconds = 20,
        [string]$Distribution,
        [switch]$AsRoot
    )
    if (-not (Test-WslPresent)) {
        return [pscustomobject]@{ Ok = $false; State = 'absent'; Output = "WSL n'est pas installé pour ce compte."; ExitCode = -1 }
    }
    $argv = @()
    if ($Distribution) { $argv += @('-d', $Distribution) }
    if ($AsRoot) { $argv += @('-u', 'root') }
    $argv += @($Arguments)
    $r = Invoke-Native -File 'wsl.exe' -Arguments $argv -TimeoutSeconds $TimeoutSeconds
    # WSL WRITES IN UTF-16 AND THE NULS SURVIVE THE DECODING. Left in place they cut every comparison short and a
    # name read back never matches the name asked for.
    $text = ("$($r.Output)" -replace "`0", '').Trim()
    if ($r.TimedOut) {
        return [pscustomobject]@{ Ok = $false; State = 'timeout'; Output = $text; ExitCode = $r.ExitCode }
    }
    if ($r.Ok) {
        return [pscustomobject]@{ Ok = $true; State = 'ok'; Output = $text; ExitCode = $r.ExitCode }
    }
    # THE CODE FIRST. A distribution that does not exist is not a command that failed, and the caller that asks
    # for one by name must be able to say which of the two happened.
    $code = Get-WslErrorCode -Output $text
    $state = switch ($code) {
        'WSL_E_DISTRO_NOT_FOUND'       { 'distro-missing' }
        'WSL_E_DEFAULT_DISTRO_NOT_FOUND' { 'distro-missing' }
        'WSL_E_WSL_NOT_INSTALLED'      { 'absent' }
        'WSL_E_USER_NOT_FOUND'         { 'root-refused' }
        default                        { '' }
    }
    if (-not $state) {
        # A REFUSAL OF ROOT IS NOT A FAILURE OF THE COMMAND, and the two must not be confused: one is repaired by
        # the user, the other by the product. Without a code of its own, its words are what we have.
        $state = if ($AsRoot -and $text -match '(?i)user|root|permission|denied|refus') { 'root-refused' } else { 'failed' }
    }
    return [pscustomobject]@{ Ok = $false; State = $state; Output = $text; ExitCode = $r.ExitCode; Code = $code }
}

# The distributions ALREADY RUNNING, and only those: asking a stopped one anything would boot it.
function Get-WslRunningDistributions {
    param([int]$TimeoutSeconds = 20)
    $r = Invoke-WslCommand -Arguments @('--list', '--running', '--quiet') -TimeoutSeconds $TimeoutSeconds
    if (-not $r.Ok) { return @() }
    return @("$($r.Output)" -split "`r?`n" | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
}

<#
    IS ROOT GRANTED, ASKED RATHER THAN ASSUMED.

    `wsl -u root` normally needs no password -- Windows is already the authority, and the distribution trusts it.
    But /etc/wsl.conf can pin a default user, a distribution can be built without a root account, and a policy
    can forbid the switch. The repair that bounces the network needs root; without this check it would simply not
    work, and the card would be showing a button that does nothing.
#>
function Test-WslRootAccess {
    param([string]$Distribution, [int]$TimeoutSeconds = 15)
    $r = Invoke-WslCommand -Arguments @('-e', 'id', '-u') -Distribution $Distribution -AsRoot -TimeoutSeconds $TimeoutSeconds
    if ($r.Ok -and "$($r.Output)".Trim() -eq '0') {
        return [pscustomobject]@{ Ok = $true; State = 'ok'; Output = $r.Output }
    }
    # It ran and answered something other than uid 0: root was not refused in words, it was simply not given.
    $state = if ($r.State -eq 'ok') { 'root-refused' } else { $r.State }
    return [pscustomobject]@{ Ok = $false; State = $state; Output = $r.Output }
}

<#
    THE DEFAULT GATEWAY WSL IS USING, WHICH IS THE WHOLE POINT.

    In mirrored networking WSL copies the host's routes, and its synchronisation never updates a route in place:
    it removes and re-adds. When the router hands out a new subnet -- a box rebooting is enough -- the old
    default route goes and the new one does not come, and Linux answers "Network is unreachable" while Windows is
    online. Lived on 02/12: the box moved from 192.168.0.x to 192.168.1.x and WSL kept an address nothing could
    route. Upstream calls it known (microsoft/WSL pull request 41391, issues 42232 and 42113).

    So the gateway is read FROM INSIDE, because that is the only place it exists, and compared with the host's by
    the caller. No judgement is made here: this reports what Linux answers, and nothing else.
#>
function Get-WslDefaultGateway {
    param([string]$Distribution, [int]$TimeoutSeconds = 15)
    $r = Invoke-WslCommand -Arguments @('-e', 'ip', 'route', 'show', 'default') -Distribution $Distribution -TimeoutSeconds $TimeoutSeconds
    if (-not $r.Ok) {
        return [pscustomobject]@{ Ok = $false; State = $r.State; Gateway = ''; Interface = ''; Output = $r.Output }
    }
    # "default via 192.168.1.1 dev eth0 proto kernel" -- and an EMPTY answer is the fault itself, not an error.
    $gateway = ''
    $interface = ''
    foreach ($line in @("$($r.Output)" -split "`r?`n")) {
        if ("$line" -match 'default\s+via\s+(\S+)(?:\s+dev\s+(\S+))?') {
            $gateway = $Matches[1]
            $interface = "$($Matches[2])"
            break
        }
    }
    $state = if ($gateway) { 'ok' } else { 'failed' }
    return [pscustomobject]@{ Ok = [bool]$gateway; State = $state; Gateway = $gateway; Interface = $interface; Output = $r.Output }
}

<#
    THE REPAIR FROM THE INSIDE, which is the gentle one: nothing running under Linux is killed, and Windows keeps
    its network.

    THE ROUTE IS WRITTEN FIRST, AND THE INTERFACE IS ONLY BOUNCED IF THAT WAS NOT ENOUGH -- the opposite of the
    obvious order, and deliberately. `ip route replace` is immediate, idempotent and touches nothing else: run
    against a route that is already right it changes nothing at all. Taking the interface down, in mirrored
    networking, means asking WSL's own copying to put back something it may no longer be copying -- and if it
    does not, Linux is left with no network until WSL is restarted, which is exactly the outcome this repair
    exists to avoid. So the cheap and certain gesture goes first, and the brutal one stays in reserve.

    IT IS NOT GUARANTEED, and the caller must be able to say so: a root that is refused, a WSL that no longer
    answers, a kernel that rejects both. Each comes back as its own state, so the card can then point at the
    repair that always works -- restarting the Windows adapter, which belongs to the network card, not here.
#>
function Repair-WslNetwork {
    param(
        [string]$Distribution,
        [Parameter(Mandatory)][string]$HostGateway,
        [string]$Interface = 'eth0',
        [int]$TimeoutSeconds = 30
    )
    $root = Test-WslRootAccess -Distribution $Distribution
    if (-not $root.Ok) {
        return [pscustomobject]@{ Ok = $false; State = $root.State; Gateway = ''; Output = $root.Output }
    }
    # WHICH INTERFACE CARRIES THE ADDRESS, asked rather than assumed: eth0 is the usual name, not a guarantee, and
    # a route written on an interface that does not exist fails for a reason nobody would guess from the card.
    $named = Invoke-WslCommand -Distribution $Distribution -TimeoutSeconds $TimeoutSeconds `
        -Arguments @('-e', 'sh', '-c', "ip -o -4 addr show scope global | awk '{print \$2; exit}'")
    if ($named.Ok -and "$($named.Output)".Trim()) { $Interface = "$($named.Output)".Trim() }

    $add = Invoke-WslCommand -Distribution $Distribution -AsRoot -TimeoutSeconds $TimeoutSeconds `
        -Arguments @('-e', 'ip', 'route', 'replace', 'default', 'via', $HostGateway, 'dev', $Interface)
    $after = Get-WslDefaultGateway -Distribution $Distribution -TimeoutSeconds $TimeoutSeconds
    if ($after.Ok -and $after.Gateway -eq $HostGateway) {
        return [pscustomobject]@{ Ok = $true; State = 'ok'; Gateway = $after.Gateway; Interface = $Interface
                                  Output = "Route écrite sur $Interface depuis la passerelle de Windows." }
    }
    if (-not $add.Ok -and $add.State -notin @('ok', 'failed')) {
        return [pscustomobject]@{ Ok = $false; State = $add.State; Gateway = ''; Interface = $Interface; Output = $add.Output }
    }
    # WRITING IT WAS REFUSED OR DID NOT HOLD: the interface is taken down and back up, so that WSL copies the
    # host's network again from scratch. This is the gesture that can leave Linux without a route, so the route is
    # written once more afterwards, whatever the bounce did.
    $bounce = Invoke-WslCommand -Distribution $Distribution -AsRoot -TimeoutSeconds $TimeoutSeconds `
        -Arguments @('-e', 'sh', '-c', "ip link set $Interface down; sleep 2; ip link set $Interface up; sleep 3; ip route replace default via $HostGateway dev $Interface; ip route show default")
    $final = Get-WslDefaultGateway -Distribution $Distribution -TimeoutSeconds $TimeoutSeconds
    if ($final.Ok -and $final.Gateway -eq $HostGateway) {
        return [pscustomobject]@{ Ok = $true; State = 'ok'; Gateway = $final.Gateway; Interface = $Interface
                                  Output = "Route rétablie après avoir relancé $Interface." }
    }
    return [pscustomobject]@{ Ok = $false; State = $(if ($bounce.State -eq 'ok') { 'failed' } else { $bounce.State })
                              Gateway = "$($final.Gateway)"; Interface = $Interface; Output = $bounce.Output }
}
