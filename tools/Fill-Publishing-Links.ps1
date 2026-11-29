$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$folder=Join-Path $root 'publishing'
$urls=Get-Content -LiteralPath (Join-Path $folder 'URLS.json') -Raw | ConvertFrom-Json
$output=Join-Path $folder 'filled'
New-Item -ItemType Directory -Force -Path $output | Out-Null
foreach ($name in @('Nexus-Description.bbcode','GitHub-Release.md')) {
    $text=Get-Content -LiteralPath (Join-Path $folder $name) -Raw
    foreach ($entry in $urls.PSObject.Properties) {
        if ($text.Contains($entry.Name)) {
            $uri=$null
            if (![Uri]::TryCreate([string]$entry.Value,[UriKind]::Absolute,[ref]$uri) -or $uri.Scheme -ne 'https') { throw "Set a valid HTTPS URL for $($entry.Name) in publishing/URLS.json." }
            $text=$text.Replace($entry.Name,[string]$entry.Value)
        }
    }
    [IO.File]::WriteAllText((Join-Path $output $name),$text,(New-Object Text.UTF8Encoding($false)))
}
Write-Host "Ready-to-paste copies: $output"
