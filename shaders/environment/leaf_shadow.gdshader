shader_type canvas_item;
// The shade under a tree: soft at the rim, with spots of sun that move as the leaves do.

uniform vec2 size = vec2(190.0, 34.0);
uniform float depth : hint_range(0.0, 1.0) = 0.48;
uniform float dapple : hint_range(0.0, 1.0) = 0.55;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 c = (UV - vec2(0.5)) * 2.0;
	float rim = 1.0 - smoothstep(0.35, 1.0, length(c));
	vec2 px = floor(UV * size);
	float sun = smoothstep(0.52, 0.72, noise(px / vec2(11.0, 4.5) + vec2(sin(TIME * 0.9) * 0.35, cos(TIME * 0.7) * 0.2)));
	COLOR = vec4(0.04, 0.13, 0.1, rim * depth * (1.0 - sun * dapple));
}
