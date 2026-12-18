shader_type canvas_item;
// Steam curling up from the bottom of a ColorRect, in whole pixels.

uniform vec2 size = vec2(30.0, 60.0);
uniform vec3 tint : source_color = vec3(0.95, 0.91, 0.84);
uniform float strength = 0.55;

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
	vec2 uv = (floor(UV * size) + 0.5) / size;
	float up = 1.0 - uv.y;
	float sway = sin(up * 5.0 - TIME * 1.3) * 0.16 * up + sin(up * 11.0 - TIME * 2.1) * 0.06 * up;
	float wide = 0.10 + up * 0.32;
	float plume = 1.0 - smoothstep(wide * 0.3, wide, abs(uv.x - 0.35 - up * 0.2 - sway));
	float wisps = smoothstep(0.32, 0.75, noise(vec2(uv.x * 4.0, uv.y * 6.0 + TIME * 0.9)));
	float a = plume * wisps * smoothstep(0.0, 0.12, up) * (1.0 - smoothstep(0.5, 1.0, up));
	COLOR = vec4(tint, floor(a * strength * 8.0) / 8.0);
}
