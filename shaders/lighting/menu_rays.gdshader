shader_type canvas_item;
render_mode blend_add;
// God rays fanning down from behind the tree crown: soft wide shafts with finer ones inside,
// sliding slowly past each other.

uniform vec3 tint : source_color = vec3(1.0, 0.78, 0.56);
uniform vec2 source = vec2(0.2, -0.22);
uniform float aspect = 1.9;
uniform float strength = 0.42;
uniform float speed = 0.09;

float hash(float n) {
	return fract(sin(n * 91.345) * 47453.5453);
}

float noise(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(hash(i), hash(i + 1.0), f);
}

void fragment() {
	vec2 d = (UV - source) * vec2(aspect, 1.0);
	float angle = atan(d.x, d.y);
	float far = length(d);
	float wide = noise(angle * 6.0 + TIME * speed) * noise(angle * 11.0 - TIME * speed * 0.7 + 5.0);
	float fine = noise(angle * 27.0 + TIME * speed * 1.6 + 11.0);
	float shafts = smoothstep(0.04, 0.62, wide) * (0.72 + 0.28 * fine);
	float fan = smoothstep(-0.25, 0.3, angle) * smoothstep(1.4, 0.7, angle);
	float fall = smoothstep(0.1, 0.6, far) * smoothstep(2.0, 0.55, far);
	float breathe = 0.84 + 0.16 * sin(TIME * 0.45);
	float a = (shafts + 0.12) * fan * fall * strength * breathe;
	COLOR = vec4(tint, a);
}
