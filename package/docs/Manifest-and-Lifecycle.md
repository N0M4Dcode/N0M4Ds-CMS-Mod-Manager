# Manifest and lifecycle

## Manifest fields

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | string | Required unique nonempty ID; keep stable across updates |
| `name` | string | Optional display name |
| `version` | string | Display metadata; not a semantic-version resolver |
| `api` | integer | Must be `1` |
| `game_build` | string | Must be `"26908361"`, not an integer |
| `enabled` | boolean | Initial default; saved player preference takes precedence |
| `requires` | array of ID strings | Dependencies; use `[]` for none |

`main.gd` is fixed; the manifest does not support a custom entrypoint or arbitrary resource-pack mount. New folders are discovered on game startup. IDs must not collide. The loader scans directories in sorted order, checks compatibility, then recursively starts enabled dependencies. Missing, disabled or cyclic dependencies block startup. It does not silently turn dependencies on for the player.

## Lifecycle

The entrypoint must instantiate a **Node** with `start(api)`. The loader adds it to the tree, records it in `loaded`, then calls `start`. Do initialisation needing the manager argument in `start`, not `_ready`, which runs earlier.

Implement `stop()` to disconnect signals, remove your UI and restore changes you own. The loader then queues your node for deletion and removes it from `loaded`. If `stop()` is absent, disabling stores the preference but reports that a restart is needed; the running instance remains until restart. Loaded dependants must be disabled before their dependency.

`mod_loaded(id)` fires after `start(api)` returns. It does not prove arbitrary mod code completed successfully: GDScript runtime errors are not isolated by a robust exception boundary. Mods are trusted code, not sandboxed plugins.

Keep `start`/`stop` safe across repeated enable/disable cycles. Do not change shared native resources without restoring their previous state. Queue-free can finish at the end of a frame, so avoid relying on immediate destruction.

## LED dependency example

Use `"requires": ["n0m4d-led-cables"]` if your mod needs the bundled lighting feature active. The user must enable that dependency. The feature's resources currently live in the bootstrap PCK; its external entrypoint activates/deactivates them. This release does not yet package every feature as an independent resource pack.
