param(
    [Parameter(Mandatory=$true)]
    [string]$ExeFile,

    [Parameter(Mandatory=$false)]
    [string]$OutHtml = 'web/index.html',

    [Parameter(Mandatory=$false)]
    [switch]$AcceptAll
)

if (-not (Test-Path $ExeFile)) { Write-Error "EXE/HTML file not found: $ExeFile"; if (-not $AcceptAll) { exit 1 } }

if (-not (Test-Path (Split-Path $OutHtml -Parent))) { New-Item -ItemType Directory -Path (Split-Path $OutHtml -Parent) -Force | Out-Null }

Write-Host "Reading HTML content from $ExeFile and writing to $OutHtml" -ForegroundColor Cyan

try {
    $content = Get-Content -Path $ExeFile -Encoding UTF8 -ErrorAction Stop | Out-String
    $content | Out-File -FilePath $OutHtml -Encoding UTF8 -Force
    Write-Host "Wrote $OutHtml" -ForegroundColor Green
} catch {
    Write-Error "Failed to read or write: $_"
    if (-not $AcceptAll) { exit 1 }
}

Write-Host "Done. Use scripts/extract-web-assets.ps1 -HtmlFile $OutHtml to download assets" -ForegroundColor Cyan
