extends Node
const API = preload("res://n0m4d/cable_api.gd")
var passed := 0
var failed := 0
func check(value: bool, label: String) -> void:
	if value:
		passed += 1
		print("PASS: ", label)
	else:
		failed += 1
		push_error("FAIL: " + label)

func _ready() -> void:
	call_deferred("run")

func run() -> void:
	var loader = get_node("/root/N0M4D")
	check(loader.loaded.has("example-observer"), "manifest discovers reusable example mod")
	var cable := Cable.new()
	add_child(cable)
	cable.configure("", "", Color.CYAN, 0.08, 123)
	cable._material = Cable.new_jacket_material()
	cable.repaint_display()
	var before := cable.to_save_dict()
	check(not API.settings(cable).enabled, "existing cable defaults off")
	API.set_emission(cable, true, 2.5)
	check(cable._material.emission.get_luminance() > 0.0, "emission changes material")
	var energy := cable._material.emission * cable._material.emission_energy_multiplier
	cable.repaint_display()
	check(energy.is_equal_approx(cable._material.emission * cable._material.emission_energy_multiplier), "repaint does not accumulate emission")
	var row := cable.to_save_dict()
	check(row[API.KEY].enabled and row[API.KEY].strength == 2.5, "per-cable save fields")
	for key in before:
		if key != API.KEY:
			check(before[key] == row[key], "unchanged native field: " + key)
	var restored := Cable.new()
	add_child(restored)
	restored.configure("", "", Color.CYAN, 0.08, 123)
	restored._material = Cable.new_jacket_material()
	API.restore(restored, JSON.parse_string(JSON.stringify(row))[API.KEY])
	check(API.settings(restored) == API.settings(cable), "JSON round trip")
	API.set_emission(restored, true, 100)
	check(API.settings(restored).strength == 8.0, "strength upper bound")
	API.set_emission(restored, true, NAN)
	check(API.settings(restored).strength == 1.0, "nonfinite input sanitised")
	cable.set_display_state(Cable.Display.ROUTE_LIT)
	var route := cable._material.emission * cable._material.emission_energy_multiplier
	API.set_emission(cable, false, 2.5)
	check(route.is_equal_approx(cable._material.emission * cable._material.emission_energy_multiplier), "route cue takes priority")
	cable.set_display_state(Cable.Display.NORMAL)
	check(cable._material.emission_energy_multiplier == 0.0, "disable restores plain material")
	loader.retain_defaults(true, 3.25)
	loader.prepare_cut(restored)
	check(API.settings(restored).enabled and API.settings(restored).strength == 3.25, "next cut inherits retained defaults")
	if loader.loaded.has("example-observer"):
		check(loader.loaded["example-observer"].observed_count > 0, "mod receives API event")
	var file := ConfigFile.new()
	check(file.load("user://n0m4d.cfg") == OK and file.get_value("cut", "strength") == 3.25, "defaults persist on disk")
	loader.retain_defaults(false, 1.0)
	var rack := Rack.new()
	rack.rack_leds = RackLeds.Kind.CYAN
	check(rack.rack_leds == RackLeds.Kind.CYAN, "native rack LED selection")
	rack.rack_leds = RackLeds.Kind.MAGENTA
	check(rack.rack_leds == RackLeds.Kind.MAGENTA, "native rack LED reselection")
	rack.free()
	var pause := PauseMenu.new()
	add_child(pause)
	check(pause.sheet().rows().size() == 7, "native pause menu contains mod row")
	pause._n0m4d_open()
	check(pause._n0m4d_settings.title_text == "N0M4D's Lighting Tools Mod", "native pause editor uses Lighting Tools branding")
	check(pause._n0m4d_settings.rows().size() == 7, "native switches, two sliders and lighting editor links")
	var original_form = pause._n0m4d_settings
	pause._root.visible = true
	pause._root.modulate.a = 1.0
	await get_tree().create_timer(0.6).timeout
	pause._n0m4d_settings.rows()[2].button().pressed.emit()
	check(loader.defaults.enabled, "native next-cuts control works")
	check(pause._n0m4d_settings == original_form and not pause.sheet().is_flipping(), "toggle retains the same form without page reload")
	pause._n0m4d_settings.rows()[2].button().pressed.emit()
	check(not loader.defaults.enabled, "repeated toggle reads fresh state")
	var next_slider: HSlider = pause._n0m4d_settings.rows()[3].control
	next_slider.value = 3.1
	check(is_equal_approx(loader.defaults.strength, 3.1), "native slider updates retained strength")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://native-menu.png")
	loader.retain_defaults(false, 1.0)
	pause.queue_free()
	cable.queue_free()
	restored.queue_free()
	await get_tree().process_frame
	check(SaveManager.load_game(0), "load copied real save")
	var room = load("res://scenes/server_room.tscn").instantiate()
	add_child(room)
	var deadline := Time.get_ticks_msec() + 90000
	while not room.is_generation_complete() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	check(room.is_generation_complete(), "real saved room builds")
	var rack_view := RackCustomiseView.new()
	add_child(rack_view)
	var target_rack = get_tree().get_first_node_in_group(Rack.GROUP_NAME)
	check(rack_view.open_for(target_rack), "native rack customisation opens")
	var wanted_led: int = RackLeds.Kind.CYAN if target_rack.rack_leds != RackLeds.Kind.CYAN else RackLeds.Kind.MAGENTA
	var allowed := RackLeds.unlocked()
	check(loader.RackAPI.choose_led(rack_view, wanted_led) == allowed, "rack API respects native LED ownership")
	if allowed:
		check(target_rack.rack_leds == wanted_led, "rack API selects native LED colour")
		rack_view.show_page(RackCustomiseView.Page.LEDS)
		var editor = rack_view.get_node("N0M4DRackEditor")
		check(editor.picker is ColorPicker, "rack editor contains real RGB colour picker")
		editor.form.rows()[0].button().pressed.emit()
		for child in editor.get_children():
			if child is PopupMenu:
				child.id_pressed.emit(1)
		check(editor.config.enabled and editor.config.effect == 1, "rack switch and effect selector apply in place")
		editor.picker.color_changed.emit(Color(1.0, 0.1, 0.2))
		check(loader.RackAPI.settings(target_rack).colour_a == Color(1.0, 0.1, 0.2).to_html(false), "picker updates the selected rack")
		var wave: Dictionary = loader.RackAPI.settings(target_rack)
		check(not loader.RackAPI.sample(wave, 0.1, 0.0).is_equal_approx(loader.RackAPI.sample(wave, 0.1, 1.0)), "colour wave animates over time")
		for effect in range(7):
			wave.effect = effect
			var sampled: Color = loader.RackAPI.sample(wave, 0.3, 1.25)
			check(is_finite(sampled.r) and is_finite(sampled.g) and is_finite(sampled.b), "effect %d produces finite colour" % effect)
		wave.effect = 1
		loader.RackAPI.set_effect(target_rack, wave)
		loader.RackAPI.animate(target_rack, 0.0)
		var before_led: Color = target_rack._leds.multimesh.get_instance_color(0)
		loader.RackAPI.animate(target_rack, 1.0)
		if DisplayServer.get_name() != "headless":
			check(not before_led.is_equal_approx(target_rack._leds.multimesh.get_instance_color(0)), "animation updates actual rack mesh")
		else:
			print("SKIP: GPU mesh readback requires graphical verification")
		if DisplayServer.get_name() != "headless":
			await get_tree().create_timer(0.3).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("user://rack-editor.png")
			editor._pick_colour("colour_a")
			await get_tree().create_timer(0.2).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("user://rack-picker.png")
			editor.picker_dialog.hide()
	rack_view.close_view()
	rack_view.queue_free()
	var cables := get_tree().get_nodes_in_group(&"cables")
	check(not cables.is_empty(), "saved cables restored")
	if not cables.is_empty():
		API.set_emission(cables[0], true, 2.75)
		var state: Dictionary = room.write_state()
		var found := false
		for item in state.get("cables", []):
			if item.get(API.KEY, {}).get("strength", 0.0) == 2.75:
				found = true
		check(found, "room save includes per-cable emission")
		SaveManager.set_state(state)
		check(SaveManager.save_current(), "isolated real save writes")
	room.queue_free()
	await get_tree().process_frame
	check(SaveManager.load_game(0), "reload isolated save")
	room = load("res://scenes/server_room.tscn").instantiate()
	add_child(room)
	deadline = Time.get_ticks_msec() + 90000
	while not room.is_generation_complete() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var found_restored := false
	for lead in get_tree().get_nodes_in_group(&"cables"):
		if API.settings(lead).strength == 2.75 and API.settings(lead).enabled:
			found_restored = true
	check(found_restored, "real room reload retains emission")
	await get_tree().process_frame
	await get_tree().create_timer(0.1).timeout
	var custom_found := false
	for restored_rack in get_tree().get_nodes_in_group(Rack.GROUP_NAME):
		if loader.RackAPI.settings(restored_rack).enabled:
			custom_found = true
	check(custom_found, "real room reload retains custom rack animation")
	var cutter = get_tree().get_first_node_in_group(&"cut_controller")
	var stocks := get_tree().get_nodes_in_group(&"cable_stock")
	loader.retain_defaults(true, 1.75)
	var started := false
	for stock in stocks:
		if not stock.is_locked():
			started = cutter.begin_pull(stock)
			break
	check(started, "native cable pull begins")
	if started:
		cutter.finish_crimp_now()
		cutter.pay_out(1.0)
		check(cutter.cut(), "native cut succeeds")
		cutter.finish_crimp_now()
		var interactor = get_tree().get_first_node_in_group(&"interactor")
		var held = interactor.get_held_cable()
		for frame in 3:
			await get_tree().process_frame
		check(is_instance_valid(held) and API.settings(held).strength == 1.75 and API.settings(held).enabled, "finished cable retains cut settings")
		var live_pause := PauseMenu.new()
		add_child(live_pause)
		live_pause._n0m4d_open()
		var cable_slider: HSlider = live_pause._n0m4d_settings.rows()[1].control
		cable_slider.value = 3.0
		check(API.settings(held).strength == 3.0, "slider edits the actual held cable")
		if held._material == null:
			check(false, "held cable material is ready")
			print("N0M4D TEST RESULT: %d passed, %d failed" % [passed, failed])
			get_tree().quit(1)
			return
		check(held._material.emission_energy_multiplier >= 12.0, "3x has strong HDR output")
		var form_identity = live_pause._n0m4d_settings
		live_pause._n0m4d_settings.rows()[0].button().pressed.emit()
		check(not API.settings(held).enabled, "live cable switch turns off")
		live_pause._n0m4d_settings.rows()[0].button().pressed.emit()
		check(API.settings(held).enabled and live_pause._n0m4d_settings == form_identity, "live cable switch turns on without replacing controls")
		check(loader.set_mod_enabled(loader.LED_ID, false), "manager disables lighting mod")
		check(held._material.emission_energy_multiplier < 12.0 and API.settings(held).enabled, "disable removes effect but preserves settings")
		check(loader.set_mod_enabled(loader.LED_ID, true), "manager re-enables lighting mod")
		check(held._material.emission_energy_multiplier >= 12.0, "re-enable restores saved appearance")
		API.set_emission(held, true, 1.75)
		live_pause.queue_free()
		var inventory = get_tree().get_first_node_in_group(&"cable_inventory")
		check(inventory.stash_held(), "emissive cable enters native inventory")
		check(API.settings(held).strength == 1.75, "inventory retains emission")
	loader.retain_defaults(false, 1.0)
	room.queue_free()
	await get_tree().process_frame
	var main_menu = load("res://scenes/main_menu.tscn").instantiate()
	add_child(main_menu)
	var tool_row: MenuSheetRow = null
	for entry in main_menu.get("_sheet").rows():
		if entry.label_text == loader.TOOL_NAME:
			tool_row = entry
	check(tool_row != null, "main menu contains N0M4D's Mod tool")
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://main-menu.png")
	tool_row.chosen.emit()
	check(is_instance_valid(loader.get("_manager")), "main menu opens mod manager")
	loader.get("_manager").close()
	main_menu.queue_free()
	await get_tree().process_frame
	loader.open_manager()
	var manager = loader.get("_manager")
	var manager_form = manager.sheet
	var mod_button = manager_form.find_child(loader.LED_ID, true, false)
	check(mod_button != null, "manager lists named lighting mod")
	mod_button.pressed.emit()
	check(not loader.lighting_enabled, "manager UI disables mod immediately")
	mod_button.pressed.emit()
	check(loader.lighting_enabled and manager.sheet == manager_form, "manager UI re-enables without rebuilding")
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(0.2).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://mod-manager.png")
	manager.close()
	await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		await visual_probe(loader)
	await lighting_checks(loader)
	if DisplayServer.get_name() != "headless":
		await trail_visual_probe(loader)
		await trail_direction_regression()
	print("N0M4D TEST RESULT: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed else 0)

func visual_probe(loader: Node) -> void:
	var stage := Node3D.new()
	add_child(stage)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.035, 0.045, 0.065)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.3
	stage.add_child(world)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.position = Vector3(0, 0, 4.0)
	camera.current = true
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = Vector3(-35, -25, 0)
	lamp.light_energy = 0.4
	stage.add_child(lamp)
	for index in 3:
		var cable := Cable.new()
		stage.add_child(cable)
		cable.configure("", "", Color(0.03, 0.24, 0.45), 0.0, index)
		cable._material = Cable.new_jacket_material()
		cable.repaint_display()
		API.set_emission(cable, index > 0, 3.0 if index == 2 else 1.0)
		var mesh := MeshInstance3D.new()
		var tube := CylinderMesh.new()
		tube.top_radius = 0.045
		tube.bottom_radius = 0.045
		tube.height = 1.8
		mesh.mesh = tube
		mesh.material_override = cable._material
		mesh.position.x = float(index - 1) * 0.9
		stage.add_child(mesh)
		var label := Label3D.new()
		label.text = ["OFF", "1x", "3x"][index]
		label.position = Vector3(mesh.position.x, -1.15, 0)
		label.font_size = 64
		stage.add_child(label)
	loader.refresh_glow()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://cable-emission-comparison.png")
	check(world.environment.glow_enabled, "cable bloom enabled in rendered scene")
	stage.queue_free()
	await get_tree().process_frame

func lighting_checks(loader: Node) -> void:
	var first := Cable.new()
	var second := Cable.new()
	add_child(first)
	add_child(second)
	for cable in [first, second]:
		cable.configure("", "", Color.CYAN, 0.0, 12)
		cable._material = Cable.new_jacket_material()
		cable.repaint_display()
	var config := API.defaults()
	config.jacket_override = true
	config.jacket_colour = "ff0000"
	API.set_settings(first, config)
	check(first._material.albedo_color.is_equal_approx(Color.RED) and first._material.emission_energy_multiplier == 0.0, "jacket recolour without emission")
	config.animated = true
	config.palette = ["ff0000", "0000ff", "00ff00", "ffff00"]
	API.set_settings(first, config)
	check(first._material.next_pass is ShaderMaterial and not API.settings(first).enabled, "trails work with steady emission off")
	check(first._material.next_pass.get_shader_parameter("palette_count") == 4, "four-colour palette reaches shader")
	var json: Dictionary = JSON.parse_string(JSON.stringify(first.to_save_dict()))
	API.restore(second, json[API.KEY])
	check(API.settings(first) == API.settings(second), "all lighting settings survive cable JSON round trip")
	loader.retain_lighting(config)
	loader.prepare_cut(second)
	check(API.settings(second).palette == config.palette and API.settings(second).animated, "new cuts inherit palette and animation")
	loader.retain_lighting(API.defaults())
	var saved := ConfigFile.new()
	saved.load("user://n0m4d.cfg")
	check(saved.get_value("cut", "lighting").palette == API.defaults().palette, "full next-cut lighting persisted")
	loader.toggle_selection(first)
	loader.toggle_selection(second)
	check(loader.selected_cables().size() == 2, "multiple cables selected without disconnecting")
	config.strength = 4.5
	check(loader.apply_selection(config) == 2 and API.settings(second).strength == 4.5, "batch settings apply to both selected cables")
	loader.toggle_selection(second)
	config.strength = 2.0
	loader.apply_selection(config)
	check(API.settings(second).strength == 4.5, "unselected cable is unchanged")
	loader.clear_selection()
	check(not first.has_meta("n0m4d_selected") and loader.selected_cables().is_empty(), "selection clears without saved selection metadata")
	var editor = load("res://n0m4d/cable_editor.gd").new()
	add_child(editor)
	editor.setup(loader, first, false)
	var identity = editor.form
	var palette = editor.palette_dialog
	palette.add_colour()
	check(API.settings(first).palette.size() == 5 and editor.form == identity, "plus button adds a cable colour without menu reload")
	check(palette.labels[0].text.begins_with("←") and palette.labels[1].text.begins_with("→") and palette.labels[4].text.begins_with("←"), "odd palette colours point left; even point right")
	for i in 20:
		palette.add_colour()
	check(palette.colours.size() == 16 and palette.add_button.disabled, "palette limit is enforced in UI")
	palette.rows.get_child(0).get_child(2).pressed.emit()
	check(palette.colours.size() == 15 and palette.labels[1].text.begins_with("→"), "remove colour renumbers directions")
	if DisplayServer.get_name() != "headless":
		palette.popup_centered()
		await get_tree().create_timer(0.2).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://numbered-palette.png")
	editor.queue_free()
	await get_tree().process_frame

	loader.set_lighting_enabled(false)
	check(first._material.next_pass == null, "disable removes animated overlay")
	loader.set_lighting_enabled(true)
	check(first._material.next_pass is ShaderMaterial, "enable restores animated overlay")
	first.set_display_state(Cable.Display.ROUTE_LIT)
	check(first._material.next_pass == null, "native route cue suppresses custom overlay")
	for effect in loader.RackAPI.EFFECTS.size():
		var rack_config: Dictionary = loader.RackAPI.defaults()
		rack_config.effect = effect
		var colour: Color = loader.RackAPI.sample(rack_config, 0.25, 0.7)
		check(is_finite(colour.r) and is_finite(colour.g) and is_finite(colour.b), "expanded rack effect %d is finite" % effect)
	first.queue_free()
	second.queue_free()
	await get_tree().process_frame

func trail_visual_probe(loader: Node) -> void:
	var stage := Node3D.new()
	add_child(stage)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.015, 0.02, 0.035)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.5
	stage.add_child(world)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.position = Vector3(0, 0, 4)
	camera.current = true
	for index in 3:
		var cable := Cable.new()
		stage.add_child(cable)
		cable.configure("", "", Color(0.025, 0.04, 0.06), 0.0, index)
		cable._material = Cable.new_jacket_material()
		var curve := Curve3D.new()
		curve.add_point(Vector3(-1.5, 0, 0))
		curve.add_point(Vector3(1.5, 0, 0))
		var mesh := MeshInstance3D.new()
		mesh.mesh = CableMeshBuilder.build(curve, 0.04)
		mesh.material_override = cable._material
		mesh.position.y = float(1 - index) * 0.8
		stage.add_child(mesh)
		var config := API.defaults()
		config.animated = index > 0
		config.palette = ["ff3030", "2080ff", "ff9000", "20ffff"]
		config.effect = 7 if index == 2 else 8
		config.width = 0.3
		config.trail_strength = 1.25
		config.speed = 0.4
		API.set_settings(cable, config)
		var label := Label3D.new()
		label.text = ["COLOUR ONLY / NO EMISSION", "DATA PACKETS / STEADY GLOW OFF", "BIDIRECTIONAL / ODD ←  EVEN →"][index]
		label.position = Vector3(0, mesh.position.y - 0.25, 0)
		label.font_size = 40
		stage.add_child(label)
	loader.refresh_glow()
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var first := get_viewport().get_texture().get_image()
	first.save_png("user://data-trails-a.png")
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var second := get_viewport().get_texture().get_image()
	second.save_png("user://data-trails-b.png")
	check(first.get_data() != second.get_data(), "rendered cable trail positions change over time")
	stage.queue_free()
	await get_tree().process_frame

func trail_direction_regression() -> void:
	# Exercise the real production fragment code at deterministic times, without bloom.
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 64)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = 4.0
	camera.position.z = 3.0
	viewport.add_child(camera)
	camera.current = true
	var geometry := MeshInstance3D.new()
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-2,-0.2,0),Vector3(2,-0.2,0),Vector3(2,0.2,0),Vector3(-2,0.2,0)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK,Vector3.BACK,Vector3.BACK,Vector3.BACK])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0,0),Vector2(0,100),Vector2(1,100),Vector2(1,0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0,2,1,0,3,2])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	geometry.mesh = mesh
	var shader := Shader.new()
	shader.code = API.LIGHT_SHADER.code.replace("uniform float seed", "uniform float test_time = 0.0;\nuniform float seed").replace("TIME * speed", "test_time * speed")
	var material := ShaderMaterial.new()
	material.shader = shader
	var palette := PackedColorArray()
	for index in 16:
		palette.append(Color.RED if index % 2 == 0 else Color.BLUE)
	material.set_shader_parameter("palette", palette)
	material.set_shader_parameter("palette_count", 2)
	material.set_shader_parameter("mode", 7)
	material.set_shader_parameter("variation", 0.0)
	material.set_shader_parameter("width", 0.25)
	material.set_shader_parameter("strength", 0.2)
	material.set_shader_parameter("test_time", 0.375)
	geometry.material_override = material
	viewport.add_child(geometry)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image_a := viewport.get_texture().get_image()
	# Red/odd heads move left; their tails must extend right, not ahead to the left.
	var red_head := image_a.get_pixel(209,32).r
	var red_tail := image_a.get_pixel(223,32).r
	var red_ahead := image_a.get_pixel(204,32).r
	check(red_head > red_tail and red_tail > red_ahead + 0.05, "rendered left-moving red head leads its fading tail")
	# Blue/even heads move right; their tails must extend left.
	var blue_head := image_a.get_pixel(175,32).b
	var blue_tail := image_a.get_pixel(161,32).b
	var blue_ahead := image_a.get_pixel(180,32).b
	check(blue_head > blue_tail and blue_tail > blue_ahead + 0.05, "rendered right-moving blue head leads its fading tail")
	material.set_shader_parameter("test_time", 0.575)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image_b := viewport.get_texture().get_image()
	check(image_b.get_pixel(183,32).r > image_a.get_pixel(183,32).r + 0.1, "odd-colour head advances left over time")
	check(image_b.get_pixel(200,32).b > image_a.get_pixel(200,32).b + 0.1, "even-colour head advances right over time")
	image_a.save_png("user://trail-direction-before-time.png")
	image_b.save_png("user://trail-direction-after-time.png")
	var rack_config := preload("res://n0m4d/rack_api.gd").defaults()
	rack_config.colour_a = "ff0000"
	rack_config.colour_b = "0000ff"
	rack_config.palette = ["ff0000", "0000ff"]
	rack_config.effect = 7
	var rack_api = preload("res://n0m4d/rack_api.gd")
	check(rack_api.sample(rack_config,0.64,1.5).r > rack_api.sample(rack_config,0.59,1.5).r, "rack left-moving trail follows behind head")
	check(rack_api.sample(rack_config,0.36,1.5).b > rack_api.sample(rack_config,0.41,1.5).b, "rack right-moving trail follows behind head")
	viewport.queue_free()
	await get_tree().process_frame
