extends CanvasLayer
var api: Node
var sheet: SettingsSheet
var was_paused := false

func setup(loader: Node) -> void:
	api = loader
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	was_paused = get_tree().paused
	get_tree().paused = true
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.8)
	root.add_child(dim)
	sheet = SettingsSheet.new()
	var scroll := SettingsSheet.scroll_well(root, sheet)
	sheet.title_text = api.TOOL_NAME
	sheet.begin("INSTALLED MODS", "ENABLE / DISABLE")
	for id in api.catalog:
		var entry: Dictionary = api.catalog[id]
		var button := sheet.add_switch(str(entry.manifest.get("name", id)), str(entry.get("error", "")))
		button.name = str(id)
		button.disabled = not entry.compatible
		var row = sheet.rows().back()
		row.ticked = api.enabled(id)
		button.pressed.connect(func():
			api.set_mod_enabled(id, not api.enabled(id))
			row.ticked = api.enabled(id)
			# Fixed-height status line avoids rebuilding controls or losing focus.
			_status(str(api.catalog[id].error))
			row.queue_redraw())
	sheet.add_line("Open mods folder", "").pressed.connect(func(): OS.shell_open(api.mods_folder()))
	sheet.add_line("Back", "ESC").pressed.connect(close)
	sheet.finish()
	sheet.draw_at_menu_scale()
	SettingsSheet.set_well_air(scroll, get_viewport().get_visible_rect().size, 0.8)
	root.resized.connect(func():
		sheet.draw_at_menu_scale()
		SettingsSheet.set_well_air(scroll, get_viewport().get_visible_rect().size, 0.8))

func _status(message: String) -> void:
	if message.is_empty():
		return
	var dialog := AcceptDialog.new()
	dialog.dialog_text = message
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(dialog.queue_free)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	get_tree().paused = was_paused
	queue_free()
