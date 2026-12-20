# Captures the project in Microsoft Edge headless mode.
# Run from any PowerShell location: .\capture-screenshot.ps1
$ErrorActionPreference = "Stop"

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$htmlPath = Join-Path $projectDir "index.html"
$screenshotDir = Join-Path $projectDir "screenshots"
$screenshotPath = Join-Path $screenshotDir "login-form.png"

if (-not (Test-Path $htmlPath)) {
    throw "Could not find index.html at: $htmlPath"
}

$edgeCandidates = @(
    "$env:ProgramFiles(x86)\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe"
)
$edge = $edgeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $edge) {
    throw "Microsoft Edge was not found. Install Edge or capture the page manually with Win+Shift+S."
}

New-Item -ItemType Directory -Path $screenshotDir -Force | Out-Null
if (Test-Path $screenshotPath) { Remove-Item $screenshotPath -Force }

$fileUrl = ([System.Uri]$htmlPath).AbsoluteUri
$args = @(
    "--headless",
    "--disable-gpu",
    "--hide-scrollbars",
    "--window-size=1440,1000",
    "--force-device-scale-factor=1",
    "--virtual-time-budget=2500",
    "--screenshot=$screenshotPath",
    $fileUrl
)

$process = Start-Process -FilePath $edge -ArgumentList $args -Wait -PassThru
Start-Sleep -Milliseconds 500

if (-not (Test-Path $screenshotPath)) {
    throw "Screenshot was not created. Edge exit code: $($process.ExitCode)"
}

Write-Host "Screenshot saved to: $screenshotPath"
Write-Host "Review the image before committing it to GitHub."
