# @author Florent HAZARD <f.hazard@sowapps.com>
# @layer: subject
# @uses: paths, store, var
<#
    Intent: WHEN DID SOMEONE LAST LOOK? One moment, written by the door the panel comes through, read by whoever
    needs to know that nobody is watching.

    It does NOT decide what gets computed. The server relieves because it watches, not because someone is looking
    (D124), and that stays true: a computation whose pace is relaxed here still has a pace. What this answers is a
    narrower question -- how FRESH a card needs to be when no card is on screen -- and the answer is "less".

    Why the state route and not /health: the panel asks /health every fifteen seconds and the client app every
    eight, so /health never goes quiet while a session is open, which says nothing about anyone looking. The state
    route is asked when a panel actually reads the cards.

    Usage: Set-PanelSeen from the routes that serve cards; Get-PanelSeen from whoever asks the question. The write
    is throttled, so a panel polling every few seconds does not write every few seconds.
#>

function Get-PanelSeenPath {
    param([string]$Backend = (Get-BackendRoot))
    return (Get-VarPath -Backend $Backend -Kind 'run' -File 'panel.json')
}

function Get-PanelSeen {
    param([string]$Backend = (Get-BackendRoot))
    $p = Get-PanelSeenPath -Backend $Backend
    if (-not (Test-PathSafe $p)) { return $null }
    try {
        $j = Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $j.at) { return $null }
        return [datetime]([long]$j.at)
    } catch { return $null }
}

# THROTTLED, because this sits on a route the panel calls in a loop. Thirty seconds of resolution is far finer
# than the question needs -- "has anybody looked in the last ten minutes?" -- and the write then happens at most
# twice a minute instead of at every read of the cards.
function Set-PanelSeen {
    param([string]$Backend = (Get-BackendRoot))
    $nowUtc = [datetime]::UtcNow
    $seen = Get-PanelSeen -Backend $Backend
    if ($seen -and ($nowUtc - $seen).TotalSeconds -lt 30) { return }
    try { $null = Update-StateJson -Path (Get-PanelSeenPath -Backend $Backend) -Set @{ at = $nowUtc.Ticks } } catch { }
}
