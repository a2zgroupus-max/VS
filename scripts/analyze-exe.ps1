param(
    [Parameter(Mandatory=$true)]
    [string]$ExePath
)

if (-not (Test-Path $ExePath)) {
    Write-Error "File does not exist: $ExePath"
    exit 1
}

Write-Host "Analyzing: $ExePath" -ForegroundColor Cyan

# Basic header check
$bytesStart = Get-Content -Path $ExePath -Encoding Byte -TotalCount 64
$headerHex = (($bytesStart | ForEach-Object { $_.ToString('X2') })) -join ' '
Write-Host "First 64 bytes: $headerHex" -ForegroundColor Yellow

if ($headerHex.StartsWith('4D 5A')) {
    Write-Host "Header indicates a PE executable (MZ)" -ForegroundColor Green
} else {
    Write-Host "Header does not indicate a PE executable." -ForegroundColor Red
}

# Search for common .NET markers
$sampleBytes = Get-Content -Path $ExePath -Encoding Byte -TotalCount 4096
$sampleText = (($sampleBytes | ForEach-Object { $_.ToString('X2') })) -join ' '
$contiguous = [System.Text.Encoding]::ASCII.GetString($sampleBytes)

$markers = @('mscoree', 'mscorlib', 'mscorlib.dll', 'msil', 'CLR', 'COMIMAGE')
$foundMarkers = @()
foreach ($m in $markers) {
    if ($contiguous.IndexOf($m, [StringComparison]::InvariantCultureIgnoreCase) -ge 0) {
        $foundMarkers += $m
    }
}

if ($foundMarkers.Count -gt 0) {
    Write-Host "Likely a .NET assembly; found markers: $($foundMarkers -join ', ')" -ForegroundColor Green
} else {
    Write-Host "No obvious .NET markers found in the first 4KB." -ForegroundColor Yellow
}

# Print short text snippet to help identify error pages
try {
    $textSnippet = Get-Content -Path $ExePath -Encoding UTF8 -TotalCount 64 -ErrorAction Stop | Out-String
    if ($textSnippet -match '<!DOCTYPE|<html|<head|<title' ) {
        Write-Host "File seems to contain HTML (download may have been an error page)." -ForegroundColor Yellow
        Write-Host "--- HTML snippet ---"
        Write-Host $textSnippet
    }
} catch { }

Write-Host "Analysis complete." -ForegroundColor Cyan
