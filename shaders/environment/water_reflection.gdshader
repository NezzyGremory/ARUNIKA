shader_type canvas_item;
render_mode unshaded;
// What stands above a surface, mirrored in it: puddles, wet stone, still water. It reads the
// screen, so only what was drawn before it shows up. Put it on a ColorRect whose top edge is
// the waterline, on a z_index above the things to be mirrored. Unshaded: the screen it reads
// already has the light of the hour in it.

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest, repeat_disable;
// Size of the rect in game pixels.
uniform vec2 size = vec2(48.0, 7.0);
// Rows of the scene squeezed into one row of water: 1 for a lake, 5 or more for a puddle.
uniform float squeeze = 5.0;
// Distance from the rect's top edge up to the feet of what is mirrored.
uniform float gap = 4.0;
uniform vec4 tint : source_color = vec4(0.86, 0.94, 1.0, 1.0);
// Open sky lying on the water, and how much of it.
uniform vec4 sky : source_color = vec4(0.66, 0.79, 0.9, 1.0);
uniform float sky_share : hint_range(0.0, 1.0) = 0.35;
// The CanvasModulate colour of the moment, for the sky.
uniform vec4 ambient = vec4(1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.75;
// Rounds the rect into a puddle.
uniform bool puddle = true;
uniform float ripple : hint_range(0.0, 4.0) = 0.6;
// Set by the weather: how much water lies here, and how hard it rains into it.
uniform float wetness : hint_range(0.0, 1.0) = 1.0;
uniform float rain : hint_range(0.0, 1.0) = 0.0;

varying vec2 local;

void vertex() {
	local = UV * size;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5453);
}

void fragment() {
	vec2 pixel = floor(local) + 0.5;
	// How far one game pixel reaches on the screen, whatever the window size.
	vec2 unit = vec2(dFdx(SCREEN_UV.x) / dFdx(local.x), dFdy(SCREEN_UV.y) / dFdy(local.y));
	float wobble = floor(sin(pixel.y * 2.1 + TIME * 1.7) * ripple * (1.0 + rain) + 0.5);
	vec2 wanted = vec2(pixel.x + wobble, -gap - pixel.y * squeeze);
	vec3 scene = texture(screen_texture, SCREEN_UV + (wanted - local) * unit).rgb;
	vec3 colour = mix(scene * tint.rgb, sky.rgb * ambient.rgb, sky_share);

	// Rings where drops land: each cell has its own beat.
	vec2 cell = floor(pixel / vec2(12.0, 4.0));
	float beat = fract(TIME * 1.6 + hash(cell));
	vec2 from_drop = (pixel - (cell + 0.5) * vec2(12.0, 4.0)) * vec2(1.0, 2.6);
	float ring = step(abs(length(from_drop) - beat * 6.0), 0.7) * (1.0 - beat) * step(hash(cell + 4.0), rain);
	colour += vec3(0.35, 0.4, 0.45) * ambient.rgb * ring;

	float shape = 1.0;
	if (puddle) {
		vec2 centred = (pixel / size - 0.5) * 2.0;
		float ragged = 0.1 * sin(pixel.x * 0.24) + 0.06 * sin(pixel.x * 0.13 + 2.0);
		shape = step(length(centred) + ragged, 0.25 + 0.75 * wetness);
	}
	COLOR = vec4(colour, shape * strength * smoothstep(0.0, 0.25, wetness));
}
