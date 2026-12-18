shader_type canvas_item;
// Shade of the tree on the foreground: patches of leaf shadow that shift as the crown moves.
// The texture is the foreground art, used as the mask.

uniform vec3 shade : source_color = vec3(0.07, 0.04, 0.15);
uniform float strength = 0.5;
uniform float wind = 1.0;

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
	float mask = texture(TEXTURE, UV).a;
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 sway = vec2(sin(TIME * 0.75) * 5.0 + sin(TIME * 1.9 + p.y * 0.03) * 2.0, sin(TIME * 0.6) * 2.0) * wind;
	vec2 q = (p + sway) * vec2(0.055, 0.085);
	float n = 0.62 * noise(q) + 0.38 * noise(q * 2.3 - sway * 0.04);
	float dapple = smoothstep(0.38, 0.6, n);
	float under = smoothstep(235.0, 90.0, p.x);
	COLOR = vec4(shade, mask * dapple * strength * (0.3 + 0.7 * under));
}
