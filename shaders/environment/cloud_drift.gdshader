shader_type canvas_item;
// Soft volumetric cloud across a sky: layered noise, lit from above, on the pixel grid.

uniform vec2 size = vec2(426.0, 120.0);
uniform float speed = 0.012;
uniform float cover : hint_range(0.0, 1.0) = 0.52;
uniform float density : hint_range(0.0, 1.0) = 0.8;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

float puff(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += noise(p) * a;
		p = p * 2.03 + vec2(3.1, 1.7);
		a *= 0.5;
	}
	return v / 0.9375;
}

void fragment() {
	vec2 px = floor(UV * size);
	vec2 p = vec2(px.x / 105.0 + TIME * speed * 4.0, px.y / 48.0);
	float body = puff(p);
	float above = puff(p - vec2(0.05, 0.16));
	float shape = smoothstep(cover, cover + 0.2, body);
	float lit = clamp(0.62 + (body - above) * 3.2, 0.0, 1.0);
	vec3 colour = mix(vec3(0.66, 0.77, 0.95), vec3(1.0, 0.99, 0.95), lit);
	float fade = smoothstep(1.0, 0.55, UV.y);
	COLOR = vec4(colour, shape * density * fade);
}
