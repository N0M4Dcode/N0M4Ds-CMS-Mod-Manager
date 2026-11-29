# Create your first mod

The manager loads external **Godot GDScript** files from the Steam game's `N0M4DMods` directory. You need the supported game and manager installed. You do not need to redistribute a Godot project or any game asset.

## 1. Create a folder

```text
N0M4DMods/
  my-cable-observer/
    mod.json
    main.gd
```

Use a unique, stable ID. Do not use another author's namespace.

## 2. Add mod.json

```json
{
  "id": "yourname-cable-observer",
  "name": "My Cable Observer",
  "version": "1.0.0",
  "api": 1,
  "game_build": "26908361",
  "enabled": false,
  "requires": []
}
```

## 3. Add main.gd

```gdscript
extends Node
var api: Node

func start(loader: Node) -> void:
	api = loader
	if not api.cable_prepared.is_connected(_on_cable_prepared):
		api.cable_prepared.connect(_on_cable_prepared)

func stop() -> void:
	if is_instance_valid(api) and api.cable_prepared.is_connected(_on_cable_prepared):
		api.cable_prepared.disconnect(_on_cable_prepared)

func _on_cable_prepared(cable: Node) -> void:
	print("My mod observed a prepared cable: ", cable.name)
```

`cable_prepared` means the native cutter created/prepared a cable. It is **not** a completed-cut notification. Do not assume its endpoints, final length or connection state are final.

## 4. Test it

Restart through Steam, open the main-menu mod manager, and enable your mod. Prepare a cable using the game's cutter. Check the game log for your message. Disable and re-enable the mod; it should not leave duplicate signal connections. Test with a backup or disposable save before adding gameplay mutations.

## Mod files and settings

Load a helper script relative to your external entrypoint:

```gdscript
var helper_script = load(get_script().resource_path.get_base_dir().path_join("helper.gd"))
```

Use a unique configuration filename such as `user://yourname-cable-observer.cfg`. Load a `ConfigFile` before editing it and check the return value of `save()`. Node metadata does not automatically become part of the game save. The manager currently serialises only its own cable/rack keys; there is no generic mod save-data registry.

## Package your mod

ZIP the folder containing `mod.json`, `main.gd` and your own resources. Include a readme with supported manager API/game build, dependency IDs, installation steps, licence and known limitations. Do not include a game PCK, recovered game scripts, the manager's implementation, user saves or Steam binaries.

The repository's `examples/hello-cms` is an adaptable starter under the example exception in the licence. This permission does not extend to copying the manager or LED implementation. The loader is an alpha API; do not promise compatibility with untested game builds.
