shader_type canvas_item;
render_mode unshaded;
// A football match on a small old set: grass, players, the ball, scan lines and the odd cut.

uniform vec2 size = vec2(28.0, 19.0);

float hash(float n) {
	return fract(sin(n * 91.3458) * 47453.5453);
}

void fragment() {
	vec2 p = floor(UV * size);
	float shot = floor(TIME / 4.0);
	float t = floor(TIME * 8.0) / 8.0;
	vec3 colour = p.y < 6.0 ? vec3(0.22, 0.3, 0.48) : vec3(0.24, 0.5, 0.26) + mod(floor(p.x / 5.0), 2.0) * 0.06;
	if (p.y < 6.0 && hash(p.x * 7.0 + p.y * 13.0 + floor(TIME * 3.0)) > 0.78) {
		colour = vec3(0.8, 0.76, 0.62);
	}
	for (int i = 0; i < 4; i++) {
		float n = float(i) + shot * 5.0;
		vec2 at = floor(vec2(3.0 + hash(n) * 20.0 + sin(t * (1.0 + hash(n + 1.0)) + n) * 4.0, 8.0 + hash(n + 2.0) * 7.0));
		if (p.x == at.x && p.y >= at.y && p.y < at.y + 3.0) {
			colour = p.y == at.y ? vec3(0.88, 0.67, 0.48) : (i % 2 == 0 ? vec3(0.85, 0.25, 0.22) : vec3(0.95, 0.93, 0.86));
		}
	}
	vec2 ball = floor(vec2(14.0 + sin(t * 1.9 + shot) * 11.0, 12.0 + cos(t * 2.7) * 4.0));
	if (p == ball) {
		colour = vec3(1.0);
	}
	colour *= 0.9 + 0.1 * mod(p.y, 2.0);
	colour += 0.16 * step(fract(TIME / 4.0), 0.04);
	COLOR = vec4(colour * 1.15, 1.0);
}
