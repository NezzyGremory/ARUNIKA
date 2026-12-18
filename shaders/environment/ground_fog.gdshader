shader_type canvas_item;
// Low mist drifting across a band of the picture: soft in a pixel-art way, laid in whole steps
// with an ordered dither, and thickest along the middle of the rect. Put it on a ColorRect, on
// its own parallax layer, one in front of each range of hills. Blends normally, so it softens
// what lies behind it; give it the colour of the light at the horizon.

// Size of the rect in game pixels.
uniform vec2 size = vec2(426.0, 48.0);
uniform vec4 colour : source_color = vec4(1.0, 0.78, 0.7, 1.0);
// How much of the rect is covered at the thickest.
uniform float density : hint_range(0.0, 1.0) = 0.55;
// Pixels a second the mist drifts to the left; negative drifts right.
uniform float speed = 4.0;
// Size of the billows, in pixels.
uniform float billow = 46.0;
// Where the thickest band lies across the rect, 0 top to 1 bottom, and how tall it is.
uniform float centre : hint_range(0.0, 1.0) = 0.6;
uniform float spread : hint_range(0.05, 1.0) = 0.4;
// Levels the mist is cut into.
uniform float levels = 8.0;
// Where the sun shines through, as a share of the rect (set x below -1 for none) and how far it reaches.
uniform vec2 sun_uv = vec2(-5.0, 0.5);
uniform float sun_reach = 0.3;
uniform float sun_glow : hint_range(0.0, 1.0) = 0.0;
// A warm brightening where the sun shines through, 0 to 1.
uniform float warmth : hint_range(0.0, 1.0) = 0.3;
uniform vec4 warm : source_color = vec4(1.0, 0.86, 0.6, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float bayer(vec2 pixel) {
	float table[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	vec2 q = mod(pixel, 4.0);
	return table[int(q.y) * 4 + int(q.x)] / 16.0;
}

void fragment() {
	vec2 pixel = floor(UV * size);
	vec2 p = vec2(pixel.x + TIME * speed, pixel.y * 1.7) / billow;
	// Two layers drifting at different speeds, and a slow slide upwards, so it rolls rather than slides.
	vec2 q = p + vec2(sin(TIME * 0.05 + pixel.y * 0.02) * 0.4, -TIME * 0.006);
	float n = vnoise(q) * 0.5 + vnoise(q * 2.1 + vec2(7.3 - TIME * 0.012, 3.1)) * 0.3 + vnoise(q * 4.3 + 1.7) * 0.2;
	float band = exp(-pow((UV.y - centre) / spread, 2.0));
	// Thinner at either end of a rect that does not wrap, so it never ends in a cut.
	float ends = smoothstep(0.0, 0.06, UV.x) * (1.0 - smoothstep(0.94, 1.0, UV.x));
	float a = clamp((n - (1.0 - density) * 0.85) * 2.2, 0.0, 1.0) * band * ends;
	float step_a = floor(a * levels + bayer(pixel) * 0.999) / levels;
	float lit = exp(-pow(length((UV - sun_uv) * vec2(size.x / size.y * 0.5, 1.0)) / sun_reach, 2.0)) * sun_glow;
	vec3 rgb = mix(colour.rgb, warm.rgb, clamp(warmth * n + lit * (0.6 + n * 0.4), 0.0, 1.0));
	step_a = clamp(step_a * (1.0 + lit * 0.5), 0.0, 1.0);
	COLOR = vec4(rgb, step_a * colour.a);
}
