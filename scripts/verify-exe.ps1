param(
    [Parameter(Mandatory=$true)]
    [string]$Url,

    [Parameter(Mandatory=$true)]
    [string]$OutFile,

    [Parameter(Mandatory=$false)]
    [switch]$AcceptAll
)

Write-Host "Downloading: $Url -> $OutFile" -ForegroundColor Cyan
try {
    Invoke-WebRequest -Uri $Url -OutFile $OutFile -UseBasicParsing -Verbose -ErrorAction Stop
} catch {
    Write-Host "Download failed: $_" -ForegroundColor Red
    if (-not $AcceptAll) { exit 1 }
}

# Verify header
$bytes = Get-Content -Path $OutFile -Encoding Byte -TotalCount 2
$hex = ($bytes | ForEach-Object { $_.ToString('X2') }) -join ' '
Write-Host "Header: $hex"

if ($hex -eq '4D 5A') {
    Write-Host "Looks like a valid PE header (MZ)." -ForegroundColor Green
} else {
    Write-Host "File does not look like a PE executable; first bytes: $hex" -ForegroundColor Yellow
    Write-Host "Content snapshot (first 256 bytes):" -ForegroundColor Yellow
    Get-Content -Path $OutFile -Encoding UTF8 -TotalCount 64 | Out-String | Write-Host
}

# Compute hash
Get-FileHash -Algorithm SHA256 -Path $OutFile | Format-Table

Write-Host "Done."
