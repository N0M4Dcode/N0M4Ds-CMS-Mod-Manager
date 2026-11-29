extends RefCounted
const KEY := "n0m4d_rack_leds_v1"
const EFFECTS := ["Solid", "Colour wave", "Pulse", "Strobe", "Rainbow", "Chase", "Colour fade", "Bidirectional data", "Data packets", "Alternating", "Sparkle"]

static func defaults() -> Dictionary:
	return {"enabled": false, "effect": 0, "colour_a": "00cfff", "colour_b": "ff2080", "speed": 1.0, "brightness": 1.0, "palette": ["00cfff", "ff2080"]}

static func settings(rack: Node) -> Dictionary:
	return rack.get_meta(KEY, defaults()).duplicate(true)

static func sanitise(input: Dictionary) -> Dictionary:
	var value := defaults()
	value.enabled = input.get("enabled", false) == true
	value.effect = clampi(int(input.get("effect", 0)), 0, EFFECTS.size() - 1)
	for key in ["colour_a", "colour_b"]:
		var raw := str(input.get(key, value[key]))
		if Color.html_is_valid(raw):
			value[key] = Color.html(raw).to_html(false)
	for key in ["speed", "brightness"]:
		var raw: Variant = input.get(key, 1.0)
		if (raw is float or raw is int) and is_finite(float(raw)):
			value[key] = clampf(float(raw), 0.1 if key == "speed" else 0.0, 4.0)
	var palette: Array = []
	if input.get("palette", null) is Array:
		for entry in input.palette:
			if palette.size() < 16 and entry is String and Color.html_is_valid(entry):
				palette.append(Color.html(entry).to_html(false))
	value.palette = palette if not palette.is_empty() else [value.colour_a, value.colour_b]
	# Keep the original A/B API aliases compatible.
	value.palette[0] = value.colour_a
	if value.palette.size() > 1:
		value.palette[1] = value.colour_b
	return value

static func set_effect(rack: Node, input: Dictionary, enforce_unlock: bool = true) -> bool:
	if rack == null or (enforce_unlock and not RackLeds.unlocked()):
		return false
	var config := sanitise(input)
	rack.set_meta(KEY, config)
	var led = rack.get("_leds")
	if is_instance_valid(led):
		led.set_meta("n0m4d_dirty", true)
		if not config.enabled:
			restore_native(rack)
	return true

static func restore_native(rack: Node) -> void:
	var led = rack.get("_leds")
	if is_instance_valid(led):
		led.set("_colour", -1)
		led.set_colour(rack.rack_leds)
		led.set_meta("n0m4d_dirty", true)

static func choose_led(view: Node, kind: int) -> bool:
	if view == null or not view.is_view_open():
		return false
	set_effect(view.current_rack(), defaults())
	return view.choose_leds(kind)

static func serialise(tree: SceneTree) -> Dictionary:
	var result := {}
	for rack in tree.get_nodes_in_group(&"racks"):
		if rack.has_meta(KEY):
			result[str(rack.rack_index)] = settings(rack)
	return result

static func sample(config: Dictionary, along: float, seconds: float) -> Color:
	var phase := seconds * float(config.speed)
	var palette: Array = config.get("palette", [config.colour_a, config.colour_b])
	var position := (along - phase * 0.25) * palette.size()
	var a := Color.html(palette[posmod(int(floorf(position)), palette.size())])
	var b := Color.html(palette[posmod(int(floorf(position)) + 1, palette.size())])
	var tint := Color.html(palette[posmod(int(along * palette.size()), palette.size())])
	match int(config.effect):
		1: tint = a.lerp(b, fposmod(position, 1.0))
		2: tint = a * (0.08 + 0.92 * (0.5 + 0.5 * sin(TAU * phase * 0.5)))
		3: tint = a if fposmod(phase, 1.0) < 0.25 else Color.BLACK
		4: tint = Color.from_hsv(fposmod(along - phase * 0.15, 1.0), 0.95, 1.0)
		5:
			var distance := absf(fposmod(along - phase * 0.25 + 0.5, 1.0) - 0.5)
			tint = b * 0.03 + a * pow(maxf(0.0, 1.0 - distance * 8.0), 2.0)
		6: tint = a.lerp(b, 0.5 + 0.5 * sin(TAU * phase * 0.15))
		7:
			var forward := pow(maxf(0.0, 1.0 - fposmod(phase * 0.25 - along, 1.0) * 8.0), 2.0)
			var backward := pow(maxf(0.0, 1.0 - fposmod(along + phase * 0.25, 1.0) * 8.0), 2.0)
			var left_index := posmod(int(ceilf(-along - phase * 0.25)), int(ceilf(palette.size() / 2.0))) * 2
			var right_index := posmod(int(ceilf(along - phase * 0.25)), maxi(1, palette.size() / 2)) * 2 + 1
			tint = Color.html(palette[left_index]) * backward + Color.html(palette[right_index % palette.size()]) * forward
		8: tint = Color.html(palette[posmod(int(ceilf(along * 3.0 - phase)), palette.size())]) * pow(maxf(0.0, 1.0 - fposmod(phase - along * 3.0, 1.0) * 6.0), 2.0)
		9: tint = a if posmod(int(along * 8.0) + int(phase * 2.0), 2) == 0 else b
		10:
			var noise := fposmod(sin(floorf(along * 20.0) * 127.1 + floorf(phase * 5.0) * 311.7) * 43758.5453, 1.0)
			tint = a.lerp(b, along) * smoothstep(0.8, 1.0, noise)
	tint *= float(config.brightness)
	tint.a = 1.0
	return tint

static func animate(rack: Node, seconds: float) -> void:
	var config := settings(rack)
	if not config.enabled:
		return
	var leds = rack.get("_leds")
	if not is_instance_valid(leds):
		return
	if leds.multimesh == null or leds.colour() != RackLeds.Kind.WHITE:
		leds.set_colour(RackLeds.Kind.WHITE)
		leds.set_meta("n0m4d_dirty", true)
	var mesh: MultiMesh = leds.multimesh
	if mesh == null:
		return
	var dirty: bool = leds.get_meta("n0m4d_dirty", true)
	if not dirty and config.effect == 0:
		return
	for index in mesh.instance_count:
		var tint := sample(config, float(index) / maxf(1.0, mesh.instance_count - 1.0), seconds)
		mesh.set_instance_color(index, tint)
		if dirty:
			mesh.set_instance_custom_data(index, Color(0.0, float(RackLeds.BLINK_STEADY), 0.0, 0.0))
	var lights: Array = leds.get("_lights")
	for index in lights.size():
		var light = lights[index]
		if not is_instance_valid(light):
			continue
		var tint := sample(config, float(index) / maxf(1.0, lights.size() - 1.0), seconds)
		light.light_color = Color(tint.r, tint.g, tint.b)
		light.light_energy = 0.6
		light.visible = config.brightness > 0.0 and tint.get_luminance() > 0.001
	leds.set_meta("n0m4d_dirty", false)
