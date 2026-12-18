shader_type canvas_item;
render_mode blend_add;
// Shafts of morning sun slanting down through the trees, breathing slowly.

uniform vec2 size = vec2(426.0, 240.0);
uniform vec4 colour : source_color = vec4(1.0, 0.91, 0.6, 1.0);
uniform float strength = 0.26;
uniform float scroll = 0.0; // world x at the left edge of the screen

float hash(float n) {
	return fract(sin(n * 91.345) * 47453.21);
}

float noise(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

void fragment() {
	vec2 px = UV * size;
	float across = px.x + floor(scroll + 0.5) + px.y * 0.62;
	float shafts = noise(across / 46.0 + TIME * 0.05) * noise(across / 19.0 - TIME * 0.033);
	shafts = smoothstep(0.2, 0.62, shafts);
	float fall = smoothstep(1.02, 0.25, UV.y);
	float sun = 1.0 - smoothstep(0.0, 1.25, length((UV - vec2(0.02, -0.15)) * vec2(0.8, 1.0)));
	float breathe = 0.82 + 0.18 * sin(TIME * 0.6);
	COLOR = vec4(colour.rgb, (shafts * fall * 0.85 + sun * sun * 0.55) * strength * breathe);
}
