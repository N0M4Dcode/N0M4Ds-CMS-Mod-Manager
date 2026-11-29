extends Node
const API_VERSION = 1
const TOOL_NAME = "N0M4D's CMS Mod Manager"
const LED_ID = "n0m4d-led-cables"
const CableAPI = preload("res://n0m4d/cable_api.gd")
const RackAPI = preload("res://n0m4d/rack_api.gd")
signal cable_prepared(cable: Node)
signal mod_loaded(id: String)
var defaults: Dictionary = CableAPI.defaults()
var loaded: Dictionary = {}
var catalog: Dictionary = {}
var failures: Array[String] = []
var preferences := ConfigFile.new()
var lighting_enabled := false
var _elapsed := 0.0
var _tick := 0.0
var _glow_tick := 0.0
var _glow_originals: Dictionary = {}
var _manager: CanvasLayer
var selection: Dictionary = {}
var _selection_editor: CanvasLayer

func selected_cables() -> Array:
	var result: Array = []
	for id in selection.keys():
		var cable = selection[id].get_ref()
		if is_instance_valid(cable) and cable.is_inside_tree():
			result.append(cable)
		else:
			selection.erase(id)
	return result

func toggle_selection(cable: Node) -> void:
	if not is_instance_valid(cable):
		return
	var id := cable.get_instance_id()
	if selection.has(id):
		selection.erase(id)
		cable.remove_meta("n0m4d_selected")
	else:
		selection[id] = weakref(cable)
		cable.set_meta("n0m4d_selected", true)
	cable.set("_display_written", false)
	cable.repaint_display()

func clear_selection() -> void:
	for cable in selected_cables():
		cable.remove_meta("n0m4d_selected")
		cable.set("_display_written", false)
		cable.repaint_display()
	selection.clear()

func apply_selection(config: Dictionary) -> int:
	var cables := selected_cables()
	for cable in cables:
		CableAPI.set_settings(cable, config)
	return cables.size()

func _input(event: InputEvent) -> void:
	if not lighting_enabled or get_tree().paused or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var select: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_MIDDLE and event.shift_pressed
	var edit := false
	if event is InputEventKey and event.pressed and not event.echo:
		select = select or event.physical_keycode == KEY_F6
		edit = event.physical_keycode == KEY_F7
	if not select and not edit:
		return
	var interactor = get_tree().get_first_node_in_group(&"interactor")
	if interactor == null or interactor.suspended:
		return
	get_viewport().set_input_as_handled()
	if select:
		var cable = interactor.cable_under_aim()
		toggle_selection(cable)
		interactor.message_posted.emit("LED selection: %d cables. F7: edit; Shift+MMB: toggle." % selected_cables().size())
	elif not is_instance_valid(_selection_editor):
		var cables := selected_cables()
		if cables.is_empty():
			interactor.message_posted.emit("Select cables with Shift+middle-click or F6 first.")
			return
		_selection_editor = load("res://n0m4d/cable_editor.gd").new()
		get_tree().root.add_child(_selection_editor)
		_selection_editor.setup(self, cables[0], false, true)

func mods_folder() -> String:
	return OS.get_executable_path().get_base_dir().path_join("N0M4DMods")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	preferences.load("user://n0m4d.cfg")
	defaults = CableAPI.sanitise(preferences.get_value("cut", "lighting", {}))
	defaults.enabled = bool(preferences.get_value("cut", "enabled", false))
	defaults.strength = clampf(float(preferences.get_value("cut", "strength", 1.0)), 0.0, 8.0)
	_discover()
	print(TOOL_NAME, " API v1 ready; profile: ", OS.get_user_data_dir())

func _save_preferences() -> void:
	if preferences.save("user://n0m4d.cfg") != OK:
		push_error("N0M4D: settings could not be saved")

func retain_defaults(enabled: bool, strength: float) -> void:
	defaults.enabled = enabled
	defaults.strength = clampf(strength, 0.0, 8.0)
	preferences.set_value("cut", "enabled", defaults.enabled)
	preferences.set_value("cut", "strength", defaults.strength)
	_save_preferences()

func retain_lighting(input: Dictionary) -> void:
	defaults = CableAPI.sanitise(input)
	preferences.set_value("cut", "lighting", defaults)
	retain_defaults(defaults.enabled, defaults.strength)

func prepare_cut(cable: Node) -> void:
	if lighting_enabled:
		CableAPI.set_settings(cable, defaults)
	cable_prepared.emit(cable)

func enabled(id: String) -> bool:
	return catalog.has(id) and bool(preferences.get_value("mods", id, catalog[id].manifest.get("enabled", false)))

func _discover() -> void:
	var directories := DirAccess.get_directories_at(mods_folder())
	directories.sort()
	for directory in directories:
		var path := mods_folder().path_join(directory)
		var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(path.path_join("mod.json")))
		if not manifest is Dictionary:
			failures.append(directory + ": invalid manifest")
			continue
		var id := str(manifest.get("id", ""))
		if id.is_empty() or catalog.has(id):
			failures.append(directory + ": missing or duplicate ID")
			continue
		var compatible: bool = manifest.get("api", 0) == API_VERSION and manifest.get("game_build", "") == "26908361" and manifest.get("requires", []) is Array
		catalog[id] = {"path": path, "manifest": manifest, "compatible": compatible, "error": "" if compatible else "Incompatible game/API"}
	for id in catalog:
		if enabled(id):
			_start_mod(id, [])

func _start_mod(id: String, visiting: Array) -> bool:
	if loaded.has(id):
		return true
	if not catalog.has(id) or not catalog[id].compatible or not enabled(id):
		return false
	if visiting.has(id):
		catalog[id].error = "Cyclic dependency"
		return false
	var chain := visiting.duplicate()
	chain.append(id)
	for dependency in catalog[id].manifest.get("requires", []):
		if not _start_mod(str(dependency), chain):
			catalog[id].error = "Enable required mod: " + str(dependency)
			return false
	var script = load(catalog[id].path.path_join("main.gd"))
	if script == null or not script.can_instantiate():
		catalog[id].error = "Script failed to load"
		return false
	var instance = script.new()
	if not instance is Node or not instance.has_method("start"):
		if instance is Node:
			instance.free()
		catalog[id].error = "Expected Node with start(api)"
		return false
	add_child(instance)
	loaded[id] = instance
	instance.start(self)
	catalog[id].error = ""
	mod_loaded.emit(id)
	return true

func set_mod_enabled(id: String, wanted: bool) -> bool:
	if not catalog.has(id) or not catalog[id].compatible:
		return false
	if not wanted:
		for other in loaded:
			if catalog[other].manifest.get("requires", []).has(id):
				catalog[id].error = "Disable dependent mod first: " + str(other)
				return false
	preferences.set_value("mods", id, wanted)
	_save_preferences()
	if wanted:
		return _start_mod(id, [])
	if loaded.has(id):
		var instance = loaded[id]
		if not instance.has_method("stop"):
			catalog[id].error = "Restart game to finish disabling"
			return true
		instance.stop()
		instance.queue_free()
		loaded.erase(id)
	catalog[id].error = ""
	return true

func set_lighting_enabled(value: bool) -> void:
	lighting_enabled = value
	if not value:
		clear_selection()
	for cable in get_tree().get_nodes_in_group(&"cables"):
		cable.set("_display_written", false)
		cable.repaint_display()
	for rack in get_tree().get_nodes_in_group(&"racks"):
		if not value:
			RackAPI.restore_native(rack)
		elif is_instance_valid(rack.get("_leds")):
			rack.get("_leds").set_meta("n0m4d_dirty", true)
	refresh_glow()

func _process(delta: float) -> void:
	_elapsed += delta
	_tick += delta
	_glow_tick += delta
	if _tick < 1.0 / 30.0:
		return
	_tick = 0.0
	for rack in get_tree().get_nodes_in_group(&"racks"):
		if not rack.has_meta("n0m4d_restored"):
			rack.set_meta("n0m4d_restored", true)
			var saved: Variant = SaveManager.get_state().get(RackAPI.KEY, {})
			if saved is Dictionary and saved.get(str(rack.rack_index), null) is Dictionary:
				RackAPI.set_effect(rack, saved[str(rack.rack_index)], false)
		if lighting_enabled:
			RackAPI.animate(rack, _elapsed)
	if _glow_tick >= 0.25:
		_glow_tick = 0.0
		refresh_glow()

func refresh_glow() -> void:
	var wanted := false
	if lighting_enabled:
		for cable in get_tree().get_nodes_in_group(&"cables"):
			var config := CableAPI.settings(cable)
			if (config.enabled and config.strength > 0.0) or (config.animated and config.trail_strength > 0.0):
				wanted = true
	for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
		var env: Environment = node.environment
		if env == null:
			continue
		if wanted and not _glow_originals.has(env):
			var state := {}
			for key in ["glow_enabled", "glow_intensity", "glow_bloom", "glow_hdr_threshold", "glow_blend_mode"]:
				state[key] = env.get(key)
			_glow_originals[env] = state
			env.glow_enabled = true
			env.glow_intensity = 0.85
			env.glow_bloom = 0.0
			env.glow_hdr_threshold = 2.0
			env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	if not wanted:
		for env in _glow_originals:
			for key in _glow_originals[env]:
				env.set(key, _glow_originals[env][key])
		_glow_originals.clear()

func open_manager() -> void:
	if is_instance_valid(_manager):
		return
	_manager = load("res://n0m4d/manager.gd").new()
	get_tree().root.add_child(_manager)
	_manager.setup(self)

func open_rack_editor(view: Node) -> void:
	if not lighting_enabled:
		return
	if is_instance_valid(view.get_node_or_null("N0M4DRackEditor")):
		return
	var editor = load("res://n0m4d/rack_editor.gd").new()
	editor.name = "N0M4DRackEditor"
	view.add_child(editor)
	editor.setup(view, self)

