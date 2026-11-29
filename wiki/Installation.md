# Installation

## Requirements

- Windows x64 and Windows PowerShell 5.1 or later.
- An installed Steam copy of Cable Management Simulator, build **26908361**.
- Internet access to download GDRE Tools 2.7.4 during installation, or its official ZIP for offline use.
- Several GB of free space for staging, the original PCK, rollback files and save backups. Subsequent updates retain additional backup folders.

## Normal installation

1. Close Cable Management Simulator.
2. Download and extract the complete **N0M4D-CMS-Mod-Manager-0.3.1-alpha-Steam.zip**. Do not run scripts from inside the ZIP viewer.
3. Run **Install.cmd**. It automatically searches Steam library folders. If asked, find the game folder through **Steam → Manage → Browse local files**.
4. Wait for the success message. If access is denied, use **Run as administrator** on Install.cmd; protected Steam folders may require it.
5. Click **Play in Steam**. The main menu now includes **N0M4D's CMS Mod Manager**.

There is no separate modded launcher or redirected player profile. The game keeps its ordinary save location and native Steam code. No game files need to be downloaded from the mod author.

## What is installed

Inside the Steam game folder:

```text
CableManagementSim.exe           unchanged
CableManagementSim.pck           locally patched
override.cfg                    N0M4D autoload only
N0M4DMods/
  n0m4d-led-cables/
    mod.json
    main.gd
N0M4DBackup/
  CableManagementSim.original.pck
  manager-install.json
  setup-.../                    recovery logs, rollback files, save-backup
N0M4D-Uninstall.cmd
N0M4D-Uninstall.ps1
```

An existing unrelated `override.cfg` is a conflict: installation stops instead of overwriting it. Other mods that replace the game's PCK are not automatically compatible.

## Advanced / offline installation

From PowerShell in the extracted download folder:

```powershell
.\Install.ps1 -GamePath 'D:\SteamLibrary\steamapps\common\Cable Management Simulator' -GdreArchive 'D:\Downloads\GDRE_tools-v2.7.4-windows.zip' -NonInteractive
```

The archive must match the pinned official SHA-256. Do not substitute another GDRE release. `-NonInteractive` suppresses the folder prompt; it does not bypass compatibility checks. The CMD provides a process-only execution-policy option if script execution is restricted.

## Additional mods

Place each mod folder directly under **N0M4DMods**, with `mod.json` and `main.gd` immediately inside it. Restart the game to discover new folders, then enable the mod from the main-menu manager. Avoid accidental double nesting such as `N0M4DMods/MyMod/MyMod/mod.json`.

Mods run trusted GDScript code with the game's access. Install code only from authors you trust. Vortex deployment has not been implemented; use **Manual download** on Nexus.
