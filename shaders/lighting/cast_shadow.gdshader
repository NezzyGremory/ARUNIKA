shader_type canvas_item;
// The silhouette of whatever the sprite shows, as a shadow. The transform that lays it on
// the ground belongs to the node; `sway` lets the far end of it stir with the leaves.

uniform float strength : hint_range(0.0, 1.0) = 0.42;
uniform float sway = 0.0;
uniform float phase = 0.0;

void vertex() {
	float up = clamp(-VERTEX.y / 200.0, 0.0, 1.0);
	VERTEX.x += (sin(TIME * 1.3 + phase) + 0.4 * sin(TIME * 2.9 + phase)) * sway * up;
}

void fragment() {
	COLOR = vec4(0.02, 0.07, 0.07, texture(TEXTURE, UV).a * strength);
}
