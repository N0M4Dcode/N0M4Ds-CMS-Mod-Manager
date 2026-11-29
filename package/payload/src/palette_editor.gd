extends PopupPanel
signal changed(palette: Array)
var colours: Array = []
var rows: VBoxContainer
var add_button: Button
var bidirectional := false
var labels: Array[Label] = []

func set_bidirectional(value: bool) -> void:
	bidirectional = value
	for index in labels.size():
		labels[index].text = (("←\n" if index % 2 == 0 else "→\n") if bidirectional else "") + "Colour %d" % (index + 1)

func setup(input: Array) -> void:
	colours = input.duplicate()
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.07, 0.08, 0.1, 1.0)
	background.content_margin_left = 18
	background.content_margin_right = 18
	background.content_margin_top = 16
	background.content_margin_bottom = 16
	add_theme_stylebox_override("panel", background)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(440, 360)
	add_child(column)
	var title := Label.new()
	title.text = "Animation palette (1-16 colours)"
	column.add_child(title)
	add_button = Button.new()
	add_button.text = "+ Add colour"
	column.add_child(add_button)
	add_button.pressed.connect(add_colour)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(440, 300)
	column.add_child(scroll)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	var done := Button.new()
	done.text = "Done"
	column.add_child(done)
	done.pressed.connect(hide)
	_rebuild_rows()

func add_colour() -> void:
	if colours.size() >= 16:
		return
	colours.append(Color.from_hsv(fposmod(colours.size() * 0.618034, 1.0), 0.85, 1.0).to_html(false))
	_rebuild_rows()
	changed.emit(colours.duplicate())

func _rebuild_rows() -> void:
	labels.clear()
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	for index in colours.size():
		var row := HBoxContainer.new()
		rows.add_child(row)
		var label := Label.new()
		label.text = "Colour %d" % (index + 1)
		labels.append(label)
		label.custom_minimum_size.x = 100
		label.add_theme_font_size_override("font_size", 20)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(label)
		var picker := ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(230, 54)
		picker.edit_alpha = false
		picker.color = Color.html(colours[index])
		row.add_child(picker)
		picker.color_changed.connect(func(value: Color):
			colours[index] = value.to_html(false)
			changed.emit(colours.duplicate()))
		var remove := Button.new()
		remove.text = "-"
		remove.tooltip_text = "Remove colour %d" % (index + 1)
		remove.disabled = colours.size() <= 1
		row.add_child(remove)
		remove.pressed.connect(func():
			colours.remove_at(index)
			_rebuild_rows()
			changed.emit(colours.duplicate()))
	add_button.disabled = colours.size() >= 16
	set_bidirectional(bidirectional)
