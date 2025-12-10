# Simple test harness for extract-web-assets.ps1
param()

$script = Join-Path -Path $PSScriptRoot -ChildPath '..\..\scripts\extract-web-assets.ps1'
$sampleHtml = Join-Path -Path $PSScriptRoot -ChildPath '..\sample1.html'
$outDir = Join-Path -Path $PSScriptRoot -ChildPath '..\out'
if (Test-Path $outDir) { Remove-Item -Path $outDir -Recurse -Force }

Write-Host "Running extract-web-assets DryRun test..."
$output = & $script -HtmlFile $sampleHtml -OutDir $outDir -DryRun -Verbose 2>&1

if ($output -notmatch 'Would download: https://cdn.example.com/style.css') { throw 'Style link not detected' }
if ($output -notmatch 'Would download: https://cdn.example.com/lib.js') { throw 'Lib script not detected' }
if ($output -notmatch 'Would download: https://cdn.example.com/image.png') { throw 'Image not detected' }

Write-Host 'extract-web-assets DryRun: OK' -ForegroundColor Green
exit 0
