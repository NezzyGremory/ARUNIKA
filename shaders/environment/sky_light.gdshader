shader_type canvas_item;
render_mode unshaded;
// What the hour adds to a painted sky: a glow along the horizon at dawn and dusk, and stars
// at night. Stars are single game pixels that twinkle slowly. Unshaded, so the darkness of
// the night does not dim them. Put it on a ColorRect over the sky, behind the clouds.

uniform vec2 size = vec2(512.0, 240.0);
// Colour of the glow; its alpha is the strength. Set by the atmosphere.
uniform vec4 horizon : source_color = vec4(1.0, 0.62, 0.35, 0.0);
// Rows (0 top, 1 bottom) where the glow begins and is full.
uniform float glow_from = 0.08;
uniform float glow_to = 0.62;
// 0 in daylight, 1 at night.
uniform float level : hint_range(0.0, 1.0) = 0.0;
// Share of 8 x 8 cells holding a star.
uniform float density : hint_range(0.0, 1.0) = 0.16;
uniform vec4 star : source_color = vec4(0.85, 0.9, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(UV * size);
	// Flat bands with a checkered seam, as the sky itself is painted.
	float height = clamp((pixel.y / size.y - glow_from) / (glow_to - glow_from), 0.0, 1.0);
	float band = floor(height * 12.0 + 0.5 * mod(pixel.x + pixel.y, 2.0)) / 12.0;
	float glow = band * band * horizon.a;

	vec2 cell = floor(pixel / 8.0);
	float chance = hash(cell);
	vec2 at = floor(vec2(hash(cell + 3.1), hash(cell + 7.7)) * 8.0);
	float here = step(length(pixel - cell * 8.0 - at), 0.5) * step(chance, density);
	float twinkle = 0.65 + 0.35 * sin(TIME * (0.6 + chance * 6.0) + chance * 90.0);
	float shine = here * twinkle * (1.0 - smoothstep(0.3, 0.62, UV.y)) * level * (0.45 + 0.55 * hash(cell + 1.3));
	COLOR = vec4(mix(horizon.rgb, star.rgb, step(0.001, shine)), max(glow, shine));
}
