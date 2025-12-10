param(
    [Parameter(Mandatory=$false)]
    [string]$ExeUrl,

    [Parameter(Mandatory=$false)]
    [string]$ExeLocal = "$env:USERPROFILE\Downloads\A2Z Discharge Creator.exe",

    [Parameter(Mandatory=$false)]
    [string]$HtmlOut = 'web/index.html',

    [Parameter(Mandatory=$false)]
    [string]$AssetsDir = 'web/assets',

    [Parameter(Mandatory=$false)]
    [string]$BaseUrl,

    [Parameter(Mandatory=$false)]
    [switch]$Overwrite,

    [Parameter(Mandatory=$false)]
    [switch]$DryRun,

    [Parameter(Mandatory=$false)]
    [switch]$AcceptAll,

    [Parameter(Mandatory=$false)]
    [switch]$AutoSave,

    [Parameter(Mandatory=$false)]
    [switch]$RunElectron
)

function Log([string]$m) { Write-Host $m -ForegroundColor Cyan }

Log "Starting full automation: verify/download -> restore -> extract -> offline package"

if ($ExeUrl) {
    Log "Verifying and downloading EXE from $ExeUrl -> $ExeLocal"
    $verifyParams = @{ Url = $ExeUrl; OutFile = $ExeLocal }
    if ($AcceptAll) { $verifyParams.AcceptAll = $true }
    & "$PSScriptRoot\verify-exe.ps1" @verifyParams
    if ($LASTEXITCODE -ne 0 -and -not $AcceptAll) { throw 'verify-exe failed' }
}

if (Test-Path $ExeLocal) {
    Log "Restoring HTML content from $ExeLocal -> $HtmlOut"
    $restoreParams = @{ ExeFile = $ExeLocal; OutHtml = $HtmlOut }
    if ($AcceptAll) { $restoreParams.AcceptAll = $true }
    & "$PSScriptRoot\restore-html-from-exe.ps1" @restoreParams
    if ($LASTEXITCODE -ne 0 -and -not $AcceptAll) { throw 'restore-html failed' }
} else {
    Log "EXE not found locally at $ExeLocal; skipping restore. If you supplied HtmlOut already, continue." -ForegroundColor Yellow
}

Log "Creating offline package: copying assets and rewriting HTML"
$pkgParams = @{ HtmlFile = $HtmlOut; AssetsDir = $AssetsDir }
if ($Overwrite) { $pkgParams.Overwrite = $true }
if ($DryRun) { $pkgParams.DryRun = $true }
if ($AcceptAll) { $pkgParams.AcceptAll = $true }
if ($BaseUrl) { $pkgParams.BaseUrl = $BaseUrl }
& "$PSScriptRoot\make-electron-offline.ps1" @pkgParams

Log "Done. If DryRun was not used, offline HTML is at: $(Split-Path -Parent $HtmlOut)\index.offline.html"
if ($RunElectron) {
    if ($AutoSave) { $env:AUTO_SAVE = 'true' }
    Write-Host "Starting electron app in $((Join-Path $PSScriptRoot '..\\electron'))..." -ForegroundColor Cyan
    $npmCmd = Get-Command npm -ErrorAction SilentlyContinue
    if (-not $npmCmd) { Write-Host "npm not found; cannot auto-start Electron. Please run 'npm start' in electron/ manually." -ForegroundColor Yellow }
    else {
        Push-Location (Join-Path $PSScriptRoot '..\\electron')
        $psCmd = "`$env:AUTO_SAVE='$($AutoSave -ne $null)'; npm start"
        Start-Process -FilePath 'powershell' -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-Command',$psCmd -NoNewWindow
        Pop-Location
    }
}
exit 0
