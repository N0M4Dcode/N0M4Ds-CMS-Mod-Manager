extends CanvasLayer
var view: Node
var api: Node
var rack: Node
var config: Dictionary
var form: SettingsSheet
var picker_dialog: PopupPanel
var picker: ColorPicker
var palette_dialog: PopupPanel
var _colour_key := "colour_a"
var _colour_rows: Dictionary = {}

func setup(native_view: Node, loader: Node) -> void:
	view = native_view
	api = loader
	rack = view.current_rack()
	config = api.RackAPI.settings(rack)
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	view.get("_canvas").visible = false
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	form = SettingsSheet.new()
	var scroll := SettingsSheet.scroll_well(root, form)
	form.begin("RACK %d · CUSTOM LEDs" % rack.rack_index, "N0M4D's Lighting Tools Mod")
	var unlocked: bool = RackLeds.unlocked()
	var toggle := form.add_switch("Custom LEDs", "" if unlocked else "Purchase the rack LED upgrade first.")
	toggle.disabled = not unlocked
	var toggle_row = form.rows().back()
	toggle_row.ticked = config.enabled
	toggle.pressed.connect(func():
		config.enabled = not config.enabled
		toggle_row.ticked = config.enabled
		toggle_row.queue_redraw()
		_apply())
	var effects := form.add_choice("Effect", "")
	effects.disabled = not unlocked
	var effects_row = form.rows().back()
	effects_row.figure_text = api.RackAPI.EFFECTS[config.effect]
	var options := PopupMenu.new()
	add_child(options)
	for effect in api.RackAPI.EFFECTS:
		options.add_item(effect)
	effects.pressed.connect(func(): options.popup_centered(Vector2i(360, 260)))
	options.id_pressed.connect(func(index: int):
		config.effect = index
		palette_dialog.set_bidirectional(index == 7)
		effects_row.figure_text = api.RackAPI.EFFECTS[index]
		effects_row.queue_redraw()
		_apply())
	for key in ["colour_a", "colour_b"]:
		var button := form.add_choice("Colour A" if key == "colour_a" else "Colour B", "")
		button.name = key
		button.disabled = not unlocked
		var row = form.rows().back()
		row.figure_text = "#" + str(config[key]).to_upper()
		_colour_rows[key] = row
		button.pressed.connect(func(): _pick_colour(key))
	palette_dialog = load("res://n0m4d/palette_editor.gd").new()
	add_child(palette_dialog)
	palette_dialog.setup(config.palette)
	palette_dialog.set_bidirectional(config.effect == 7)
	form.add_line("Edit palette", "Numbered colours").pressed.connect(func(): palette_dialog.popup_centered())
	form.add_line("+ Add colour", "Up to 16").pressed.connect(func():
		palette_dialog.add_colour()
		palette_dialog.popup_centered())
	palette_dialog.changed.connect(func(value: Array):
		config.palette = value
		config.colour_a = value[0]
		config.colour_b = value[1] if value.size() > 1 else value[0]
		for key in ["colour_a", "colour_b"]:
			_colour_rows[key].figure_text = "#" + config[key].to_upper()
			_colour_rows[key].queue_redraw()
		_apply())
	for key in ["speed", "brightness"]:
		var slider := form.add_level("Speed" if key == "speed" else "Brightness", 0.1 if key == "speed" else 0.0, 4.0, 0.05)
		slider.name = key
		slider.set_meta("n0m4d_decimal", true)
		slider.editable = unlocked
		slider.value = config[key]
		var row = form.rows().back()
		row.figure_text = "%.2fx" % slider.value
		slider.value_changed.connect(func(value: float):
			config[key] = value
			row.figure_text = "%.2fx" % value
			row.queue_redraw()
			_apply())
	form.add_line("Game presets", "").pressed.connect(_presets)
	form.add_line("Back", "ESC").pressed.connect(close)
	form.finish()
	form.draw_at_menu_scale()
	SettingsSheet.set_well_air(scroll, get_viewport().get_visible_rect().size, 0.88)
	root.resized.connect(func():
		form.draw_at_menu_scale()
		SettingsSheet.set_well_air(scroll, get_viewport().get_visible_rect().size, 0.88))
	picker_dialog = PopupPanel.new()
	add_child(picker_dialog)
	var column := VBoxContainer.new()
	picker_dialog.add_child(column)
	picker = ColorPicker.new()
	picker.custom_minimum_size = Vector2(440, 450)
	picker.edit_alpha = false
	column.add_child(picker)
	var done := Button.new()
	done.text = "Done"
	column.add_child(done)
	done.pressed.connect(picker_dialog.hide)
	picker.color_changed.connect(func(colour: Color):
		config[_colour_key] = colour.to_html(false)
		var index := 0 if _colour_key == "colour_a" else 1
		if config.palette.size() > index:
			config.palette[index] = colour.to_html(false)
			palette_dialog.colours = config.palette.duplicate()
			palette_dialog._rebuild_rows()
		_colour_rows[_colour_key].figure_text = "#" + colour.to_html(false).to_upper()
		_colour_rows[_colour_key].queue_redraw()
		_apply())

func _pick_colour(key: String) -> void:
	_colour_key = key
	picker.color = Color.html(config[key])
	picker_dialog.popup_centered()

func _apply() -> void:
	api.RackAPI.set_effect(rack, config)
	api.RackAPI.animate(rack, api.get("_elapsed"))

func _presets() -> void:
	config.enabled = false
	_apply()
	view.set("_page", int(RackCustomiseView.Page.LEDS))
	view.get("_canvas").visible = true
	view.refresh()
	queue_free()

func close() -> void:
	if is_instance_valid(view):
		view.set("_page", int(RackCustomiseView.Page.ROOT))
		view.get("_canvas").visible = true
		view.refresh()
	queue_free()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not picker_dialog.visible and not palette_dialog.visible:
		get_viewport().set_input_as_handled()
		close()
