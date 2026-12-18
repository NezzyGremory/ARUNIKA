shader_type canvas_item;
// Sunlight through a window into a room: shafts with the shadow of the glazing bars, leaves
// stirring in them, dust turning, and the lit patch where they reach the floor. All in room
// pixels, so it keeps the game's pixel size. Put it on a ColorRect at `origin`, `size`.
render_mode blend_add;

uniform vec2 origin;
uniform vec2 size;
uniform vec4 window = vec4(199.0, 63.0, 243.0, 127.0);
// Where the upright and the cross bar of the glazing are.
uniform vec2 glazing = vec2(221.0, 94.0);
uniform float slope = 0.95;
uniform float floor_y = 160.0;
uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.52);
uniform float strength = 0.42;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = origin + floor(UV * size);
	float lo = max(0.0, max((p.x - window.z) / slope, p.y - window.w));
	float hi = min((p.x - window.x) / slope, p.y - window.y);
	float depth = smoothstep(0.0, 16.0, hi - lo);
	float d = (lo + hi) * 0.5;
	vec2 src = p - vec2(slope, 1.0) * d;
	float bars = smoothstep(0.8, 2.6, abs(src.x - glazing.x)) * smoothstep(0.8, 2.6, abs(src.y - glazing.y));
	float u = p.x - slope * p.y;
	float streak = 0.45 + 0.75 * noise(vec2(u * 0.085, TIME * 0.16)) + 0.35 * noise(vec2(u * 0.26 + 9.0, TIME * 0.27));
	float leaves = smoothstep(0.28, 0.62, noise(src * 0.11 + vec2(sin(TIME * 0.6) * 0.7, TIME * 0.12)));
	float body = depth * mix(0.35, 1.0, bars) * mix(0.55, 1.0, leaves);
	float air = body * streak * exp(-d * 0.0065) * 0.55;
	float ground = body * step(floor_y, p.y) * 0.72;
	// dust, seen only where the light is
	vec2 q = p + vec2(-TIME * 2.2, -TIME * 1.3 + sin(TIME * 0.5 + p.x * 0.05) * 3.0);
	vec2 cell = floor(q / 9.0);
	vec2 at = floor(vec2(hash(cell), hash(cell + 3.7)) * 8.0);
	float mote = step(distance(floor(q - cell * 9.0), at), 0.4) * step(0.45, hash(cell + 8.1));
	mote *= 0.5 + 0.5 * sin(TIME * 2.0 + hash(cell) * 6.28);
	float light = air + ground + mote * depth * 1.5;
	light = floor(light * 14.0 + hash(p) * 0.9) / 14.0;
	COLOR = vec4(tint * light * strength, 1.0);
}
