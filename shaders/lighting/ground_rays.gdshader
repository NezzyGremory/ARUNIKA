shader_type canvas_item;
render_mode blend_premul_alpha;
// Where the shafts of forest_rays.gdshader reach the ground: warm pools of sun, and cool
// shade broken up by leaves between them. Lies over the screen, so both move together.

uniform vec2 size = vec2(450.0, 72.0);
uniform float top = 168.0; // screen row the rectangle starts at
uniform vec4 sun_colour : source_color = vec4(1.0, 0.86, 0.45, 1.0);
uniform float sun_strength = 0.34;
uniform float shade_strength = 0.46;
uniform float scroll = 0.0; // world x at the left edge of the screen

float hash(float n) {
	return fract(sin(n * 91.345) * 47453.21);
}

float noise(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 px = floor(UV * size);
	vec2 screen = px + vec2(floor(scroll + 0.5), top);
	float across = screen.x + screen.y * 0.62;
	float shafts = noise(across / 46.0 + TIME * 0.05) * noise(across / 19.0 - TIME * 0.033);
	float beam = smoothstep(0.14, 0.42, shafts);
	// Leaves overhead cut the light into moving spots, flattened by the ground's angle.
	vec2 p = vec2(across / 17.0, px.y / 6.5);
	float leaves = noise2(p + vec2(sin(TIME * 0.8) * 0.45, cos(TIME * 0.6) * 0.3)) * 0.7
		+ noise2(p * 2.1 - vec2(TIME * 0.12, 0.0)) * 0.3;
	float light = beam * smoothstep(0.28, 0.58, leaves);
	float edge = smoothstep(0.0, 0.2, UV.y);
	float breathe = 0.86 + 0.14 * sin(TIME * 0.6);
	float shade = (1.0 - light) * shade_strength * edge;
	vec3 glow = sun_colour.rgb * light * sun_strength * breathe * edge;
	COLOR = vec4(vec3(0.02, 0.07, 0.09) * shade + glow, shade);
}
