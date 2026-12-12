shader_type canvas_item;
// A bright, clear afternoon over the finished picture: soft bloom, warm light with cool
// shadows, slow sun rays and a faint vignette. Pixels stay sharp.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform vec4 sunlight : source_color = vec4(1.0, 0.86, 0.55, 1.0);
uniform float bloom = 0.22;
uniform float rays = 0.07;
uniform float vignette = 0.16;
uniform vec2 sun = vec2(0.86, -0.12);

const vec2 PIXEL = vec2(1.0 / 426.0, 1.0 / 240.0);

vec3 bright(vec2 uv) {
	vec3 c = texture(screen_texture, uv).rgb;
	return c * smoothstep(0.66, 0.96, dot(c, vec3(0.299, 0.587, 0.114)));
}

void fragment() {
	vec3 colour = texture(screen_texture, SCREEN_UV).rgb;

	// Bloom: light from bright neighbours spills over, two rings of game pixels.
	vec3 spill = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * 0.785398;
		vec2 step_to = vec2(cos(angle), sin(angle)) * PIXEL;
		spill += bright(SCREEN_UV + step_to * 2.0) + bright(SCREEN_UV + step_to * 4.5) * 0.6;
	}
	colour += spill / 12.8 * bloom;

	// Warm where it is light, a little blue in the shade, slightly richer colour.
	float luma = dot(colour, vec3(0.299, 0.587, 0.114));
	colour *= mix(vec3(0.95, 0.97, 1.06), vec3(1.04, 1.01, 0.95), smoothstep(0.2, 0.8, luma));
	colour = mix(vec3(luma), colour, 1.08);

	// Sun rays fanning from the upper right, moving slowly.
	vec2 from_sun = (UV - sun) * vec2(1.78, 1.0);
	float angle = atan(from_sun.y, from_sun.x);
	float beams = (0.5 + 0.5 * sin(angle * 22.0 + TIME * 0.22)) * (0.5 + 0.5 * sin(angle * 9.0 - TIME * 0.13));
	float reach = 1.0 - smoothstep(0.1, 1.5, length(from_sun));
	colour += sunlight.rgb * beams * reach * rays;
	colour += sunlight.rgb * (1.0 - smoothstep(0.0, 0.7, length(from_sun))) * 0.08;

	vec2 from_centre = (UV - vec2(0.5)) * vec2(1.0, 0.85);
	colour *= 1.0 - smoothstep(0.36, 0.74, length(from_centre)) * vignette;
	COLOR = vec4(colour, 1.0);
}
