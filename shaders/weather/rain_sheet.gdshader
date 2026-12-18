shader_type canvas_item;
render_mode unshaded;
// Driving rain in three depths: fine and slow far away, long and fast up close, leaning with
// the wind and catching the lightning. Put it on a ColorRect that stays in front of the camera.

uniform vec2 size = vec2(520.0, 260.0);
// Where the rect's left edge is in the world, so the rain does not ride with the camera.
uniform float scroll = 0.0;
uniform float slant = 0.32;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float amount : hint_range(0.0, 1.0) = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

float sheet(vec2 pixel, float column, float speed, float len, float period, float seed) {
	float x = pixel.x + pixel.y * slant;
	float lane = floor(x / column);
	float offset = hash(vec2(lane, seed));
	float y = pixel.y - TIME * speed * (0.85 + offset * 0.3) + offset * period;
	float cell = floor(y / period);
	float there = step(hash(vec2(lane, cell + seed)), 0.55 * amount);
	float along = mod(y, period) / len;
	float body = step(along, 1.0) * along;
	float thin = step(abs(mod(x, column) - floor(hash(vec2(seed, lane)) * column) - 0.5), 0.5);
	return there * body * thin;
}

void fragment() {
	vec2 pixel = floor(UV * size);
	float far = sheet(pixel + vec2(scroll * 0.6, 0.0), 3.0, 190.0, 6.0, 41.0, 3.0) * 0.20;
	float mid = sheet(pixel + vec2(scroll, 0.0), 5.0, 330.0, 13.0, 79.0, 11.0) * 0.38;
	float near = sheet(pixel + vec2(scroll * 1.35, 0.0), 11.0, 520.0, 28.0, 147.0, 23.0) * 0.6;
	float a = max(far, max(mid, near));
	vec3 rgb = mix(vec3(0.70, 0.80, 0.95), vec3(0.95, 0.94, 1.0), flash);
	COLOR = vec4(rgb, a * (1.0 + flash * 1.2));
}
