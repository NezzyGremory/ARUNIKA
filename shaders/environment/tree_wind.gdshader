shader_type canvas_item;
// Bends a tree cut from a sheet: the foot stays put, the crown leans and its leaves stir.

uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0); // left, top, width, height in UV
uniform vec2 pixel = vec2(0.001);
uniform float bend = 0.0; // how far the top leans, in pixels
uniform float stir = 0.0;
uniform float phase = 0.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 local = (UV - region.xy) / region.zw;
	float up = clamp(1.0 - local.y, 0.0, 1.0);
	float crown = smoothstep(0.35, 0.75, up);
	float x = bend * up * up;
	x += sin(TIME * 4.3 + local.y * 19.0 + local.x * 7.0 + phase) * stir * crown;
	float y = sin(TIME * 3.4 + local.x * 23.0 + phase) * stir * 0.6 * crown;
	vec2 uv = UV - vec2(floor(x + 0.5), floor(y + 0.5)) * pixel;
	vec2 at = (uv - region.xy) / region.zw;
	if (at.x < 0.0 || at.y < 0.0 || at.x > 1.0 || at.y > 1.0) {
		discard;
	}
	COLOR = texture(TEXTURE, uv) * tint;
}
