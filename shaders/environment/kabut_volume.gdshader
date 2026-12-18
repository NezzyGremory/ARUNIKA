shader_type canvas_item;
render_mode unshaded;
// Fog that stands in the world rather than on the screen: banks of mist at three depths roll
// slowly past each other, pale on top and grey underneath, and part around whoever walks
// through them. Put it on a wide ColorRect in the area itself, one per depth, so the camera
// moves through it. Laid in whole pixels with an ordered dither.

uniform vec2 size = vec2(3000.0, 100.0);
uniform vec4 colour : source_color = vec4(0.84, 0.89, 0.94, 1.0);
uniform vec4 shade : source_color = vec4(0.52, 0.6, 0.71, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.8;
// Pixels a second the banks drift to the left; negative drifts right.
uniform float speed = 5.0;
// Size of the largest billows, in pixels.
uniform float billow = 80.0;
// Where the heaviest air lies across the rect, 0 top to 1 bottom, and how far it spreads.
uniform float centre : hint_range(0.0, 1.0) = 0.6;
uniform float spread : hint_range(0.05, 1.0) = 0.45;
uniform float seed = 0.0;
uniform float levels = 10.0;
// Where a character stands, so the fog opens around them.
uniform float char_x = -9999.0;
uniform float char_y = -9999.0;
uniform float clearing = 44.0;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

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

// One slice of the volume: its own size, its own drift, its own slow churning.
float slice(vec2 pixel, float scale, float drift, float k) {
	vec2 p = vec2((pixel.x + TIME * speed * drift) / scale + seed * 17.0 + k * 31.0, pixel.y / (scale * 0.55) + k * 7.0);
	vec2 warp = vec2(vnoise(p * 0.8 + TIME * 0.025), vnoise(p * 0.8 + 9.1 - TIME * 0.02)) * 0.8;
	return vnoise(p + warp) * 0.62 + vnoise((p + warp) * 2.2 + vec2(TIME * 0.05, k)) * 0.38;
}

void fragment() {
	vec2 pixel = floor(world);
	float n = slice(pixel, billow, 1.0, 0.0) * 0.5 + slice(pixel, billow * 0.55, 1.6, 1.0) * 0.3 + slice(pixel, billow * 1.7, 0.55, 2.0) * 0.2;
	float band = exp(-pow((UV.y - centre) / spread, 2.0));
	float a = clamp((n - 0.3) * 2.0, 0.0, 1.0) * band * density;
	a *= smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.82, UV.y);
	vec2 away = vec2(pixel.x - char_x, (pixel.y - (char_y - 18.0)) * 1.5);
	a *= mix(0.25, 1.0, smoothstep(clearing * 0.35, clearing, length(away)));
	a = floor(a * levels + bayer(pixel) * 0.999) / levels;
	float top = clamp(n * 1.3 - UV.y * 0.55 + 0.25, 0.0, 1.0);
	COLOR = vec4(mix(shade.rgb, colour.rgb, top), a);
}
