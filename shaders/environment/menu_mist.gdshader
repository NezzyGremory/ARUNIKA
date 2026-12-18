shader_type canvas_item;
// Volumetric-looking mist: warped noise in two depths, lit from above, drifting sideways.

uniform vec2 size = vec2(458.0, 60.0);
uniform vec3 tint : source_color = vec3(0.74, 0.65, 0.82);
uniform vec3 lit : source_color = vec3(0.93, 0.79, 0.86);
uniform float strength = 0.55;
uniform float speed = 0.04;

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return 0.55 * noise(p) + 0.3 * noise(p * 2.1 + 3.7) + 0.15 * noise(p * 4.3 + 9.1);
}

float density(vec2 q) {
	float warp = fbm(q * 0.7 + vec2(TIME * speed * 0.3, 0.0));
	return fbm(q + vec2(warp * 0.9 - TIME * speed, warp * 0.35));
}

void fragment() {
	vec2 p = floor(UV * size);
	vec2 q = vec2(p.x * 0.011, p.y * 0.04);
	float n = density(q);
	float above = density(q - vec2(0.0, 0.16));
	float band = pow(sin((p.y + 0.5) / size.y * 3.14159), 1.3);
	float a = smoothstep(0.28, 0.72, n) * band * strength;
	float dots = bayer4(p);
	a = floor(a * 7.0 + dots) / 7.0;
	float glow = floor(clamp((n - above) * 4.0 + 0.35, 0.0, 1.0) * 3.0 + dots) / 3.0;
	COLOR = vec4(mix(tint, lit, glow), a);
}
