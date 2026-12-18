shader_type canvas_item;
// shaders/environment/cloth_sway.gdshader for a hanging banner, plus "push": a sideways swing
// that banner.gd works out as a spring when Raka rushes past. The rod at the top never moves.

uniform vec2 size = vec2(32.0, 90.0);
uniform float fixed_pixels = 10.0;
uniform float sway = 2.0;
uniform float speed = 1.7;
// Set by the environment director.
uniform float wind : hint_range(0.0, 3.0) = 1.0;
uniform float folds : hint_range(0.0, 0.3) = 0.14;
// Set every frame by banner.gd, in pixels at the loose end.
uniform float push = 0.0;

varying float world_x;
varying vec4 tint;

void vertex() {
	// Room at both sides for the swing.
	float side = UV.x < 0.5 ? -1.0 : 1.0;
	VERTEX.x += side * 12.0;
	UV.x += side * 12.0 * TEXTURE_PIXEL_SIZE.x;
	world_x = MODEL_MATRIX[3].x;
	tint = COLOR;
}

void fragment() {
	// Steps of four pixels, so the hem moves as one instead of fraying.
	float along = floor(UV.y * size.y / 4.0) * 4.0;
	float loose = clamp((along - fixed_pixels) / max(size.y - fixed_pixels, 1.0), 0.0, 1.0);
	float wave = sin(TIME * speed - along * 0.09 - world_x * 0.02);
	float shift = floor(wave * sway * wind * loose + push * loose * loose + 0.5);
	vec2 uv = UV - vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec4 colour = texture(TEXTURE, uv);
	colour.a *= step(0.0, uv.x) * step(uv.x, 1.0);
	colour.rgb *= 1.0 + folds * loose * floor(wave * 2.0 + 0.5) * 0.5;
	COLOR = colour * tint;
}
