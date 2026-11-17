# @author Florent HAZARD <f.hazard@sowapps.com>
# @rights: admin   -- writes the server account's own settings, which only an administrator may touch (D65)
<# An action: it SWITCHES THE STAGE TIMING of the computations on or off, for the account the server runs as.

   Intent: be able to learn where a computation spends its time WITHOUT a deployment, and to stop paying for it
   once the answer is in. On 17/11 the network probe took 1 232 ms from the developer's account and 15 621 ms run
   by the server: the journal gave the total and nothing else, and moving code on a guess is how a repository
   acquires changes nobody can justify.
   Why the server's own account and not the requester's: the computations run in the server's processes -- a
   worker, a watch -- and a setting read there is the one of the account that RUNS. Written in the requester's
   file it would be read by nobody, and the switch would look broken rather than misplaced.
   Usage: params.on = $true to switch it on, $false to switch it off. It takes effect on the computations started
   afterwards, each new process reading the switch once. #>
param([string]$Module, [hashtable]$Params)

$backend = Split-Path $PSScriptRoot -Parent
. (Join-Path $backend 'lib/common.ps1')

$on = $false
if ($Params -and $null -ne $Params.on) { $on = [bool]$Params.on }

# THE SERVER'S OWN FILE: Get-UserConfigPath without -Account answers for whoever runs, and here that is the
# server. Get-ParameterOverrides reads this same layer in the worker, for the same reason.
$path = Get-UserConfigPath -File 'parameters.local.json'
$over = Get-ParameterOverridesFrom -Path $path
if (-not $over.ContainsKey('debug')) { $over['debug'] = @{} }
if ($on) { $over['debug']['StageTiming'] = $true }
else {
    # OFF MEANS THE KEY GOES, not "false written down": a setting left behind is a setting that stops following
    # the module's default the day that default changes.
    $over['debug'].Remove('StageTiming')
    if ($over['debug'].Count -eq 0) { $over.Remove('debug') }
}
$tmp = "$path.tmp"
($over | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath $tmp -Encoding UTF8
Move-Item -LiteralPath $tmp -Destination $path -Force

Write-Log -Backend $backend -Name 'diag' -Message (Get-Label 'diag-stage-timing.chronometrage' $(if ($on) { 'actif' } else { 'arrete' }))

[pscustomobject]@{
    ok      = $true
    on      = $on
    account = (Get-UserConfigDir)
    note    = (Get-Label 'diag-stage-timing.prend-effet')
}
