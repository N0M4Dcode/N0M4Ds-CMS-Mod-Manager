# Release verification — 0.3.1-alpha

## 0.3.1-alpha update

- **124 graphical assertions passed, 0 failed**, including rendered left/right head and tail orientation, head travel over time, rack directional fade checks, and the native pause editor's new name. The existing 117 checks still pass.
- Extracted the 0.3.1 Steam ZIP and installed it over the disposable supported-game fixture. The new installer completed successfully, and the resulting game passed the 124-check graphical run. Subsequent package edits were documentation/media only; installer and gameplay payload hashes are checked against that tested extraction.
- Corrected cable Chase/Data packets/Bidirectional data and related rack directional fades. The former fade was on the forward side of the moving head; it now trails behind. Palette selection uses the matching packet head index.
- UI branding changes only beyond that narrow rendering fix: **N0M4D's Lighting Tools Mod**. Stable mod ID `n0m4d-led-cables`, API 1, save keys and Steam build 26908361 remain unchanged.
- The manager/Steam architecture is unchanged. No Steam-manager patch, executable replacement or live save redirection has been introduced.
- Two promotional banners are explicitly labelled illustrative art. Actual UI/render captures and the existing YouTube showcase are separately labelled; the video predates the correction.

The historical 0.3.0 checks below remain useful evidence, but did not test fade orientation. Six new checks address that gap; the seventh checks the new menu branding.

## Historical 0.3.0-alpha verification

Tested 29 November 2026 on Windows, Godot 4.7.1, NVIDIA RTX 4060 Ti / Vulkan Forward+.

## Passed

- **117 graphical integration assertions, 0 failed**, with no script errors in the final run. Existing unrelated native hanger-placement warnings remain.
- Native manager/pause/rack UI, in-place switches and sliders, strong HDR emission and bloom, real-save room reconstruction, native cable cutting and inventory, and lighting round trips.
- Independent non-emissive jacket colour, trails with steady emission off, full settings JSON round trip, retained next-cut settings, selection/batch apply excluding unselected cables, palette add/remove/limit and odd/even direction labels.
- Disable/re-enable restores animated overlays while retaining configuration; native route cues suppress custom overlays.
- All 11 rack effects return finite colours. Existing graphical checks cover native rack mesh animation and picker callbacks.
- A separate visual probe uses native generated cable geometry. Screenshots show coloured packets with steady emission off; rendered images change over time. Numbered-palette arrows and layout were visually inspected.
- Installer tested using **Windows PowerShell 5.1** and a disposable game folder whose path contains spaces, with the pinned official offline GDRE ZIP.
- Fresh installation and reinstall; existing third-party files retained; production override contains only the autoload.
- Simulated Steam restoration of the same supported PCK repaired successfully.
- Unknown modified PCK refused without altering that file.
- Uninstall restored the exact original PCK and removed the manager autoload, retaining saves and mod folders.
- Native save, settings, backup and Steam Cloud metadata files retained their pre-test hashes.
- Executable and both Steam DLLs remained byte-identical.
- Original and Steam-release `scripts/core/steam_manager.gdc` extracted and compared: identical SHA-256 `458cd9e90566450e16e30361f8b8799eb125b6f63ac87e0547d33cd115ddd453`.
- Installed successfully into the actual supported Steam game folder. The original PCK is backed up; the executable, Steam DLLs, notices and all original save/settings files retained their hashes after installation.
- The distributable developer test harness ran against a disposable copy of the installed Steam release using the game's original verification guard: **117 passed, 0 failed**.
- Public Steam, GitHub and wiki ZIPs audited for game binaries/recovered assets, saves and private workspace paths; none found. All public PowerShell scripts parse under Windows PowerShell 5.1.

## Not yet established

- Full live Steam Play/overlay/achievement unlock/Cloud synchronisation behaviour. The original Steam implementation is preserved, but code preservation is not an end-to-end service test.
- Extended human playtesting of Shift+MMB/F6 selection and F7 navigation in every native tool mode. Selection and apply APIs/UI are tested; arbitrary user key remappings may conflict.
- Performance with very large numbers of animated cables/racks, all graphics backends, localisation, accessibility and controller-only operation.
- Compatibility with other PCK-replacing mods or future game builds.
- A fresh online download/install on another Windows machine; the pinned official ZIP was verified and used locally.

## Test isolation

Integration tests run against a disposable derived runtime and a copied save. Earlier prototype tests used a private Steam bypass. The public developer harness instead uses the original game's verification-run guard via a `verification/` log path, keeping the Steam manager unchanged. **Test profile redirection is excluded from the Steam release configuration.** The installer is separately tested for unchanged Steam code, binaries, native paths and rollback behaviour. Private logs contain local paths and are not shipped.

This remains an **alpha**. Publish it as a prerelease with the limitations above visible; do not claim all Steam services have been verified.
