extends RefCounted

const KEY = "n0m4d_emission_v1"

const EFFECTS := ["Colour bands", "Colour wave", "Pulse", "Strobe", "Rainbow", "Chase", "Colour fade", "Bidirectional data", "Data packets", "Alternating", "Sparkle"]
const MAX_COLOURS := 16
const LIGHT_SHADER = preload("res://n0m4d/cable_lighting.gdshader")

static func defaults() -> Dictionary:
	return {"enabled": false, "strength": 1.0, "jacket_override": false, "jacket_colour": "00cfff", "emission_colour": "00cfff", "emission_custom": false, "animated": false, "effect": 7, "palette": ["00cfff", "ff2080"], "speed": 1.0, "trail_strength": 1.0, "width": 0.15, "spacing": 1.0, "variation": 0.35}

static func sanitise(input: Dictionary) -> Dictionary:
	var config := defaults()
	for key in ["enabled", "jacket_override", "emission_custom", "animated"]:
		config[key] = input.get(key, config[key]) == true
	for key in ["strength", "speed", "trail_strength", "width", "spacing", "variation"]:
		var value: Variant = input.get(key, config[key])
		if (value is float or value is int) and is_finite(float(value)):
			var low := 0.02 if key == "width" else (0.1 if key in ["speed", "spacing"] else 0.0)
			var high := 0.8 if key == "width" else (4.0 if key in ["speed", "spacing"] else (1.0 if key == "variation" else 8.0))
			config[key] = clampf(float(value), low, high)
	var effect: Variant = input.get("effect", 7)
	if effect is int or effect is float:
		config.effect = clampi(int(effect), 0, EFFECTS.size() - 1)
	for key in ["jacket_colour", "emission_colour"]:
		if Color.html_is_valid(str(input.get(key, ""))):
			config[key] = Color.html(str(input[key])).to_html(false)
	var palette: Array = []
	if input.get("palette", null) is Array:
		for item in input.palette:
			if palette.size() < MAX_COLOURS and item is String and Color.html_is_valid(item):
				palette.append(Color.html(item).to_html(false))
	if not palette.is_empty():
		config.palette = palette
	return config

static func settings(cable: Node) -> Dictionary:
	return sanitise(cable.get_meta(KEY, {}))

static func set_settings(cable: Node, input: Dictionary) -> void:
	if not is_instance_valid(cable):
		return
	cable.set_meta(KEY, sanitise(input))
	cable.set("_display_written", false)
	cable.call("repaint_display")
	if cable.is_inside_tree():
		var loader = cable.get_node_or_null("/root/N0M4D")
		if loader != null:
			loader.refresh_glow.call_deferred()

static func set_emission(cable: Node, enabled: bool, strength: float) -> void:
	var config := settings(cable)
	config.enabled = enabled
	config.strength = strength if is_finite(strength) else 1.0
	set_settings(cable, config)

static func restore(cable: Node, data: Variant) -> void:
	if data is Dictionary:
		set_settings(cable, data)

static func apply(cable: Node) -> void:
	var material: StandardMaterial3D = cable.get("_material")
	if material == null:
		return
	if material.has_meta("n0m4d_pass_saved"):
		material.next_pass = material.get_meta("n0m4d_previous_pass") if material.has_meta("n0m4d_previous_pass") else null
	if cable.is_inside_tree():
		var loader = cable.get_node_or_null("/root/N0M4D")
		if loader != null and not loader.lighting_enabled:
			return
	var config: Dictionary = settings(cable)
	# Route and desaturation cues must remain authoritative.
	if int(cable.get_display_state()) > 1:
		return
	if config.jacket_override:
		material.albedo_color = Color.html(config.jacket_colour)
	if cable.get_meta("n0m4d_selected", false):
		material.albedo_color = material.albedo_color.lerp(Color(1.0, 0.75, 0.1), 0.65)
	if config.animated:
		if not material.has_meta("n0m4d_pass_saved"):
			material.set_meta("n0m4d_pass_saved", true)
			if material.next_pass != null:
				material.set_meta("n0m4d_previous_pass", material.next_pass)
		var overlay: ShaderMaterial = material.get_meta("n0m4d_overlay") if material.has_meta("n0m4d_overlay") else null
		if overlay == null:
			overlay = ShaderMaterial.new()
			overlay.shader = LIGHT_SHADER
			material.set_meta("n0m4d_overlay", overlay)
		var colours := PackedColorArray()
		for i in MAX_COLOURS:
			colours.append(Color.html(config.palette[i % config.palette.size()]))
		overlay.set_shader_parameter("palette", colours)
		overlay.set_shader_parameter("palette_count", config.palette.size())
		overlay.set_shader_parameter("mode", config.effect)
		overlay.set_shader_parameter("seed", float(cable.get_instance_id() % 997) * 0.1)
		for key in ["speed", "width", "spacing", "variation"]:
			overlay.set_shader_parameter(key, config[key])
		overlay.set_shader_parameter("strength", config.trail_strength)
		overlay.next_pass = material.get_meta("n0m4d_previous_pass") if material.has_meta("n0m4d_previous_pass") else null
		material.next_pass = overlay
	if not config.enabled:
		return
	var base: Color = material.emission.srgb_to_linear() * material.emission_energy_multiplier
	var hue: Color = Color.html(config.emission_colour) if config.emission_custom else (Color.html(config.jacket_colour) if config.jacket_override else cable.jacket_colour())
	var peak := maxf(hue.r, maxf(hue.g, hue.b))
	hue = Color(hue.r / peak, hue.g / peak, hue.b / peak) if peak > 0.001 else Color.WHITE
	var added: Color = hue.srgb_to_linear() * float(config.strength) * 4.0
	var total := Color(base.r + added.r, base.g + added.g, base.b + added.b)
	var energy := maxf(total.r, maxf(total.g, total.b))
	material.emission_enabled = true
	material.emission = Color(total.r / energy, total.g / energy, total.b / energy).linear_to_srgb() if energy > 0.0 else Color.BLACK
	material.emission_energy_multiplier = energy

