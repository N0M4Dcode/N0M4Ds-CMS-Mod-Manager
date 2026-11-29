param([string]$Destination)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
if (!$Destination) { $Destination=Join-Path (Split-Path $root -Parent) 'downloads' }
$Destination=[IO.Path]::GetFullPath($Destination)
if ($Destination.StartsWith($root+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Archives must be outside the repository.' }
foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -File) {
    if ($file.Extension -in @('.pck','.exe','.dll','.gdc','.bak') -or $file.Name -match '^save_slot_|^project\.godot$') { throw "Private/game file in public source: $($file.FullName)" }
}
$recipe=Get-Content -LiteralPath (Join-Path $root 'package/payload/patches.json') -Raw | ConvertFrom-Json
if ($recipe.file -contains 'scripts/core/steam_manager.gd') { throw 'Steam manager patch must never enter the public release.' }
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'LICENSE.txt') -Destination (Join-Path $root 'package/LICENSE.txt') -Force
$files=@{
    'N0M4D-CMS-Mod-Manager-0.3.0-alpha-Steam.zip' = (Join-Path $root 'package/*')
    'N0M4D-CMS-Mod-Manager-0.3.0-alpha-GitHub.zip' = (Join-Path $root '*')
    'N0M4D-CMS-Mod-Manager-0.3.0-alpha-Wiki.zip' = (Join-Path $root 'wiki/*')
}
$checks=@()
foreach ($name in ($files.Keys | Sort-Object)) {
    $target=Join-Path $Destination $name
    Compress-Archive -Path $files[$name] -DestinationPath $target -Force
    $checks+=((Get-FileHash -LiteralPath $target).Hash.ToLower()+'  '+$name)
}
[IO.File]::WriteAllLines((Join-Path $Destination 'SHA256SUMS.txt'),$checks,(New-Object Text.UTF8Encoding($false)))
Write-Host "Archives and checksums: $Destination"
