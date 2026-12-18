shader_type canvas_item;
// Over the whole landscape: warm lights bloom a little, shadows lean violet, corners darken.

uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float bloom = 0.55;
uniform float vignette = 0.42;

void fragment() {
	vec3 base = texture(screen, SCREEN_UV).rgb;
	vec3 glow = vec3(0.0);
	vec2 unit = vec2(1.0 / 426.0, 1.0 / 240.0);
	for (int ring = 1; ring <= 3; ring++) {
		for (int i = 0; i < 8; i++) {
			float a = float(i) * 0.7854 + float(ring) * 0.39;
			vec3 c = texture(screen, SCREEN_UV + vec2(cos(a), sin(a)) * unit * float(ring) * 1.6).rgb;
			glow += max(c - 0.72, 0.0) / float(ring);
		}
	}
	vec3 col = base + glow / 14.67 * bloom * vec3(1.0, 0.82, 0.6);
	float light = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col * vec3(0.96, 0.93, 1.07), col * vec3(1.04, 1.0, 0.94), smoothstep(0.2, 0.75, light));
	vec2 d = (SCREEN_UV - 0.5) * vec2(1.25, 1.0);
	col *= 1.0 - vignette * smoothstep(0.32, 0.78, length(d));
	COLOR = vec4(col, 1.0);
}
