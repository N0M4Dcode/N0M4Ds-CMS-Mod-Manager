# Updates, repairs and uninstalling

## Updating the manager

Close the game, extract the new compatible installer, and run **Install.cmd** again. Existing third-party mod folders are retained. The bundled LED mod is updated. Its previous files and the previous game PCK remain in the installation's rollback folder. Player saves are backed up, not overwritten. Launch normally from Steam afterward.

## Steam restored the same supported game build

Steam's file verification or an update can replace the modified PCK. If its original hash is still the supported build, rerun **Install.cmd** to repair the installation. It checks the original backup and existing autoload before rebuilding. Saved mod settings remain in the normal save directory.

## Steam installed a genuinely newer build

The installer stops. Do not bypass its hashes or put the old backup PCK over the new game. Wait for a manager release explicitly supporting that build.

If the game no longer starts because `override.cfg` references a mod autoload removed by Steam:

1. Close the game and back up `override.cfg`.
2. Confirm it contains only the manager's `[autoload]` entry (`N0M4D="*res://n0m4d/loader.gd"`). If other software has added entries, resolve that conflict separately.
3. Rename that file to `override.cfg.n0m4d-disabled` so Godot stops loading it.
4. Use Steam's **Verify integrity of game files** to restore the current game's files.
5. Keep `N0M4DBackup`, `N0M4DMods`, and your save backups. Play vanilla or wait for a compatible release. A future release may provide its own migration procedure; do not assume this alpha supports all upgrades.

Steam verification does not necessarily remove extra mod files. The stale autoload must be disabled separately. Never upload the backup PCK with a bug report.

## Uninstall on the supported build

Close the game and run **N0M4D-Uninstall.cmd** in its Steam folder. Type `REMOVE` when prompted. The script verifies the installed PCK and autoload, restores the original PCK and removes the autoload. It keeps saves, settings, mod folders and backups. Steam Play then runs vanilla.

If the installed PCK or override has changed, uninstall refuses to guess. Follow the Steam-update recovery steps above. The uninstaller does not automatically restore old saves, because that could discard newer progress.
