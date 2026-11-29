[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$GamePath,
 [Parameter(Mandatory=$true)][string]$GdreExecutable,
 [Parameter(Mandatory=$true)][string]$SaveFile,
 [Parameter(Mandatory=$true)][string]$OutputPath,
 [switch]$Graphical
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$GamePath=[IO.Path]::GetFullPath($GamePath).TrimEnd('\')
$OutputPath=[IO.Path]::GetFullPath($OutputPath).TrimEnd('\')
if ($OutputPath -eq $GamePath -or $OutputPath.StartsWith($GamePath+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Test output must be outside the game folder.' }
if (Test-Path -LiteralPath $OutputPath) { throw 'Use a new empty test-output path.' }
if (!(Test-Path -LiteralPath $SaveFile -PathType Leaf)) { throw 'Provide a copied save_slot_0.json containing a playable room.' }
$package=Join-Path $root 'package'
$runtime=Join-Path $OutputPath 'verification'
New-Item -ItemType Directory -Force -Path $runtime | Out-Null
$previous=$env:APPDATA
function Run-Logged([string]$Executable, [string[]]$Arguments, [string]$Log) {
    $info=New-Object Diagnostics.ProcessStartInfo
    $info.FileName=$Executable
    $info.Arguments=($Arguments | ForEach-Object { '"'+$_+'"' }) -join ' '
    $info.UseShellExecute=$false
    $info.CreateNoWindow=$true
    $info.RedirectStandardOutput=$true
    $info.RedirectStandardError=$true
    $process=New-Object Diagnostics.Process
    $process.StartInfo=$info
    [void]$process.Start()
    $stdout=$process.StandardOutput.ReadToEndAsync()
    $stderr=$process.StandardError.ReadToEndAsync()
    if (!$process.WaitForExit(90000)) { $process.Kill(); throw 'Test timed out' }
    [IO.File]::WriteAllText($Log,$stdout.Result+$stderr.Result)
    Write-Host "Process exit: $($process.ExitCode); log: $Log"
}
try {
    $env:APPDATA=Join-Path $OutputPath 'test-profile'
    New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
    $arguments=@('--headless',('--pck-patch='+(Join-Path $GamePath 'CableManagementSim.pck')),('--output='+(Join-Path $runtime 'CableManagementSim.pck')))
    foreach ($source in Get-ChildItem -LiteralPath (Join-Path $package 'payload/src') -File | Where-Object { $_.Extension -in @('.gd','.gdshader') }) {
        $arguments+=('--patch-file='+$source.FullName+'=res://n0m4d/'+$source.Name)
    }
    foreach ($name in @('verify.gd','verify.tscn')) {
        $arguments+=('--patch-file='+(Join-Path $root ('tests/'+$name))+'=res://n0m4d/'+$name)
    }
    Run-Logged $GdreExecutable $arguments (Join-Path $runtime 'pack.log')
    foreach ($name in @('CableManagementSim.exe','libgodotsteam.windows.template_release.x86_64.dll','steam_api64.dll')) {
        Copy-Item -LiteralPath (Join-Path $GamePath $name) -Destination $runtime -Force
    }
    $utf8=New-Object Text.UTF8Encoding($false)
    [IO.File]::WriteAllText((Join-Path $runtime 'override.cfg'), "[application]`nrun/main_scene=`"res://n0m4d/verify.tscn`"`nconfig/custom_user_dir_name=`"N0M4D-Release-Test`"`n[autoload]`nN0M4D=`"*res://n0m4d/loader.gd`"`n",$utf8)
    $mods=Join-Path $runtime 'N0M4DMods'
    New-Item -ItemType Directory -Force -Path $mods | Out-Null
    Get-ChildItem -LiteralPath (Join-Path $package 'mods') | Copy-Item -Destination $mods -Recurse -Force
    $example=Join-Path $mods 'example-observer'
    New-Item -ItemType Directory -Force -Path $example | Out-Null
    Copy-Item -LiteralPath (Join-Path $root 'examples/hello-cms/main.gd') -Destination $example -Force
    $manifest=(Get-Content -LiteralPath (Join-Path $root 'examples/hello-cms/mod.json') -Raw).Replace('"enabled": false','"enabled": true')
    [IO.File]::WriteAllText((Join-Path $example 'mod.json'),$manifest,$utf8)
    $profile=Join-Path $env:APPDATA 'N0M4D-Release-Test'
    New-Item -ItemType Directory -Force -Path $profile | Out-Null
    Copy-Item -LiteralPath $SaveFile -Destination $profile -Force
    $args=if ($Graphical) { @('--windowed','--resolution','1280x720','--quit-after','1800') } else { @('--headless','--quit-after','1800') }
    # Native SteamManager recognises verification/ log paths as a rig run.
    # This uses the game's original test guard; no Steam-manager patch is applied.
    $args += '--log-file=' + (Join-Path $runtime 'game.log').Replace('\','/')
    Run-Logged (Join-Path $runtime 'CableManagementSim.exe') $args (Join-Path $runtime 'tests.log')
    $log=Get-Content (Join-Path $runtime 'tests.log') -Raw
    if ($log -notmatch 'N0M4D TEST RESULT: \d+ passed, 0 failed' -or $log -match 'SCRIPT ERROR:|ERROR:') { throw 'Verification failed. Inspect tests.log.' }
    Write-Host ($log -split "`n" | Where-Object { $_ -match 'N0M4D TEST RESULT:' })
} finally { $env:APPDATA=$previous }
