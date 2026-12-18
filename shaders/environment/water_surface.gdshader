shader_type canvas_item;
// Open water seen from the side: bands of colour that darken with depth, a lapping edge and
// short glints drifting across. Drawn in whole game pixels and without reading the screen.
// Put it on a ColorRect. For a mirror image lay a second one with water_reflection on top.

// Size of the rect in game pixels.
uniform vec2 size = vec2(426.0, 40.0);
uniform vec4 shallow : source_color = vec4(0.36, 0.66, 0.68, 1.0);
uniform vec4 deep : source_color = vec4(0.13, 0.27, 0.42, 1.0);
uniform vec4 glint : source_color = vec4(0.93, 0.95, 0.82, 1.0);
// Height of the waves at the edge, in game pixels.
uniform float wave : hint_range(0.0, 6.0) = 1.5;
uniform float speed = 1.0;
// Share of the surface covered by glints.
uniform float glints : hint_range(0.0, 1.0) = 0.25;
// 0 leaves the glints drifting both ways, 1 sends every row the same way, as a current does.
uniform float flow : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(UV * size);
	float time = TIME * speed;
	float edge = floor(wave * (1.0 + sin(pixel.x * 0.11 + time * 1.3) * 0.6 + sin(pixel.x * 0.047 - time * 0.8) * 0.4) + 0.5);
	float depth = (pixel.y - edge) / max(size.y - edge, 1.0);
	// Five flat bands, as a painter would lay them.
	vec4 colour = mix(shallow, deep, floor(sqrt(max(depth, 0.0)) * 5.0) / 4.0);
	// Glints: dashes that get longer and sparser towards the viewer.
	float row = floor(pixel.y / 2.0);
	float dash = 5.0 + row * 0.6;
	float drift = pixel.x + time * (3.0 + hash(vec2(row, 1.0)) * 5.0) * mix(mod(row, 2.0) * 2.0 - 1.0, -1.0, flow);
	float chance = hash(vec2(floor(drift / dash), row));
	float blink = step(0.2, sin(time * (0.7 + chance) + chance * 40.0));
	float lit = step(chance, glints * (1.0 - depth * 0.7)) * blink * step(mod(pixel.y, 2.0), 0.5);
	colour.rgb = mix(colour.rgb, glint.rgb, lit * 0.6);
	if (pixel.y == edge) {
		colour.rgb = mix(colour.rgb, glint.rgb, 0.55);
	}
	colour.a *= step(edge, pixel.y);
	COLOR = colour;
}
