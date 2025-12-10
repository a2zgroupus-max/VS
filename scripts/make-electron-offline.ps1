param(
    [Parameter(Mandatory=$true)]
    [string]$HtmlFile,

    [Parameter(Mandatory=$false)]
    [string]$AssetsDir = 'web/assets',

    [Parameter(Mandatory=$false)]
    [switch]$Backup,

    [Parameter(Mandatory=$false)]
    [switch]$Overwrite,

    [Parameter(Mandatory=$false)]
    [switch]$DryRun,

    [Parameter(Mandatory=$false)]
    [string]$BaseUrl,

    [Parameter(Mandatory=$false)]
    [switch]$AcceptAll
)

# Ensure HtmlFile exists
if (-not (Test-Path $HtmlFile)) { Write-Error "Html file not found: $HtmlFile"; exit 1 }

if ($Backup) {
    Copy-Item -Path $HtmlFile -Destination "$HtmlFile.bak" -Force
}

# Extract assets
Write-Host "Extracting assets to $AssetsDir" -ForegroundColor Cyan
$callParams = @{
    HtmlFile = $HtmlFile
    OutDir = $AssetsDir
}
if ($Overwrite) { $callParams.Overwrite = $true }
if ($DryRun) { $callParams.DryRun = $true }
    if ($BaseUrl) { $callParams.BaseUrl = $BaseUrl }
if ($AcceptAll) { $callParams.AcceptAll = $true }
& "$PSScriptRoot\extract-web-assets.ps1" @callParams

 # Rewrite index to local links
 $contents = Get-Content -Path $HtmlFile -Encoding UTF8 | Out-String
 $patterns = @(
     '(?:https?:)?//[^"''\s<>]+\.(?:css|woff|woff2|ttf|svg|js|png|jpg|jpeg|gif)'
 )
 $modified = $contents
 foreach ($p in $patterns) {
    $matches = [System.Text.RegularExpressions.Regex]::Matches($modified, $p, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($m in $matches) {
        $url = $m.Value
        $fileName = [System.IO.Path]::GetFileName($url)
        if (-not [string]::IsNullOrEmpty($fileName)) {
            $escapedUrl = [System.Text.RegularExpressions.Regex]::Escape($url)
            $modified = [System.Text.RegularExpressions.Regex]::Replace($modified, $escapedUrl, "assets/$fileName")
        }
    }
 }

# Write modded HTML into web/ dir for Electron
$outIndex = Join-Path (Split-Path $HtmlFile -Parent) 'index.offline.html'
$modified | Out-File -FilePath $outIndex -Encoding UTF8 -Force

Write-Host "Offline index updated: $outIndex" -ForegroundColor Green
Write-Host "You may now load the offline HTML via Electron or open it in a browser to test." -ForegroundColor Cyan
