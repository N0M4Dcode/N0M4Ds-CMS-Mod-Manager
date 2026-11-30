<p align="center">
  <img src="assets/promotional/cms-mod-manager.png" alt="N0M4D's CMS Mod Manager — promotional artwork" width="100%">
</p>

# N0M4D's CMS Mod Manager

*Illustrative promotional art, not a gameplay screenshot.*

**A Steam-folder mod manager for Cable Management Simulator, bundled with N0M4D's Lighting Tools Mod.**

Version **0.3.1-alpha** · Windows x64 · Steam build **26908361** · API **1**

Install once, then launch with **Steam → Play**. The installer prepares a patch from your own game files. No game executable, Steam DLL, recovered game script or game asset is included in the download.

## Available mods

### [N0M4D's Lighting Tools Mod](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/wiki/N0M4D%27s-Lighting-Tools-Mod)

![N0M4D's Lighting Tools Mod promotional art](assets/promotional/lighting-tools-mod.png)

*Illustrative promotional art, not a gameplay screenshot.*

Included in the manager's Steam installer. The current lighting implementation is bundled into the locally patched game PCK; its external mod folder is an activation entrypoint, **not a standalone lighting package**. Stable mod ID: `n0m4d-led-cables`. Version 0.3.0-alpha called it “N0M4D's LED Cables Mod”; 0.3.1-alpha adopts the Lighting Tools name without changing saved IDs.

[Lighting Tools guide](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/wiki/N0M4D%27s-Lighting-Tools-Mod) · [Installation wiki](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/wiki/Installation) · [Releases](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/releases)

## Latest Video Showcase — v0.3.1-alpha

<p align="center">
  <a href="https://youtu.be/P6PezSJQWNM">
    <img src="https://img.youtube.com/vi/P6PezSJQWNM/maxresdefault.jpg" alt="N0M4D's CMS Mod Manager and Lighting Tools Mod v0.3.1-alpha Showcase" width="80%">
  </a>
</p>

<p align="center">
  <a href="https://youtu.be/P6PezSJQWNM">▶ Watch the latest showcase on YouTube</a>
</p>

Explore N0M4D's CMS Mod Manager and Lighting Tools Mod in the latest v0.3.1-alpha showcase.

## Features

| Mod Manager | Lighting Tools Mod |
| --- | --- |
| Main-menu mod list and enable/disable controls | Recolour cable jackets independently of emission |
| Mods in `N0M4DMods` beside the Steam executable | Independent steady emission and animated trails |
| Manifest, dependency and game-build checks | Numbered palettes with **+ Add colour**, up to 16 colours |
| Original PCK backup and guarded uninstall | Opposing data trails: odd colours **←**, even colours **→** |
| Same-build repair after Steam verifies files | Speed, variation, strength, spacing and trail-length sliders |
| Documented GDScript API and example mod | Rack colour pickers and 11 lighting modes |
| Native Steam manager and save location retained | Select multiple cables and apply one client colour scheme |

## Install and play

1. Close the game. Download the **Steam installer ZIP**, not GitHub's automatic Source code archive.
2. Extract the entire ZIP to a normal folder. Run **Install.cmd**. Windows PowerShell is included with Windows; no Godot editor or Node.js installation is required.
3. The installer locates Steam, checks the supported game hashes, downloads the pinned official GDRE Tools dependency, and prepares the patch locally. It backs up the original PCK and existing save folder before replacing the PCK.
4. Launch with **Steam Play**. Open **N0M4D's CMS Mod Manager** on the main menu.

If Windows denies writing to the Steam folder, rerun the installer with administrator privileges. Do not disable antivirus or change your system-wide execution policy. The CMD uses a process-only PowerShell execution-policy option.

**Compatibility is exact-build, not universal.** A different game build needs a reviewed manager update. Steam achievements, overlay, ownership checks, playtime and Cloud use the game's original Steam code; preserving that code is not a claim that every Steam service has been verified end to end.

## Quick lighting controls

- Point at a cable and **Shift + middle-click** or **F6** to select/deselect it. Selected cables receive a gold tint. **F7** opens the group editor; **Apply to selected cables** copies the displayed settings to the selection.
- For one held cable: disconnect and hold one end, press **Esc**, then open **N0M4D MODS → Cable colours & animation**.
- **Next-cut colours & animation** sets retained defaults for new cables. It does not modify existing ones.
- Rack customisation's **LEDs** entry opens the rack editor. The game's LED upgrade is still required.
- Use **+ Add colour** and the numbered pickers to build a palette. Remove an entry with **−**. Direction arrows appear in **Bidirectional data** mode.

Trails are cosmetic simulated traffic. Jacket colour, steady glow and animated lighting are independent. Disable steady emission to have trails over an unlit jacket. Native cable routing cues take priority. Bloom can also affect other bright surfaces; cables do not become general-purpose real-time lights.

## Documentation

- [Installation](wiki/Installation.md)
- [Lighting and selection](wiki/Lighting-And-Selection.md)
- [Updates, repair and uninstall](wiki/Updates-and-Uninstall.md)
- [Saves and troubleshooting](wiki/Saves-and-Troubleshooting.md)
- [Create your first mod](wiki/Creating-a-Mod.md)
- [Manifest and lifecycle](wiki/Manifest-and-Lifecycle.md)
- [API reference](wiki/API-Reference.md)
- [Architecture, development and testing](wiki/Development.md)
- [Publishing checklist and URL placeholders](publishing/UPLOAD-GUIDE.md)
- [Verification status](TESTING.md)

## Licence

**All rights reserved. Source visible; reuse requires permission.** See [LICENSE.txt](LICENSE.txt) for the end-user installation permission and the separate permission to adapt the example mod. This is not an open-source licence. Game and third-party rights are excluded. See [THIRD-PARTY.md](THIRD-PARTY.md).

Unofficial project; not endorsed by the game developer, Valve, Godot or GDRE Tools.
