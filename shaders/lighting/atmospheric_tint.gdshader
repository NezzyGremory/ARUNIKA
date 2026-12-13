shader_type canvas_item;
// The light of an area over the finished picture: soft bloom, tinted light and shade, slow
// sun rays and a faint vignette. Pixels stay sharp. Every value comes from the area's
// profile, mixed for the time of day; the defaults here leave the picture as it is.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform vec4 shade_tint = vec4(1.0);
uniform vec4 light_tint = vec4(1.0);
uniform float saturation = 1.0;
uniform float bloom = 0.0;
uniform float vignette = 0.0;
uniform vec4 sunlight = vec4(1.0);
uniform vec2 sun = vec2(0.86, -0.12);
uniform float rays = 0.0;
uniform float glow = 0.0;

const vec2 PIXEL = vec2(1.0 / 426.0, 1.0 / 240.0);
// Eight neighbours, near and far in turn, instead of two full rings: half the reads.
const vec2 TAPS[8] = {
	vec2(2.0, 0.0), vec2(3.2, 3.2), vec2(0.0, 2.0), vec2(-3.2, 3.2),
	vec2(-2.0, 0.0), vec2(-3.2, -3.2), vec2(0.0, -2.0), vec2(3.2, -3.2)
};

vec3 bright(vec2 uv) {
	vec3 c = texture(screen_texture, uv).rgb;
	return c * smoothstep(0.66, 0.96, dot(c, vec3(0.299, 0.587, 0.114)));
}

void fragment() {
	vec3 before = texture(screen_texture, SCREEN_UV).rgb;
	vec3 colour = before;

	if (bloom > 0.0) {
		vec3 spill = vec3(0.0);
		for (int i = 0; i < 8; i++) {
			spill += bright(SCREEN_UV + TAPS[i] * PIXEL) * (i % 2 == 0 ? 1.0 : 0.6);
		}
		colour += spill / 6.4 * bloom;
	}

	float luma = dot(colour, vec3(0.299, 0.587, 0.114));
	colour *= mix(shade_tint.rgb, light_tint.rgb, smoothstep(0.2, 0.8, luma));
	colour = mix(vec3(luma), colour, saturation);

	// Sun rays fanning out from the sun, moving slowly.
	if (rays > 0.0 || glow > 0.0) {
		vec2 from_sun = (UV - sun) * vec2(1.78, 1.0);
		float angle = atan(from_sun.y, from_sun.x);
		float beams = (0.5 + 0.5 * sin(angle * 22.0 + TIME * 0.22)) * (0.5 + 0.5 * sin(angle * 9.0 - TIME * 0.13));
		float away = length(from_sun);
		colour += sunlight.rgb * beams * (1.0 - smoothstep(0.1, 1.5, away)) * rays;
		colour += sunlight.rgb * (1.0 - smoothstep(0.0, 0.7, away)) * glow;
	}

	vec2 from_centre = (UV - vec2(0.5)) * vec2(1.0, 0.85);
	colour *= 1.0 - smoothstep(0.36, 0.74, length(from_centre)) * vignette;
	COLOR = vec4(mix(before, colour, intensity), 1.0);
}
