param(
    [Parameter(Mandatory=$true)]
    [string]$ExePath,

    [Parameter(Mandatory=$false)]
    [string]$OutDir = "./decompiled"
)

if (-not (Test-Path $ExePath)) {
    Write-Error "File does not exist: $ExePath"
    exit 1
}

# Ensure output dir exists
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
$OutDir = (Resolve-Path -Path $OutDir -ErrorAction Stop).ProviderPath

# Check if ilspycmd is available
if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Error "The 'dotnet' SDK is required to continue but was not found in PATH. Please install the .NET SDK and re-run this script: https://aka.ms/dotnet/download"; exit 1
}

$ilspyCmd = Get-Command ilspycmd -ErrorAction SilentlyContinue
if (-not $ilspyCmd) {
    Write-Host "ilspycmd not found; attempting to install as a .NET global tool" -ForegroundColor Yellow
    try {
        & dotnet tool install --global ilspycmd -ErrorAction Stop
    } catch {
        Write-Error "Failed to install ilspycmd. Please install it manually: 'dotnet tool install --global ilspycmd'"; exit 1
    }
    # Update session PATH to include the dotnet tool path
    $userToolPath = Join-Path $env:USERPROFILE ".dotnet\tools"
    if (-not ($env:PATH -split ';' | Where-Object { $_ -eq $userToolPath })) {
        $env:PATH = $env:PATH + ";$userToolPath"
    }
}

Write-Host "Decompiling $ExePath -> $OutDir" -ForegroundColor Cyan

try {
    & ilspycmd -o $OutDir $ExePath
    Write-Host "Decompilation completed; output at: $OutDir" -ForegroundColor Green
} catch {
    Write-Error "Decompilation failed: $_"
    exit 1
}
