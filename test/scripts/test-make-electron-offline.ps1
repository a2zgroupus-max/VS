# Test for make-electron-offline rewrite behavior
param()

$script = Join-Path -Path $PSScriptRoot -ChildPath '..\..\scripts\make-electron-offline.ps1'
$sampleHtml = Join-Path -Path $PSScriptRoot -ChildPath '..\sample1.html'
$outDir = Join-Path -Path $PSScriptRoot -ChildPath '..\out'
if (Test-Path $outDir) { Remove-Item -Path $outDir -Recurse -Force }

Write-Host "Running make-electron-offline DryRun test..."
# Run with AcceptAll to avoid errors and DryRun to avoid downloads
& $script -HtmlFile $sampleHtml -AssetsDir $outDir -DryRun -AcceptAll -Verbose

$offline = Join-Path -Path (Split-Path -Parent $sampleHtml) -ChildPath 'index.offline.html'
if (-not (Test-Path $offline)) { throw 'index.offline.html not created' }
$contents = Get-Content -Path $offline -Raw
if ($contents -notmatch 'assets/style.css') { throw 'style not rewritten' }
if ($contents -notmatch 'assets/lib.js') { throw 'lib not rewritten' }
if ($contents -notmatch 'assets/image.png') { throw 'image not rewritten' }

Write-Host 'make-electron-offline rewrite: OK' -ForegroundColor Green
exit 0
