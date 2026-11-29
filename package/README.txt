N0M4D's CMS Mod Manager + N0M4D's Lighting Tools Mod
0.3.1-alpha - STEAM EDITION - Windows x64

INSTALL ONCE, PLAY THROUGH STEAM
1. Close Cable Management Simulator.
2. Extract this entire ZIP to a normal folder.
3. Run Install.cmd. Use administrator privileges if your Steam folder denies access.
4. Launch with the normal Steam Play button.
5. Open N0M4D's CMS Mod Manager on the main menu.

Supports Steam build 26908361 only. Setup downloads the pinned official GDRE Tools
dependency and checks its hash. No Godot editor or Node.js is required. The original
PCK and pre-install saves are backed up in N0M4DBackup inside the Steam game folder.
The original executable, Steam DLLs, Steam manager and save location are preserved.

CONTROLS
Shift + middle-click / F6: select or deselect the cable you aim at.
F7: open the group lighting editor, then Apply to selected cables.
Held cable: Esc > Lighting Tools Mod > Cable colours & animation.
Next-cut colours & animation: defaults for future cables.
Rack customisation > LEDs: rack effects (native upgrade required).
+ Add colour: numbered palette entries, maximum 16, with removable colours.
Bidirectional data: odd colours point left, even colours point right along the cable.
Jacket colour, steady emission and animated trails are independent.

REPAIR / UNINSTALL
If Steam restores the same supported build, close the game and rerun Install.cmd.
A genuinely newer game build requires a compatible manager update. Never bypass
hash checks or restore an old PCK over a new game. If a stale override.cfg stops the
updated game starting, back it up, disable only this manager's autoload configuration,
and use Steam Verify Files; see the included documentation for details.
Run N0M4D-Uninstall.cmd IN THE GAME FOLDER to restore the supported original game.
Saves, mod folders and backups are retained. Do not distribute generated game PCKs.

ADDITIONAL MODS
Place each mod folder with mod.json and main.gd directly under N0M4DMods beside the
Steam executable. Restart to discover it; enable it from the main-menu manager.
Use trusted mods. This is an exact-build alpha, not a sandbox or conflict resolver.

All rights reserved; source visible, reuse requires permission. See LICENSE.txt.
See docs for full installation, update recovery, saves, lighting and mod development.
