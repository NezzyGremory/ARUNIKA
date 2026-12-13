shader_type canvas_item;
// Air between here and a distant layer: its colours drift towards the sky's, most near the
// ground. Put it on one parallax layer's art; nothing nearer is touched.

uniform vec4 haze : source_color = vec4(0.78, 0.85, 0.9, 1.0);
uniform float amount : hint_range(0.0, 1.0) = 0.35;
// Rows of the picture (0 top, 1 bottom) between which the haze thickens.
uniform float from_row = 0.3;
uniform float to_row = 0.8;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 colour = texture(TEXTURE, UV);
	colour.rgb = mix(colour.rgb, haze.rgb, amount * mix(0.4, 1.0, smoothstep(from_row, to_row, UV.y)));
	COLOR = colour * tint;
}
