shader_type canvas_item;
render_mode blend_add, unshaded;
// Morning sun through a window: a slanting shaft broken into soft streaks, with dust turning
// in it. Put it on a ColorRect whose top edge starts at the glass.

uniform vec2 size = vec2(120.0, 90.0);
// Width of the window the light comes through.
uniform float mouth = 30.0;
// Pixels the shaft leans for each pixel it falls.
uniform float slant = 0.8;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform vec4 sun : source_color = vec4(1.0, 0.82, 0.52, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(UV * size) + 0.5;
	float across = pixel.x - pixel.y * slant;
	float spread = mouth + pixel.y * 0.25;
	float inside = smoothstep(0.0, 7.0, across) * (1.0 - smoothstep(spread - 7.0, spread, across));
	// Streaks that slide slowly across each other.
	float streak = 0.72 + 0.18 * sin(across * 0.55 + TIME * 0.35) + 0.1 * sin(across * 1.3 - TIME * 0.6);
	float fall = 1.0 - 0.55 * pixel.y / size.y;
	float light = inside * streak * fall * 0.26;
	// The patch it lays on the floor.
	light += inside * smoothstep(size.y - 14.0, size.y - 4.0, pixel.y) * 0.16;
	// Dust.
	vec2 drift = pixel + vec2(sin(TIME * 0.4 + pixel.y * 0.07) * 4.0 - TIME * 2.0, -TIME * 3.0);
	float mote = step(0.992, hash(floor(drift))) * (0.5 + 0.5 * sin(TIME * 2.0 + hash(floor(drift) + 7.0) * 6.28));
	light += inside * mote * 0.55;
	// Ordered dither keeps the soft edge in whole pixels.
	float dither = (mod(floor(pixel.x) + floor(pixel.y) * 2.0, 4.0) - 1.5) / 160.0;
	COLOR = vec4(sun.rgb, clamp(light + dither * inside, 0.0, 1.0) * strength);
}
