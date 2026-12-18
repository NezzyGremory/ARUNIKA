shader_type canvas_item;
render_mode unshaded, blend_add;

uniform vec4 core_tint : source_color = vec4(1.0, 0.48, 0.08, 1.0);
uniform vec4 edge_tint : source_color = vec4(1.0, 0.86, 0.38, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.52;
uniform float phase = 0.0;
uniform float pixel_grid = 72.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 q = floor(UV * pixel_grid) / pixel_grid;
	vec2 p = (q - vec2(0.5)) * vec2(1.0, 1.14);
	float r = length(p);
	float angle = atan(p.y, p.x);
	float t = TIME + phase;
	float breathe = 0.78 + 0.22 * sin(t * 2.1);
	float rim = exp(-pow((r - (0.36 + 0.025 * sin(angle * 5.0 + t * 1.7))) * 24.0, 2.0));
	float inner = exp(-r * 5.2) * (0.24 + 0.12 * sin(angle * 3.0 - t * 1.4));
	float orbit = smoothstep(0.94, 0.99, sin(angle * 4.0 + t * 2.3) * 0.5 + 0.5);
	float arcs = orbit * exp(-pow((r - 0.48) * 18.0, 2.0));
	float motes = step(0.94, hash(floor(q * 32.0) + floor(t * 5.0))) * exp(-pow((r - 0.48) * 9.0, 2.0));
	float fade = 1.0 - smoothstep(0.55, 0.72, r);
	float energy = (rim * 0.62 + inner * 0.72 + arcs * 0.62 + motes * 0.48) * fade * breathe * strength;
	energy = floor(clamp(energy, 0.0, 0.82) * 5.0 + 0.5) / 5.0;
	vec3 colour = mix(core_tint.rgb, edge_tint.rgb, clamp(rim + arcs * 0.7 + motes, 0.0, 1.0));
	COLOR = vec4(colour, energy);
}
