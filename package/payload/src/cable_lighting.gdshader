shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform vec4 palette[16] : source_color;
uniform int palette_count = 2;
uniform int mode = 7;
uniform float speed = 1.0;
uniform float strength = 1.0;
uniform float width = 0.15;
uniform float spacing = 1.0;
uniform float variation = 0.35;
uniform float seed = 0.0;

float travel(float time, float offset) {
	// Integrated smooth speed changes: derivative stays positive, so packets never teleport or reverse.
	return time + variation * (0.4 * sin(time * 0.7 + offset) + 0.15 * sin(time * 1.7 + offset * 2.3));
}

vec3 colour(float index) {
	int i = int(mod(floor(index), float(palette_count)));
	return palette[i].rgb;
}
float trail(float phase) {
	// phase = signed distance - travel. Negative phase lies behind the moving head.
	return pow(max(0.0, 1.0 - fract(-phase) / width), 2.0);
}
void vertex() {
	VERTEX += NORMAL * 0.00005;
}
void fragment() {
	// Native mesh UV.y records distance / 0.04, independent of jacket texture scaling.
	float along = UV.y * 0.04 / spacing;
	float t = TIME * speed;
	float p = along - t;
	vec3 a = colour(p);
	vec3 b = colour(floor(p) + 1.0);
	vec3 light = a;
	if (mode == 1) light = mix(a, b, smoothstep(0.0, 1.0, fract(p)));
	if (mode == 2) light = colour(t * 0.2) * (0.05 + 0.95 * (0.5 + 0.5 * sin(t * 3.14159265)));
	if (mode == 3) light = colour(floor(t)) * step(fract(t), 0.2);
	if (mode == 4) light = 0.5 + 0.5 * cos(6.2831853 * (p * 0.2 + vec3(0.0, 0.3333, 0.6667)));
	if (mode == 5 || mode == 8) light = colour(ceil(p)) * trail(p);
	if (mode == 6) light = mix(colour(t * 0.2), colour(t * 0.2 + 1.0), fract(t * 0.2));
	if (mode == 7) {
		// Even palette entries travel forward; odd entries travel back.
		float l = -along - travel(t, seed);
		float r = along - travel(t, seed + 5.71);
		float left = mod(ceil(l), ceil(float(palette_count) * 0.5)) * 2.0;
		float right = mod(ceil(r), max(1.0, floor(float(palette_count) * 0.5))) * 2.0 + 1.0;
		light = colour(left) * trail(l) + colour(right) * trail(r);
	}
	if (mode == 9) light = colour(floor(along * 2.0) + floor(t));
	if (mode == 10) {
		float cell = floor(along * 12.0);
		float n = fract(sin(cell * 127.1 + floor(t * 5.0) * 311.7) * 43758.5453);
		light = colour(cell) * smoothstep(0.8, 1.0, n);
	}
	ALBEDO = light * strength * 4.0;
	EMISSION = vec3(0.0);
	ALPHA = 1.0;
}
