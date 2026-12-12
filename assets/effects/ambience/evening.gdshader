shader_type canvas_item;
// A translucent wash: warm light from the upper right, a cool shade in the corners.

uniform vec4 glow : source_color = vec4(1.0, 0.68, 0.32, 0.16);
uniform vec4 shade : source_color = vec4(0.14, 0.1, 0.27, 0.42);
uniform vec2 sun = vec2(0.82, 0.3);

void fragment() {
	vec2 from_sun = (UV - sun) * vec2(1.0, 0.6);
	float light = 1.0 - smoothstep(0.0, 0.75, length(from_sun));
	vec2 from_centre = (UV - vec2(0.5)) * vec2(1.0, 0.85);
	float edge = smoothstep(0.34, 0.72, length(from_centre));
	float a = glow.a * light + shade.a * edge;
	COLOR = vec4((glow.rgb * glow.a * light + shade.rgb * shade.a * edge) / max(a, 0.001), a);
}
