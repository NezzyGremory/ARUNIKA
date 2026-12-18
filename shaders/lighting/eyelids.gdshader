shader_type canvas_item;
// What a waking eye sees: darkness, an almond of blurred light that opens from the middle, the
// edge of the lids glowing a little red. Lay it over the picture; `open` goes from 0 to 1 and
// `blur` from a smear to sharp.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float open : hint_range(0.0, 1.0) = 0.0;
uniform float blur : hint_range(0.0, 8.0) = 4.0;
uniform float curve : hint_range(0.0, 0.8) = 0.4;
uniform vec2 pixel = vec2(0.00235, 0.00417);

vec3 smear(vec2 uv, float radius) {
	vec3 sum = texture(screen_tex, uv).rgb;
	float count = 1.0;
	for (int i = 0; i < 12; i++) {
		float angle = float(i) * 0.5236;
		for (int ring = 1; ring <= 2; ring++) {
			vec2 offset = vec2(cos(angle), sin(angle)) * pixel * radius * float(ring) * 0.5;
			sum += texture(screen_tex, uv + offset).rgb;
			count += 1.0;
		}
	}
	return sum / count;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 seen = blur > 0.05 ? smear(uv, blur) : texture(screen_tex, uv).rgb;
	float x = UV.x * 2.0 - 1.0;
	float y = abs(UV.y * 2.0 - 1.0);
	float height = open * (1.15 - curve * x * x);
	float inside = 1.0 - smoothstep(height - 0.14, height, y);
	// the lids' edge: warm, from light coming through skin
	float rim = smoothstep(0.16, 0.0, abs(y - height)) * step(0.01, open) * (1.0 - step(1.15, open));
	vec3 lid = vec3(0.03, 0.015, 0.03) + vec3(0.32, 0.1, 0.08) * rim;
	COLOR = vec4(mix(lid, seen, inside), 1.0);
}
