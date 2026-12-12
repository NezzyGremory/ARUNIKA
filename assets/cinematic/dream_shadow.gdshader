shader_type canvas_item;
// Moonlit depth for the dream's near layers: a soft shadow cast behind them, slow cloud
// shade passing over, and (for leaves) a pixel of sway.

uniform float sway = 0.0;
uniform vec2 throw_pixels = vec2(7.0, -5.0);
uniform float shadow_strength : hint_range(0.0, 1.0) = 0.42;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	// Whole pixels only, so the art never blurs.
	float wave = sin(TIME * 1.3 + UV.y * 46.0 + UV.x * 9.0);
	vec2 uv = UV + vec2(floor(wave * sway + 0.5), 0.0) * TEXTURE_PIXEL_SIZE;
	vec4 colour = texture(TEXTURE, uv);
	if (colour.a < 0.5) {
		float near = texture(TEXTURE, uv + throw_pixels * TEXTURE_PIXEL_SIZE).a;
		float far = texture(TEXTURE, uv + throw_pixels * 2.0 * TEXTURE_PIXEL_SIZE).a;
		colour = vec4(0.04, 0.02, 0.12, shadow_strength * (near * 0.7 + far * 0.3));
	} else {
		float cloud = sin((UV.x * 3.0 - TIME * 0.12) * 6.2831) * sin(UV.y * 17.0 + UV.x * 5.0);
		colour.rgb *= 1.0 - 0.22 * step(0.35, cloud);
	}
	COLOR = colour * tint;
}
