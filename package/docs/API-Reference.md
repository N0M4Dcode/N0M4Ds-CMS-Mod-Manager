# API reference — version 1

The `api` argument passed to `start(api)` is the `/root/N0M4D` Node. These interfaces are specific to this supported build; native game Node internals are not a stable cross-version API.

## Manager

| Member | Behaviour |
| --- | --- |
| `API_VERSION` | Integer `1` |
| `TOOL_NAME` | N0M4D's CMS Mod Manager |
| `mods_folder() -> String` | Absolute path beside the running executable |
| `enabled(id) -> bool` | Requested preference, not proof an instance is running |
| `loaded` | Dictionary of running ID → Node |
| `catalog` | Discovered manifests, compatibility and errors |
| `failures` | Discovery failures such as duplicate IDs |
| `set_mod_enabled(id, wanted) -> bool` | Request enable/disable; inspect catalog error on failure or restart-required status |
| `open_manager()` | Opens the manager UI |
| `cable_prepared(cable)` | Signal when a native cable is prepared, before a completed cut |
| `mod_loaded(id)` | Signal after the entrypoint's start call |

Treat `catalog`, `loaded`, preferences and underscored members as read-only diagnostics. The bundled LED entrypoint owns `set_lighting_enabled`; other mods should not toggle it behind the manager.

## CableAPI

Access through `api.CableAPI`.

| Method | Behaviour |
| --- | --- |
| `defaults() -> Dictionary` | Fresh default configuration |
| `sanitise(input) -> Dictionary` | Validated supported fields, bounded numeric values and palette |
| `settings(cable) -> Dictionary` | Independent copy of settings |
| `set_settings(cable, config)` | Applies the complete sanitised configuration and repaints |
| `set_emission(cable, enabled, strength)` | Changes only steady emission and strength, retaining other fields |
| `restore(cable, data)` | Restore path used by the game save patch |

Configuration:

```json
{
  "enabled": false,
  "strength": 1.0,
  "jacket_override": false,
  "jacket_colour": "00cfff",
  "emission_custom": false,
  "emission_colour": "00cfff",
  "animated": false,
  "effect": 7,
  "palette": ["00cfff", "ff2080"],
  "speed": 1.0,
  "trail_strength": 1.0,
  "width": 0.15,
  "spacing": 1.0,
  "variation": 0.35
}
```

Strengths: 0–8. Speed/spacing: 0.1–4. Width: 0.02–0.8. Variation: 0–1. Palette: 1–16 valid HTML colours, stored without alpha. Use `CableAPI.EFFECTS` for ordered names; effect 7 is Bidirectional data. Legacy `{enabled, strength}` saves expand to defaults for the added fields.

`jacket_override` changes rendered colour, not the game's native cable colour identity or contract fields. The patch serialises all supported settings under `n0m4d_emission_v1`. Custom Node metadata outside this field is not automatically saved.

```gdscript
var config: Dictionary = api.CableAPI.settings(cable)
config.enabled = false
config.animated = true
config.effect = 7
config.palette = ["ff3030", "2080ff", "ff9000", "20ffff"]
api.CableAPI.set_settings(cable, config)
```

`api.retain_defaults(enabled, strength)` updates the two basic cutting defaults. `api.retain_lighting(config)` persists the complete configuration. `prepare_cut(cable)` is a native creation hook; do not call it to pretend an existing cable has been newly cut.

## RackAPI

`api.RackAPI.defaults()`, `settings(rack)` and `sanitise(input)` return dictionaries. Fields: `enabled`, `effect`, `colour_a`, `colour_b`, `palette`, `speed`, `brightness`. Speed is 0.1–4; brightness 0–4; palette has 1–16 colours. `colour_a`/`colour_b` remain compatibility aliases and take precedence for the first two entries during sanitisation; update both aliases when replacing the palette.

`set_effect(rack, config, enforce_unlock = true) -> bool` applies settings while respecting the native LED upgrade. The false override exists for internal save restoration; ordinary mods should leave the default. `restore_native(rack)` restores the native LED look. `choose_led(view, kind)` uses the open native customisation view. `sample(config, along, seconds)` computes effect colour; `serialise(tree)` is the room-save hook.

Rack settings are stored under `n0m4d_rack_leds_v1`, indexed by native rack index. No general inventory, contract, economy or arbitrary save-extension API is claimed.

## Temporary cable selection

`toggle_selection(cable)`, `selected_cables() -> Array`, `clear_selection()` and `apply_selection(config) -> int` implement the editor's temporary selection. Apply copies the complete configuration. Selection uses weak references and is not saved; lighting settings on each selected cable are saved normally.
