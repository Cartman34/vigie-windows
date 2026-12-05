# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    A PreToolUse hook: it REFUSES any command that kills a process.

    WHY IT EXISTS. On 05/12 an agent killed fourteen `wsl.exe` processes after calling them all frozen. Only some
    of them were: the ones started in batches at the same second belonged to a loop of Vigie's own. The others
    were the owner's working sessions, and what ran inside them was lost. The agent had asked before killing --
    but it asked using its own wrong description, so the answer could not protect anything.

    A rule written in the disciplines is read by an agent that remembers to read it. This refuses the gesture.

    WHAT IS STILL ALLOWED: stopping Vigie's own processes, through scripts/dev/vigie-process.ps1 and nothing else.
    That script identifies them by the path they run from, so it cannot reach anything that is not Vigie -- which
    is the point: the guarantee is in the script, not in the agent's judgement.

    Usage: declared in .claude/settings.json as a PreToolUse hook on Bash and PowerShell. It reads the tool call
    on standard input and answers with a decision in JSON.
#>

$raw = [Console]::In.ReadToEnd()
$call = $null
try { $call = $raw | ConvertFrom-Json } catch { }
$command = ''
try { $command = "$($call.tool_input.command)" } catch { }
if (-not $command) { exit 0 }

# THE SANCTIONED DOOR. Named first: a command that goes through it is allowed even though it stops processes.
if ($command -match 'vigie-process\.ps1') {
    exit 0
}

<#
    WHAT IS REFUSED, AND WHY EACH ONE.

    Stop-Process, taskkill, kill, pkill, killall  -- killing by name or by identifier, the gesture of 05/12.
    .Kill( and ::Kill(                            -- the same thing through .NET, which the above would miss.
    wsl --shutdown / wsl -t                       -- it kills everything running under Linux, which is the very
                                                     harm being prevented, and the owner forbids it besides.
    Get-Process ... | ... Stop                    -- covered by Stop-Process above, which is in the pipeline.
#>
$forbidden = @(
    @{ Pattern = '(?i)\bStop-Process\b';              Why = 'Stop-Process' }
    @{ Pattern = '(?i)\btaskkill\b';                  Why = 'taskkill' }
    @{ Pattern = '(?i)(^|[\s;|&(])kill\s';            Why = 'kill' }
    @{ Pattern = '(?i)\bpkill\b|\bkillall\b';         Why = 'pkill / killall' }
    @{ Pattern = '(?i)\.Kill\(|::Kill\(';             Why = 'Process.Kill()' }
    @{ Pattern = '(?i)wsl(\.exe)?\s+(--shutdown|-t\b|--terminate)'; Why = 'wsl --shutdown / --terminate' }
)
foreach ($rule in $forbidden) {
    if ($command -match $rule.Pattern) {
        $reason = "Refusé : « $($rule.Why) » tue des processus, et ceux du propriétaire ne se tuent pas. " +
                  "Le 05/12, quatorze sessions WSL ont été tuées sous ce prétexte, dont les siennes. " +
                  "Pour les processus de Vigie seuls : pwsh -File scripts/dev/vigie-process.ps1 -Action restart. " +
                  "Pour tout autre processus : le lui demander, en nommant ce qui tourne dedans, et le laisser faire."
        $answer = @{
            hookSpecificOutput = @{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = $reason
            }
        }
        $answer | ConvertTo-Json -Depth 5 -Compress
        exit 0
    }
}
exit 0
