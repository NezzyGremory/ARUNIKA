shader_type canvas_item;
// Rain on stone: darker, with pale streaks of sky lying on it. Put it on a ColorRect over the
// ground, below people and shadows. It does not read the screen.

// Size of the rect in game pixels.
uniform vec2 size = vec2(1536.0, 16.0);
uniform vec4 damp : source_color = vec4(0.1, 0.12, 0.22, 1.0);
uniform vec4 sheen : source_color = vec4(0.72, 0.82, 0.95, 1.0);
// Set by the weather.
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform float rain : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(27.17, 91.7))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(UV * size);
	float streak = hash(vec2(floor((pixel.x + pixel.y * 3.0) / 9.0), pixel.y));
	float shine = step(0.78, streak) * 0.35 * (0.8 + 0.2 * sin(TIME * 0.9 + streak * 40.0));
	// Drops bouncing off the stone for a blink.
	float beat = floor(TIME * 9.0);
	float drop = step(1.0 - 0.035 * rain, hash(pixel + beat * 1.7));
	float light = clamp(shine + drop * 0.8, 0.0, 1.0);
	COLOR = vec4(mix(damp.rgb, sheen.rgb, light), wetness * mix(0.34, 0.75, light));
}
