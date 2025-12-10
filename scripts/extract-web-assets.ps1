param(
    [Parameter(Mandatory=$true)]
    [string]$HtmlFile,

    [Parameter(Mandatory=$false)]
    [string]$OutDir = "web/assets",

    [Parameter(Mandatory=$false)]
    [switch]$Overwrite,

    [Parameter(Mandatory=$false)]
    [switch]$DryRun,

    [Parameter(Mandatory=$false)]
    [string]$BaseUrl,

    [Parameter(Mandatory=$false)]
    [switch]$AcceptAll
)

if (-not (Test-Path $HtmlFile)) {
    Write-Error "File does not exist: $HtmlFile"
    if (-not $AcceptAll) { exit 1 }
    Write-Host "Continuing because AcceptAll is set..." -ForegroundColor Yellow
}

if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }

$contents = Get-Content -Path $HtmlFile -Encoding UTF8 | Out-String

# Find http(s) links for resources (css/js/png/jpg/svg etc) -- support single/double quotes and protocol-relative URLs
$urls = New-Object 'System.Collections.Generic.HashSet[string]'
$patterns = @(
    '(?:https?:)?//[^"''\s<>]+\.(?:css|woff|woff2|ttf|svg|js|png|jpg|jpeg|gif)'
)
foreach ($p in $patterns) {
    $matches = [System.Text.RegularExpressions.Regex]::Matches($contents, $p, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($m in $matches) {
        $url = $m.Value
        if ($url.StartsWith('//')) { $url = 'https:' + $url }
        if ($url.StartsWith('http://') -or $url.StartsWith('https://')) {
            [void]$urls.Add($url)
        }
    }
}

if ($urls.Count -eq 0) {
    Write-Host "No matching assets found (CDN or direct) in the HTML snapshot." -ForegroundColor Yellow
    # continue, as href/src attribute extraction may still find local/relative assets
}

Write-Host "Found $($urls.Count) asset URLs. Downloading to $OutDir" -ForegroundColor Cyan

foreach ($url in $urls) {
    $filename = Split-Path $url -Leaf
    $dest = Join-Path $OutDir $filename
    if ($DryRun) {
        Write-Host "[DryRun] Would download: $url -> $dest" -ForegroundColor Cyan
        continue
    }
    Write-Host "Downloading $url -> $dest"
    try {
        # If file exists and Overwrite not requested, try HEAD to determine if content changed
        if (Test-Path $dest -and -not $Overwrite) {
            try {
                $head = Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing -ErrorAction Stop
            } catch {
                # If HEAD fails, fall back to downloading unless AcceptAll set
                Write-Host ("HEAD request failed for {0}: {1}" -f $url, $_) -ForegroundColor Yellow
                if (-not $AcceptAll) { throw }
                # If AcceptAll, assume we should attempt download
            }
            # Compare Content-Length header if available
            if ($head -and $head.Headers['Content-Length']) {
                $remoteLen = [int64]$head.Headers['Content-Length']
                $localLen = (Get-Item $dest).Length
                if ($remoteLen -eq $localLen) {
                    Write-Host "Skipping download; local file size matches remote (Content-Length): $dest" -ForegroundColor DarkYellow
                    continue
                }
            }

            # Compare ETag header if available
            if ($head -and $head.Headers['ETag']) {
                $etag = $head.Headers['ETag']
                $etagFile = "$dest.etag"
                if (Test-Path $etagFile) {
                    $prev = Get-Content -Path $etagFile -Raw
                    if ($prev -eq $etag) {
                        Write-Host "Skipping download; ETag matches existing: $dest" -ForegroundColor DarkYellow
                        continue
                    }
                }
            }
        }

        # Perform download and update ETag file if present
        Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -ErrorAction Stop
        try {
            if ($head -and $head.Headers['ETag']) {
                $etag = $head.Headers['ETag']
                $etagFile = "$dest.etag"
                Set-Content -Path $etagFile -Value $etag -Encoding ASCII -Force
            }
        } catch { }
    } catch {
        Write-Host ("Failed to download {0}: {1}" -f $url, $_) -ForegroundColor Red
        if (-not $AcceptAll) { throw }
    }
}

# Resolve relative href/src attributes using BaseUrl (if provided) or copy local files
$attrPatterns = @( 
    'href\s*=\s*"([^"]+)"',
    "href\s*=\s*'([^']+)'",
    'src\s*=\s*"([^"]+)"',
    "src\s*=\s*'([^']+)'"
)
foreach ($p in $attrPatterns) {
    $attrMatches = [System.Text.RegularExpressions.Regex]::Matches($contents, $p, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($m in $attrMatches) {
    $val = $m.Groups[1].Value
    if ([string]::IsNullOrWhiteSpace($val)) { continue }
    # Skip already-captured remote URLs and data/anchors
    if ($val.StartsWith('http://') -or $val.StartsWith('https://') -or $val.StartsWith('//') -or $val.StartsWith('data:') -or $val.StartsWith('mailto:') -or $val.StartsWith('javascript:') -or $val.StartsWith('#')) { continue }
    # If we can resolve via BaseUrl, add to list as absolute URL
    if ($BaseUrl) {
        try {
            $baseUri = [System.Uri]::new($BaseUrl)
            $resolved = [System.Uri]::new($baseUri, $val).AbsoluteUri
            if ($resolved) { [void]$urls.Add($resolved) }
        } catch {
            Write-Host ("Failed to resolve {0} against base {1}: {2}" -f $val, $BaseUrl, $_) -ForegroundColor Yellow
        }
    } else {
        # No BaseUrl: try to treat $val as a local path relative to the HTML file
        $htmlDir = Split-Path -Parent $HtmlFile
        if ($val.StartsWith('/')) {
            # Treat leading / as site root relative; use html dir as base and trim leading '/'
            $candidate = Join-Path $htmlDir $val.TrimStart('/')
        } else {
            $candidate = Join-Path $htmlDir $val
        }
        # Normalize: if candidate contains .. segments, get full path
        try { $candidateFull = Resolve-Path -LiteralPath $candidate -ErrorAction Stop; $candidatePath = $candidateFull.Path } catch { $candidatePath = $candidate }
        if (Test-Path $candidatePath) {
            # Copy the file to OutDir if not DryRun; add to set as file:// URL so later steps show it's present
            $fn = Split-Path $candidatePath -Leaf
            $destLocal = Join-Path $OutDir $fn
            if ($DryRun) {
                Write-Host "[DryRun] Would copy local asset: $candidatePath -> $destLocal" -ForegroundColor Cyan
            } else {
                Copy-Item -Path $candidatePath -Destination $destLocal -Force
            }
            [void]$urls.Add((New-Object System.Uri($candidatePath)).AbsoluteUri)
        }
    }
    }
}

Write-Host "All downloads attempted. You may want to update web/index.html to point to local assets in $OutDir."; exit 0
