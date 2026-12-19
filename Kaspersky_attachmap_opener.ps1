<#
.SYNOPSIS
    Shows the Kaspersky cyberthreat map full screen until the mouse moves.
.DESCRIPTION
    Meant to be started by a Windows Task Scheduler "On idle" trigger, so it
    acts like a screen saver. Opens the map in Microsoft Edge kiosk mode with
    its own temporary profile, checks the mouse position every PollSeconds,
    and closes that Edge window as soon as the mouse moves.

    Earlier versions used Internet Explorer, which Microsoft retired in 2022,
    and closed every iexplore process on the computer.
.PARAMETER Url
    Page to show. Defaults to the Kaspersky cyberthreat real-time map.
.PARAMETER PollSeconds
    How often to check whether the mouse has moved.
.EXAMPLE
    .\Kaspersky_attachmap_opener.ps1
#>
param(
    [ValidatePattern('^https://')]
    [string]$Url = 'https://cybermap.kaspersky.com/',

    [ValidateRange(1, 60)]
    [int]$PollSeconds = 1
)

Add-Type -AssemblyName System.Windows.Forms

# A separate profile folder makes Edge start its own process, so only this
# window is closed later, not the user's normal browser.
$profileDir = Join-Path $env:TEMP 'KasperskyMapScreensaver'

try {
    $edge = Start-Process -FilePath 'msedge.exe' -PassThru -ErrorAction Stop -ArgumentList @(
        "--kiosk `"$Url`"",
        '--edge-kiosk-type=fullscreen',
        '--no-first-run',
        "--user-data-dir=`"$profileDir`""
    )
}
catch {
    Write-Error "Could not start Microsoft Edge: $($_.Exception.Message)"
    exit 1
}

Write-Output "Map started. Waiting for mouse movement..."
$start = [System.Windows.Forms.Cursor]::Position

try {
    while (-not $edge.HasExited) {
        Start-Sleep -Seconds $PollSeconds
        $now = [System.Windows.Forms.Cursor]::Position
        if ($now.X -ne $start.X -or $now.Y -ne $start.Y) {
            Write-Output "Mouse moved. Closing the map."
            break
        }
    }
}
finally {
    # Close only the Edge process this script started (its child processes exit with it)
    if (-not $edge.HasExited) {
        Stop-Process -Id $edge.Id -ErrorAction SilentlyContinue
    }
}
