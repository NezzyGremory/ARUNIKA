shader_type canvas_item;
render_mode blend_add, unshaded;
// Shafts of sunlight falling through a canopy or between buildings. Put it on a ColorRect
// sized to the area where the light falls. Each ray is a slanting band that drifts slowly
// and fades with depth. Cheap: no screen reads, no blur.

// Size of the rect in game pixels.
uniform vec2 size = vec2(426.0, 180.0);
// Number of rays.
uniform int ray_count = 5;
// How wide each ray is at its widest, in pixels.
uniform float ray_width = 18.0;
// Pixels the rays lean for each pixel they fall.
uniform float slant = 0.6;
// Overall brightness.
uniform float strength : hint_range(0.0, 1.0) = 0.3;
// Colour of the light.
uniform vec4 sun_colour : source_color = vec4(1.0, 0.92, 0.7, 1.0);
// How quickly the rays drift sideways.
uniform float drift_speed = 0.15;
// How quickly each ray pulses.
uniform float pulse_speed = 0.4;
// Dust motes inside the rays.
uniform float dust = 0.4;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(UV * size);
	float depth = pixel.y / size.y;

	float light = 0.0;
	for (int i = 0; i < ray_count; i++) {
		float fi = float(i);
		// Each ray has its own position, drifting slowly.
		float centre = size.x * (fi + 0.5) / float(ray_count) + sin(TIME * drift_speed + fi * 1.7) * 20.0;
		float across = pixel.x - pixel.y * slant - centre;
		// Wider towards the bottom.
		float width = ray_width * (0.6 + 0.4 * depth);
		float inside = 1.0 - clamp(abs(across) / width, 0.0, 1.0);
		inside *= inside;
		// Each ray pulses independently.
		float pulse = 0.7 + 0.3 * sin(TIME * pulse_speed + fi * 2.3);
		light += inside * pulse;
	}

	// Fade at the top (entering) and bottom (absorbed).
	light *= smoothstep(0.0, 0.15, depth) * (1.0 - smoothstep(0.7, 1.0, depth));

	// Dust motes.
	if (dust > 0.0) {
		vec2 drift = pixel + vec2(-TIME * 1.5, -TIME * 2.0);
		float mote = step(0.993, hash(floor(drift / 2.0)));
		float twinkle = 0.5 + 0.5 * sin(TIME * 2.5 + hash(floor(drift / 2.0) + 3.0) * 6.28);
		light += mote * twinkle * dust * step(0.1, light);
	}

	// Dither for clean pixel edges.
	float dither = (mod(pixel.x + pixel.y * 2.0, 4.0) - 1.5) / 200.0;
	COLOR = vec4(sun_colour.rgb, clamp(light * strength + dither, 0.0, 1.0));
}
