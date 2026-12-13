shader_type canvas_item;
render_mode blend_add, unshaded;
// The light the television throws into the room, changing with what is on.

uniform vec2 size = vec2(150.0, 80.0);
uniform vec4 glow : source_color = vec4(0.45, 0.68, 1.0, 1.0);

void fragment() {
	vec2 pixel = floor(UV * size) + 0.5;
	vec2 from = (pixel - vec2(size.x * 0.5, size.y * 0.3)) / vec2(size.x * 0.5, size.y * 0.7);
	float near = max(0.0, 1.0 - length(from));
	float flicker = 0.75 + 0.14 * sin(TIME * 7.3) * sin(TIME * 2.9) + 0.11 * step(0.6, fract(sin(floor(TIME * 5.0)) * 437.5));
	vec3 tint = mix(glow.rgb, vec3(0.55, 1.0, 0.65), 0.5 + 0.5 * sin(TIME * 0.9));
	float dither = (mod(floor(pixel.x) + floor(pixel.y) * 2.0, 4.0) - 1.5) / 200.0;
	COLOR = vec4(tint, clamp(near * near * 0.17 * flicker + dither * near, 0.0, 1.0));
}
