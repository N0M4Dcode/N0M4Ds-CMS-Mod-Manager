[CmdletBinding()]
param([switch]$NonInteractive)
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath($PSScriptRoot).TrimEnd('\')
$backup = Join-Path $root 'N0M4DBackup'
$marker = Join-Path $backup 'manager-install.json'
if (!(Test-Path -LiteralPath $marker)) { throw 'Run N0M4D-Uninstall.cmd in the Steam game folder.' }
if (@(Get-Process CableManagementSim -ErrorAction SilentlyContinue).Count) { throw 'Close the game first.' }
$state = Get-Content -LiteralPath $marker -Raw | ConvertFrom-Json
if ($state.product -ne 'N0M4D CMS Mod Manager Steam') { throw 'Unrecognised installation.' }
$original = Join-Path $backup 'CableManagementSim.original.pck'
$live = Join-Path $root 'CableManagementSim.pck'
$override = Join-Path $root 'override.cfg'
if ((Get-FileHash -LiteralPath $original).Hash -ne '27C9011F501FB21C5DF2CD92A4C741C28A0FD6DFF4B92A0A87043CE973955D23') { throw 'Original backup hash mismatch. Nothing restored.' }
if ((Get-FileHash -LiteralPath $live).Hash -ne $state.installed_pck_sha256) { throw 'Game changed since installation. Do not restore an older PCK over a Steam update. See the update recovery instructions.' }
if ((Get-FileHash -LiteralPath $override).Hash -ne $state.override_sha256) { throw 'override.cfg changed. Resolve the conflict before uninstalling.' }
Write-Host 'Restores the original game PCK and removes the mod autoload. Saves, mods and backups are kept.'
if (!$NonInteractive -and (Read-Host 'Type REMOVE to continue') -cne 'REMOVE') { return }
$lock = [IO.File]::Open((Join-Path $backup 'install.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
    $rollback = Join-Path $backup ('uninstall-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $rollback | Out-Null
    foreach ($name in @('CableManagementSim.pck','override.cfg')) { Copy-Item -LiteralPath (Join-Path $root $name) -Destination $rollback }
    Copy-Item -LiteralPath $marker -Destination $rollback
    try {
        Copy-Item -LiteralPath $original -Destination $live -Force
        if ((Get-FileHash -LiteralPath $live).Hash -ne (Get-FileHash -LiteralPath $original).Hash) { throw 'Restore verification failed.' }
        Remove-Item -LiteralPath $override
        Remove-Item -LiteralPath $marker
    } catch {
        foreach ($name in @('CableManagementSim.pck','override.cfg')) { Copy-Item -LiteralPath (Join-Path $rollback $name) -Destination (Join-Path $root $name) -Force }
        Copy-Item -LiteralPath (Join-Path $rollback 'manager-install.json') -Destination $marker -Force
        throw
    }
    Write-Host 'Uninstalled. Steam Play now runs the original game. No saves were restored or deleted.'
} finally { $lock.Dispose() }
