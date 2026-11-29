# Saves and troubleshooting

## Save locations

The Steam release uses the game's normal `%APPDATA%\CableManagementSim` folder. It does not redirect APPDATA or set a custom user directory. Native Steam Cloud behaviour remains controlled by the game and Steam.

Before patching, installation copies the existing folder to `N0M4DBackup\setup-...\save-backup`. Your original save folder is never edited by the installer. Normal gameplay subsequently saves into it as usual, including namespaced lighting fields.

Cable settings use `n0m4d_emission_v1`; rack settings use `n0m4d_rack_leds_v1`. Preferences and cutting defaults use `n0m4d.cfg`. Mod configuration syncing through Steam Cloud is not guaranteed. Vanilla can ignore extra JSON fields, but a later vanilla save may discard them. Keep backups if switching between vanilla and modded play or computers.

The old isolated development profile is not imported automatically. Do not overwrite a newer native save with an old test save.

## Common problems

| Symptom | Action |
| --- | --- |
| No manager in main menu | Confirm installation succeeded in the Steam folder actually being launched; check for Steam replacing the PCK |
| Unsupported hash | Use the supported game/manager version; do not edit the hash check |
| Existing override.cfg | Back up and resolve the other mod/configuration conflict |
| Access denied | Close the game; use administrator privileges for a protected Steam directory |
| GDRE download or hash failure | Retry the official pinned download, or supply that ZIP with `-GdreArchive` |
| Installed mod missing | Check folder nesting, valid JSON, unique ID, matching API/game build; restart to discover it |
| Dependency won't start | Enable requirements first; resolve missing IDs/cycles |
| Disable says restart needed | That mod lacks `stop()`; its preference is off but it remains loaded until restart |
| No obvious bloom | Increase strength; check mod/toggle status and renderer settings. Animated strength and steady strength are independent |
| Jacket looks gold | It is selected; clear the selection to see its ordinary colour |
| Can't edit held cable | Hold the cable or pause during a pull; use the connected-cable selection shortcut instead if desired |
| Rack controls do nothing | Check that the native LED upgrade is owned |
| Trails look reversed on screen | Directions follow cable UV/endpoints, not screen coordinates |

## Reporting a problem

Include manager version, Steam build, install/repair steps, renderer, enabled mod IDs, and the relevant error message. Installer diagnostics are in `N0M4DBackup\setup-...\*.log`; game logs are under the native save folder's `logs` directory. Remove personal paths or identifiers before sharing. Never attach the patched PCK, recovered scripts, game assets, or an entire save folder by default.
