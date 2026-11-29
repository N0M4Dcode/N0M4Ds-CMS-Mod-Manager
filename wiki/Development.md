# Architecture and development

## Supported game

| Item | Value |
| --- | --- |
| Steam App ID | 5318160 |
| Steam build | 26908361 |
| Godot | 4.7.1.stable.official.a13da4feb |
| Original EXE SHA-256 | `4E23BA35DCAD931B7C85975D3674067BA6FE02AD3EDDB1FF63E50DA5D65EBC27` |
| Original PCK SHA-256 | `27C9011F501FB21C5DF2CD92A4C741C28A0FD6DFF4B92A0A87043CE973955D23` |

The installer recovers scripts from the user's own hash-checked PCK using GDRE, applies exact counted replacement anchors, compiles modified scripts, then generates a patched PCK. `package/payload/patches.json` is the authoritative patch recipe; its append operation includes the pause UI methods. If editing `pause_methods.gd.txt`, synchronise that append operation before building.

Native patch surface: cable, room generator, cut controller, pause menu, main menu, settings sheet and rack customisation view. **steam_manager.gd is excluded.** The Steam release override contains only:

```ini
[autoload]
N0M4D="*res://n0m4d/loader.gd"
```

GDRE's `4.5.0-stable` bytecode-format selector is the compatible script format used by this game; it is not a claim that the game engine is Godot 4.5.

## Rendering

Steady emission augments native jacket emission while preserving route cues. The animated layer is an original additive shader on `StandardMaterial3D.next_pass`; native cable UV distance drives travel along bends without changing physical cable meshes. It restores the previous pass when disabled. Bidirectional speed variation uses smooth bounded procedural changes with positive travel speed, separately phased per direction/cable. It is not real traffic or a random network simulator.

Rack effects use the existing per-rack MultiMesh colours and local lights, updated at approximately 30 Hz. Custom colours do not overwrite shared shader resources. Palette labels and colour pickers are shared by the cable and rack editors.

References: [Godot material next_pass](https://docs.godotengine.org/en/stable/classes/class_material.html), [GDRE Tools](https://github.com/GDRETools/gdsdecomp).

## Building archives

Run `tools/Build-Release.ps1` from the repository. It creates the end-user installer, source repository and wiki archives plus checksums. It refuses game binaries and recovered assets in the public tree. No proprietary recovery files should be committed. The script packages original files; the actual game PCK is generated only on the end user's computer by Install.ps1.

## Testing changes

1. Keep the pristine PCK and executable hashes recorded above.
2. Work in a disposable copy of the game directory. Run the installer against that copy with an official cached `-GdreArchive`; verify the generated override and preserve the original Steam manager bytes.
3. Test fresh installation, reinstall, same-build Steam repair, incompatible PCK rejection, conflicting override rejection, and uninstall. Hash saves and original binaries before and after.
4. Run `tools/Test-Installation.ps1 -GamePath '<installed game>' -GdreExecutable '<gdre_tools.exe>' -SaveFile '<copied save_slot_0.json>' -OutputPath '<new disposable folder>' -Graphical`. The copied save must contain a playable room. This creates a separate test runtime/profile and runs `tests/verify.gd`. It uses the original game's verification-run guard via a `verification/` log path; it does not patch the Steam manager. Tests must never run as the production main scene or against a live player profile.
5. Check native menu navigation, held-cable editing, Shift+MMB/F6 selection, F7 apply, colour-only jackets, emission, every animation, palette add/remove/arrows, cut defaults, inventory, room-save reload, disable/re-enable and dependency failures.
6. Render trails over time on native generated cable geometry. Inspect screenshots and logs, not only numeric assertions. Then perform manual Steam Play/overlay/Cloud/achievement checks with the actual Steam client before claiming full Steam service verification.

See the repository's TESTING.md for the measured release status. Long-session performance with many animated cables, controller-only navigation, other renderers, localisation and future game builds require broader testing.

## Limits of this loader

The LED implementation is currently bundled into the bootstrap PCK and enabled by a separate external mod entrypoint. There is no general PCK mount API, conflict resolver, semantic-version dependency solver, mod security sandbox or robust runtime-error containment. Native game classes can be used by GDScript mods but remain build-specific. Do not distribute original game classes with a mod.
