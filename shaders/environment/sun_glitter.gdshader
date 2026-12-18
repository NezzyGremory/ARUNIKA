shader_type canvas_item;
render_mode blend_add, unshaded;
// The low sun laid on moving water: a column of short bright dashes under it, narrow at the
// far bank and broad at the near one, each blinking on its own. Put it on a ColorRect over the
// water, centred under the sun.

uniform vec2 size = vec2(80.0, 28.0);
uniform vec4 tint : source_color = vec4(1.0, 0.9, 0.62, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.8;
uniform float speed = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(UV * size);
	float row = pixel.y;
	float half_width = 5.0 + row * 1.1;
	float dx = abs(pixel.x + 0.5 - size.x * 0.5);
	float t = TIME * speed;
	float drift = pixel.x + t * (2.0 + hash(vec2(row, 2.0)) * 5.0) * (mod(row, 2.0) * 2.0 - 1.0);
	float dash = floor(drift / (3.0 + hash(vec2(row, 5.0)) * 3.0));
	float chance = hash(vec2(dash, row));
	float on = step(dx, half_width) * step(0.34, chance) * step(0.25, sin(t * (1.2 + chance * 2.0) + chance * 40.0) * 0.5 + 0.5);
	float rowmask = step(mod(row, 2.0), 0.5);
	float fade = 1.0 - smoothstep(0.55, 1.0, dx / half_width);
	COLOR = vec4(tint.rgb, on * rowmask * fade * strength);
}
