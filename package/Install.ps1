[CmdletBinding()]
param([string]$GamePath, [string]$GdreArchive, [switch]$NonInteractive)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
$Version = '0.3.0-alpha'
$PckHash = '27C9011F501FB21C5DF2CD92A4C741C28A0FD6DFF4B92A0A87043CE973955D23'
$ExeHash = '4E23BA35DCAD931B7C85975D3674067BA6FE02AD3EDDB1FF63E50DA5D65EBC27'
$ToolHash = 'AF24C563EEE501EFFB194D83595DE64696C32547B2246034DBFB891A24BFA0AD'
$ToolUrl = 'https://github.com/GDRETools/gdsdecomp/releases/download/v2.7.4/GDRE_tools-v2.7.4-windows.zip'
$Utf8 = New-Object System.Text.UTF8Encoding($false)
$Stage = $null
$Lock = $null
$Committed = $false
function Write-Utf8([string]$Path, [string]$Text) {
    [IO.File]::WriteAllText($Path, $Text, $Utf8)
}
function Assert-Hash([string]$Path, [string]$Expected, [string]$Label) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { throw "$Label is missing: $Path" }
    if ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Expected) {
        throw "$Label does not match the supported release. Installation stopped; no game files were changed."
    }
}
function Find-Game {
    $steamRoots = @()
    try { $steamRoots += (Get-ItemProperty 'HKCU:\Software\Valve\Steam').SteamPath } catch {}
    $steamRoots += (Join-Path ${env:ProgramFiles(x86)} 'Steam')
    foreach ($steam in @($steamRoots | Where-Object { $_ } | Select-Object -Unique)) {
        $libraries = @($steam)
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($match in [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"')) {
                $libraries += $match.Groups[1].Value.Replace('\\','\')
            }
        }
        foreach ($library in $libraries) {
            $manifest = Join-Path $library 'steamapps\appmanifest_5318160.acf'
            if (Test-Path -LiteralPath $manifest) {
                $match = [regex]::Match([IO.File]::ReadAllText($manifest), '"installdir"\s+"([^"]+)"')
                if ($match.Success) {
                    $candidate = Join-Path (Join-Path $library 'steamapps\common') $match.Groups[1].Value
                    if (Test-Path -LiteralPath (Join-Path $candidate 'CableManagementSim.pck')) { return $candidate }
                }
            }
        }
    }
    return $null
}
function Invoke-Gdre([string[]]$Arguments, [string]$LogName) {
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $script:Gdre
    foreach ($argument in $Arguments) { if ($argument.Contains('"')) { throw 'Unexpected quote in tool argument.' } }
    $info.Arguments = (@('--headless') + $Arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.EnvironmentVariables['APPDATA'] = Join-Path $Stage 'tool-profile'
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $info
    [void]$process.Start()
    $out = $process.StandardOutput.ReadToEndAsync()
    $err = $process.StandardError.ReadToEndAsync()
    $start = Get-Date
    while (!$process.WaitForExit(1000)) {
        if (((Get-Date) - $start).TotalMinutes -gt 10) {
            $process.Kill()
            throw "Recovery tool timed out during $LogName."
        }
    }
    $text = $out.Result + $err.Result
    Write-Utf8 (Join-Path $Stage ($LogName + '.log')) $text
    if ($process.ExitCode -ne 0) { throw "Recovery tool failed during $LogName. See $Stage\$LogName.log" }
}

try {
    Write-Host "N0M4D's CMS Mod Manager $Version - Steam edition"
    if (!$GamePath) { $GamePath = Find-Game }
    if (!$GamePath -and !$NonInteractive) { $GamePath = Read-Host 'Steam > Manage > Browse local files: paste the game folder' }
    if (!$GamePath) { throw 'Game not found. Supply -GamePath with the Steam game directory.' }
    $GamePath = [IO.Path]::GetFullPath($GamePath.Trim('"')).TrimEnd('\')
    if (@(Get-Process CableManagementSim -ErrorAction SilentlyContinue).Count) { throw 'Close Cable Management Simulator first.' }
    Assert-Hash (Join-Path $GamePath 'CableManagementSim.exe') $ExeHash 'Game executable'
    $live = Join-Path $GamePath 'CableManagementSim.pck'
    $override = Join-Path $GamePath 'override.cfg'
    $backup = Join-Path $GamePath 'N0M4DBackup'
    $marker = Join-Path $backup 'manager-install.json'
    $OriginalPck = $live
    $state = $null
    if (Test-Path -LiteralPath $marker) {
        $state = Get-Content -LiteralPath $marker -Raw | ConvertFrom-Json
        if ($state.product -ne 'N0M4D CMS Mod Manager Steam') { throw 'Unrecognised installation marker.' }
        $currentHash = (Get-FileHash -LiteralPath $live).Hash
        if ($currentHash -ne $state.installed_pck_sha256 -and $currentHash -ne $PckHash) {
            throw 'Steam installed a different build or another mod changed the PCK. A compatible manager update is required; see update recovery instructions.'
        }
        if ($currentHash -eq $PckHash) { Write-Host 'Steam restored the supported original game. Repairing the mod installation...' }
        Assert-Hash $override $state.override_sha256 'Installed override.cfg'
        $OriginalPck = Join-Path $backup 'CableManagementSim.original.pck'
    } elseif (Test-Path -LiteralPath $override) {
        throw 'An existing override.cfg belongs to another setup. Back it up and resolve the conflict before installing.'
    }
    Assert-Hash $OriginalPck $PckHash 'Original game PCK (Steam build 26908361)'
    if (Test-Path -LiteralPath $backup) {
        if ((Get-Item -LiteralPath $backup).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Backup folder must not be a directory link.' }
    }
    New-Item -ItemType Directory -Force -Path $backup | Out-Null
    $Lock = [IO.File]::Open((Join-Path $backup 'install.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    $Stage = Join-Path $backup ('setup-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,6))
    New-Item -ItemType Directory -Path $Stage | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Stage 'tool-profile') | Out-Null
    $pristine = Join-Path $backup 'CableManagementSim.original.pck'
    if (Test-Path -LiteralPath $pristine) { Assert-Hash $pristine $PckHash 'Preserved original PCK' }
    else { Copy-Item -LiteralPath $OriginalPck -Destination $pristine }
    $OriginalPck = $pristine
    $archive = Join-Path $Stage 'gdre.zip'
    if ($GdreArchive) {
        Copy-Item -LiteralPath $GdreArchive -Destination $archive
    } else {
        Write-Host 'Downloading the verified GDRE Tools dependency from its official GitHub release...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -UseBasicParsing -Uri $ToolUrl -OutFile $archive
    }
    Assert-Hash $archive $ToolHash 'GDRE Tools v2.7.4 Windows archive'
    Expand-Archive -LiteralPath $archive -DestinationPath (Join-Path $Stage 'tools')
    $script:Gdre = (Get-ChildItem -LiteralPath (Join-Path $Stage 'tools') -Recurse -Filter gdre_tools.exe | Select-Object -First 1).FullName
    $recovered = Join-Path $Stage 'recovered'
    Write-Host 'Preparing scripts from your own game copy...'
    Invoke-Gdre @(('--recover=' + $OriginalPck), '--scripts-only', ('--output=' + $recovered)) 'recover'
    $patchRoot = Join-Path $Stage 'patch'
    New-Item -ItemType Directory -Path $patchRoot | Out-Null
    $patchArguments = @()
    $recipe = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'payload\patches.json') -Raw | ConvertFrom-Json
    foreach ($item in $recipe) {
        if ($item.file -match '\.\.|^[\\/]' -or $item.file -notmatch '^scripts/.+\.gd$') { throw 'Invalid patch path.' }
        $sourcePath = Join-Path $recovered $item.file
        $source = [IO.File]::ReadAllText($sourcePath).Replace("`r`n", "`n")
        foreach ($operation in $item.operations) {
            if ($operation.kind -eq 'replace') {
                $count = [regex]::Matches($source, [regex]::Escape($operation.before)).Count
                if ($count -ne $operation.count) { throw "Patch mismatch in $($item.file); refusing to guess." }
                $source = $source.Replace($operation.before, $operation.after)
            } elseif ($operation.kind -eq 'append') {
                $source += $operation.text
            } else { throw 'Unknown patch operation.' }
        }
        $target = Join-Path $patchRoot $item.file
        New-Item -ItemType Directory -Force -Path (Split-Path $target -Parent) | Out-Null
        Write-Utf8 $target $source
        Invoke-Gdre @(('--compile=' + $target), ('--output=' + (Split-Path $target -Parent)), '--bytecode=4.5.0-stable') ('compile-' + [IO.Path]::GetFileNameWithoutExtension($target))
        $compiled = [IO.Path]::ChangeExtension($target, '.gdc')
        if (!(Test-Path -LiteralPath $compiled)) { throw "Compilation produced no file for $($item.file)" }
        $patchArguments += '--patch-file=' + $compiled + '=res://' + $item.file.Replace('.gd','.gdc')
    }
    foreach ($source in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'payload\src') -File | Where-Object { $_.Extension -in @('.gd','.gdshader') }) {
        $patchArguments += '--patch-file=' + $source.FullName + '=res://n0m4d/' + $source.Name
    }
    $runtime = Join-Path $Stage 'runtime'
    New-Item -ItemType Directory -Path $runtime | Out-Null
    Write-Host 'Preparing the Steam game patch...'
    Invoke-Gdre (@(('--pck-patch=' + $OriginalPck), ('--output=' + (Join-Path $runtime 'CableManagementSim.pck'))) + $patchArguments) 'pack'

    # Only the autoload is added; native Steam and save configuration are untouched.
    Write-Utf8 (Join-Path $runtime 'override.cfg') "[autoload]`nN0M4D=`"*res://n0m4d/loader.gd`"`n"
    $modTarget = Join-Path $GamePath 'N0M4DMods'
    $modStage = Join-Path $runtime 'N0M4DMods'
    if (Test-Path -LiteralPath $modTarget) { Copy-Item -LiteralPath $modTarget -Destination $modStage -Recurse }
    else { New-Item -ItemType Directory -Path $modStage | Out-Null }
    foreach ($bundle in Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'mods') -Directory) {
        $dest = Join-Path $modStage $bundle.Name
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        Get-ChildItem -LiteralPath $bundle.FullName -Force | Copy-Item -Destination $dest -Recurse -Force
    }
    $saves = Join-Path $env:APPDATA 'CableManagementSim'
    if (Test-Path -LiteralPath $saves) { Copy-Item -LiteralPath $saves -Destination (Join-Path $Stage 'save-backup') -Recurse }
    $transaction = Join-Path $Stage 'rollback'
    New-Item -ItemType Directory -Path $transaction | Out-Null
    $changed = @('CableManagementSim.pck','override.cfg','N0M4DMods','N0M4D-Uninstall.ps1','N0M4D-Uninstall.cmd')
    foreach ($name in $changed) {
        $existing = Join-Path $GamePath $name
        if (Test-Path -LiteralPath $existing) {
            if ((Get-Item -LiteralPath $existing).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Install targets must not be links.' }
            Copy-Item -LiteralPath $existing -Destination (Join-Path $transaction $name) -Recurse
        }
    }
    # Installation changes only these paths; preserve the previous state for rollback.
    try {
        Copy-Item -LiteralPath (Join-Path $runtime 'CableManagementSim.pck') -Destination $live -Force
        Copy-Item -LiteralPath (Join-Path $runtime 'override.cfg') -Destination $override -Force
        New-Item -ItemType Directory -Force -Path $modTarget | Out-Null
        Get-ChildItem -LiteralPath $modStage -Force | Copy-Item -Destination $modTarget -Recurse -Force
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Uninstall.ps1') -Destination (Join-Path $GamePath 'N0M4D-Uninstall.ps1') -Force
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Uninstall.cmd') -Destination (Join-Path $GamePath 'N0M4D-Uninstall.cmd') -Force
        $newState = @{product='N0M4D CMS Mod Manager Steam';version=$Version;game_build='26908361';installed_pck_sha256=(Get-FileHash $live).Hash;override_sha256=(Get-FileHash $override).Hash;installed_utc=[DateTime]::UtcNow.ToString('o')}
        Write-Utf8 (Join-Path $Stage 'new-marker.json') ($newState | ConvertTo-Json)
        Copy-Item -LiteralPath (Join-Path $Stage 'new-marker.json') -Destination $marker -Force
        $Committed = $true
    } catch {
        foreach ($name in $changed) {
            $target = [IO.Path]::GetFullPath((Join-Path $GamePath $name))
            if (!$target.StartsWith($GamePath + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe rollback target.' }
            if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
            $saved = Join-Path $transaction $name
            if (Test-Path -LiteralPath $saved) { Copy-Item -LiteralPath $saved -Destination $target -Recurse }
        }
        if ($state) { Write-Utf8 $marker ($state | ConvertTo-Json) }
        elseif (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker }
        throw
    }
    Write-Host 'Installed. Launch normally with Steam Play.'
    Write-Host "Mods: $modTarget"
    Write-Host "Original PCK and pre-install save backup: $backup"
} catch {
    Write-Host ('INSTALLATION STOPPED: ' + $_.Exception.Message) -ForegroundColor Red
    if ($Stage) { Write-Host "Diagnostics and preserved files: $Stage" }
    exit 1
} finally {
    if ($Lock) { $Lock.Dispose() }
}
