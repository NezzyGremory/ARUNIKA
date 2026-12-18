shader_type canvas_item;
render_mode blend_add;
// Lantern light landing on whatever stands near it, flickering with the flame.
// The texture is the foreground art: its own colours are what gets lit.

uniform vec3 tint : source_color = vec3(1.0, 0.62, 0.25);
uniform vec2 lamp = vec2(88.0, 117.0);
uniform float reach = 105.0;
uniform float strength = 0.85;

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	float d = length((p - lamp) * vec2(1.0, 1.15)) / reach;
	float fall = pow(clamp(1.0 - d, 0.0, 1.0), 2.0);
	float flame = 0.86 + 0.08 * sin(TIME * 6.3) + 0.06 * sin(TIME * 11.7 + 1.3);
	COLOR = vec4((art.rgb * 0.85 + 0.15) * tint, art.a * fall * strength * flame);
}
