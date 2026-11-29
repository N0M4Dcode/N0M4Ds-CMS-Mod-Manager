extends CanvasLayer
var api: Node
var cable: Node
var for_cuts := false
var config: Dictionary
var form: SettingsSheet
var palette_dialog: PopupPanel
var colour_dialog: PopupPanel
var batch := false
var _owns_pause := false
var _old_mouse: int

func setup(loader: Node, target: Node, next_cuts: bool, selected: bool = false) -> void:
	api = loader
	batch = selected
	if batch:
		_owns_pause = not get_tree().paused
		_old_mouse = Input.mouse_mode
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cable = target
	for_cuts = next_cuts
	config = api.defaults.duplicate(true) if for_cuts else (api.CableAPI.settings(cable) if is_instance_valid(cable) else api.CableAPI.defaults())
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	form = SettingsSheet.new()
	var scroll := SettingsSheet.scroll_well(root, form)
	form.title_text = "N0M4D's Lighting Tools Mod"
	form.begin("NEXT-CUT LIGHTING" if for_cuts else "CABLE COLOURS & ANIMATION", "Hold a cable to edit it" if not for_cuts and not is_instance_valid(cable) else "Independent jacket, emission and trails")
	_switch("Custom jacket colour", "jacket_override")
	_colour("Jacket colour (no glow)", "jacket_colour")
	_switch("Steady emission", "enabled")
	_level("Emission strength", "strength", 0.0, 8.0)
	_switch("Custom emission colour", "emission_custom")
	_colour("Emission colour", "emission_colour")
	_switch("Animated lighting / trails", "animated")
	var effect := form.add_choice("Lighting mode", "")
	var effect_row = form.rows().back()
	effect_row.figure_text = api.CableAPI.EFFECTS[config.effect]
	var menu := PopupMenu.new()
	add_child(menu)
	for name in api.CableAPI.EFFECTS:
		menu.add_item(name)
	effect.pressed.connect(func(): menu.popup_centered(Vector2i(400, 340)))
	menu.id_pressed.connect(func(index: int):
		config.effect = index
		palette_dialog.set_bidirectional(index == 7)
		effect_row.figure_text = api.CableAPI.EFFECTS[index]
		effect_row.queue_redraw()
		_apply())
	palette_dialog = load("res://n0m4d/palette_editor.gd").new()
	add_child(palette_dialog)
	palette_dialog.setup(config.palette)
	palette_dialog.set_bidirectional(config.effect == 7)
	var palette := form.add_choice("Edit palette", "")
	var palette_row = form.rows().back()
	palette_row.figure_text = "%d colours" % config.palette.size()
	palette.pressed.connect(func(): palette_dialog.popup_centered())
	form.add_line("+ Add colour", "Up to 16").pressed.connect(func():
		palette_dialog.add_colour()
		palette_dialog.popup_centered())
	palette_dialog.changed.connect(func(value: Array):
		config.palette = value
		palette_row.figure_text = "%d colours" % value.size()
		palette_row.queue_redraw()
		_apply())
	_level("Animation strength", "trail_strength", 0.0, 8.0)
	_level("Speed", "speed", 0.1, 4.0)
	_level("Data speed variation", "variation", 0.0, 1.0)
	_level("Trail length", "width", 0.02, 0.8, 0.01)
	_level("Spacing (metres)", "spacing", 0.1, 4.0)
	if batch:
		var apply_button := form.add_line("Apply to %d selected cables" % api.selected_cables().size(), "Copies all settings above")
		var apply_row = form.rows().back()
		apply_button.pressed.connect(func():
			var count: int = api.apply_selection(config)
			apply_row.figure_text = "Applied to %d" % count
			apply_row.queue_redraw())
		form.add_line("Clear selection & close", "").pressed.connect(func():
			api.clear_selection()
			queue_free())
	form.add_line("Back", "ESC").pressed.connect(queue_free)
	form.finish()
	form.draw_at_menu_scale()
	SettingsSheet.set_well_air(scroll, get_viewport().get_visible_rect().size, 0.88)
	root.resized.connect(func():
		form.draw_at_menu_scale()
		SettingsSheet.set_well_air(scroll, get_viewport().get_visible_rect().size, 0.88))

func _apply() -> void:
	if batch:
		return
	if for_cuts:
		api.retain_lighting(config)
	elif is_instance_valid(cable):
		api.CableAPI.set_settings(cable, config)

func _switch(label: String, key: String) -> void:
	var button := form.add_switch(label, "")
	button.name = key
	var row = form.rows().back()
	row.ticked = config[key]
	button.pressed.connect(func():
		config[key] = not config[key]
		row.ticked = config[key]
		row.queue_redraw()
		_apply())

func _level(label: String, key: String, low: float, high: float, step: float = 0.05) -> void:
	var slider := form.add_level(label, low, high, step)
	slider.name = key
	slider.set_meta("n0m4d_decimal", true)
	slider.value = config[key]
	var row = form.rows().back()
	row.figure_text = "%.2f" % slider.value
	slider.value_changed.connect(func(value: float):
		config[key] = value
		row.figure_text = "%.2f" % value
		row.queue_redraw()
		_apply())

func _colour(label: String, key: String) -> void:
	var button := form.add_choice(label, "")
	var row = form.rows().back()
	row.figure_text = "#" + config[key]
	button.pressed.connect(func():
		if is_instance_valid(colour_dialog):
			colour_dialog.queue_free()
		colour_dialog = PopupPanel.new()
		add_child(colour_dialog)
		var picker := ColorPicker.new()
		picker.edit_alpha = false
		picker.color = Color.html(config[key])
		colour_dialog.add_child(picker)
		picker.color_changed.connect(func(value: Color):
			config[key] = value.to_html(false)
			row.figure_text = "#" + config[key]
			row.queue_redraw()
			_apply())
		colour_dialog.popup_centered())

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if palette_dialog.visible or (is_instance_valid(colour_dialog) and colour_dialog.visible):
			return
		get_viewport().set_input_as_handled()
		queue_free()

func _exit_tree() -> void:
	if _owns_pause:
		get_tree().paused = false
		Input.mouse_mode = _old_mouse
