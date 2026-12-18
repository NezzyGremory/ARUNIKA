shader_type canvas_item;
// A round warm glow that wavers like a flame or an old bulb.
render_mode blend_add;

uniform vec3 tint : source_color = vec3(1.0, 0.7, 0.35);
uniform float strength = 0.4;
uniform float flicker = 0.25;
uniform float speed = 6.0;

void fragment() {
	float t = TIME * speed;
	float waver = 1.0 - flicker * (0.5 + 0.25 * sin(t) + 0.15 * sin(t * 2.3 + 1.7) + 0.1 * sin(t * 5.1 + 0.4));
	float r = length(UV * 2.0 - 1.0);
	float glow = pow(max(0.0, 1.0 - r), 2.2);
	COLOR = vec4(tint * glow * strength * waver, 1.0);
}
