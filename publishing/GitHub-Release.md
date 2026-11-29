# 0.3.1-alpha — Lighting Tools branding and trail-direction fix

Install N0M4D's CMS Mod Manager into Cable Management Simulator's Steam folder and launch normally with **Steam Play**. Includes **N0M4D's Lighting Tools Mod**.

## Download

Players: choose **N0M4D-CMS-Mod-Manager-0.3.1-alpha-Steam.zip** below. Extract everything, close the game, then run **Install.cmd**. GitHub's automatic Source code downloads are for source inspection, not the recommended player package.

**Windows x64 · Steam build 26908361 only · API 1.** Setup downloads the verified official GDRE Tools dependency. No game assets or binaries are distributed.

**Verification:** extracted installer tested in a disposable supported-game copy; **124 graphical checks passed, 0 failed**. This includes direction-specific rendered regression checks. Broader Steam service, controller and long-session checks remain listed in TESTING.md. This release is prepared as a draft prerelease for final review.

## Changes

- **Fixed reversed fading trails:** the bright head now leads in its direction of travel, with its same-colour tail behind it. Covers cable Chase/Data packets/Bidirectional data and related rack packet modes.
- **Lighting Tools branding:** previously LED Cables Mod; stable mod ID and saved settings are unchanged.
- Added the [dedicated Lighting Tools wiki](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/wiki/N0M4D%27s-Lighting-Tools-Mod), corrected navigation and included the [existing showcase](https://youtu.be/8BlipIV8eu0).

## Included features

- Main-menu mod manager; enable/disable compatible mods and check dependencies.
- Independent cable jacket colour, steady emission and animated lighting.
- Add/remove up to 16 palette colours; odd entries show ← and even entries → in Bidirectional data mode.
- Opposing trails with smoothly varying speeds, plus strength, spacing and trail-length controls.
- Shift + middle-click/F6 selects connected cables; F7 opens the group editor.
- Expanded rack effects and numbered palettes; retained full lighting defaults for future cuts.
- Hash-checked installation, backups, same-build repair and guarded uninstall.

The original Steam manager, executable, Steam DLLs and save location remain in use. Full Steam service testing and broader gameplay/performance testing remain release-validation tasks; see [verification status](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/blob/main/TESTING.md).

If Steam replaces the modified PCK with the same supported build, rerun the installer. A newer build requires a compatible manager update. Read the [wiki](https://github.com/N0M4Dcode/N0M4Ds-CMS-Mod-Manager/wiki) before repairing after an update.

**All rights reserved; source visible, reuse requires permission.** The example mod has a specific adaptation exception. This is a prerelease alpha, not a universal mod loader.

**Bundled distribution:** the lighting implementation remains inside the manager's generated PCK. Its `n0m4d-led-cables` folder is an activation entrypoint, not a standalone download. Use the combined Steam installer. No game assets, recovered source, saves or development backups are included.
