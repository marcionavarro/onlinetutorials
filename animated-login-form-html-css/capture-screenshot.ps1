# Captures the project using Microsoft Edge or Google Chrome in headless mode.
# Run from the project folder: .\capture-screenshot.ps1
$ErrorActionPreference = "Stop"

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$htmlPath = Join-Path $projectDir "index.html"
$screenshotDir = Join-Path $projectDir "screenshots"
$screenshotPath = Join-Path $screenshotDir "login-form.png"

if (-not (Test-Path $htmlPath)) {
    throw "Could not find index.html at: $htmlPath"
}

# Check common install locations first, then PATH and Windows App Paths registry.
$browserCandidates = @(
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)
$browser = $browserCandidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

if (-not $browser) {
    foreach ($commandName in @("msedge.exe", "chrome.exe")) {
        $command = Get-Command $commandName -ErrorAction SilentlyContinue
        if ($command) { $browser = $command.Source; break }
    }
}

if (-not $browser) {
    foreach ($key in @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe",
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe"
    )) {
        try {
            $candidate = (Get-Item $key -ErrorAction Stop).GetValue("")
            if ($candidate -and (Test-Path $candidate)) { $browser = $candidate; break }
        } catch { }
    }
}

if (-not $browser) {
    throw "Could not find Microsoft Edge or Google Chrome. Install one of these browsers, or capture manually with Win+Shift+S."
}

New-Item -ItemType Directory -Path $screenshotDir -Force | Out-Null
if (Test-Path $screenshotPath) { Remove-Item $screenshotPath -Force }

$fileUrl = ([System.Uri]$htmlPath).AbsoluteUri
$browserArgs = @(
    "--headless",
    "--disable-gpu",
    "--hide-scrollbars",
    "--window-size=1440,1000",
    "--force-device-scale-factor=1",
    "--virtual-time-budget=3000",
    "--screenshot=$screenshotPath",
    $fileUrl
)

Write-Host "Browser found: $browser"
$process = Start-Process -FilePath $browser -ArgumentList $browserArgs -Wait -PassThru
Start-Sleep -Milliseconds 500

if (-not (Test-Path $screenshotPath)) {
    throw "Screenshot was not created. Browser exit code: $($process.ExitCode)"
}

Write-Host "Screenshot saved to: $screenshotPath"
Write-Host "Open the PNG to review it before committing."
