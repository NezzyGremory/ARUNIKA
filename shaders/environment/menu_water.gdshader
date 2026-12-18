shader_type canvas_item;
// Glints on flooded paddies: short dashes of sky light that appear, slide and go out.
// The texture is the water mask.

uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.72);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float mask = texture(TEXTURE, UV).a;
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	float slide = floor(TIME * 3.0 + hash(vec2(p.y, 3.0)) * 20.0);
	vec2 cell = vec2(floor((p.x + slide) / 5.0), p.y);
	float beat = sin(TIME * (0.8 + hash(cell + 7.0) * 1.6) + hash(cell) * 6.283);
	float on = step(0.72, hash(cell + 1.0)) * smoothstep(0.35, 0.95, beat);
	COLOR = vec4(tint, mask * floor(on * 4.0) / 4.0 * 0.85);
}
